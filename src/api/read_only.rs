use axum::{
    extract::{rejection::PathRejection, Path, State},
    http::StatusCode,
    response::{IntoResponse, Response},
    Json,
};
use serde::Serialize;

use crate::api::is_canonical_hex_32;
use crate::api::state::NodeApiState;

/// GET /balance/:address
pub(crate) async fn get_balance(
    path: Result<Path<String>, PathRejection>,
    State(state): State<NodeApiState>,
) -> Response {
    let address = match path {
        Ok(Path(address)) => address,
        Err(_) => return malformed_identifier_response(IdentifierKind::Address),
    };
    if !is_canonical_hex_32(&address) {
        return malformed_identifier_response(IdentifierKind::Address);
    }

    (StatusCode::OK, Json(state.balance_snapshot(&address).await)).into_response()
}

/// GET /nonce/:address
pub(crate) async fn get_nonce(
    path: Result<Path<String>, PathRejection>,
    State(state): State<NodeApiState>,
) -> Response {
    let address = match path {
        Ok(Path(address)) => address,
        Err(_) => return malformed_identifier_response(IdentifierKind::Address),
    };
    if !is_canonical_hex_32(&address) {
        return malformed_identifier_response(IdentifierKind::Address);
    }

    (StatusCode::OK, Json(state.nonce_snapshot(&address).await)).into_response()
}

/// GET /transaction/:txid
pub(crate) async fn get_transaction(
    path: Result<Path<String>, PathRejection>,
    State(state): State<NodeApiState>,
) -> Response {
    let txid = match path {
        Ok(Path(txid)) => txid,
        Err(_) => return malformed_identifier_response(IdentifierKind::TransactionId),
    };
    if !is_canonical_hex_32(&txid) {
        return malformed_identifier_response(IdentifierKind::TransactionId);
    }

    (
        StatusCode::OK,
        Json(state.transaction_snapshot(&txid).await),
    )
        .into_response()
}

#[derive(Clone, Copy)]
enum IdentifierKind {
    Address,
    TransactionId,
}

#[derive(Serialize)]
struct ReadOnlyHttpError {
    status: &'static str,
    error: ReadOnlyHttpErrorDetail,
}

#[derive(Serialize)]
struct ReadOnlyHttpErrorDetail {
    code: &'static str,
    message: &'static str,
}

fn malformed_identifier_response(kind: IdentifierKind) -> Response {
    let (code, message) = match kind {
        IdentifierKind::Address => (
            "invalid_address",
            "address must be exactly 64 lowercase hexadecimal characters",
        ),
        IdentifierKind::TransactionId => (
            "invalid_transaction_id",
            "transaction identifier must be exactly 64 lowercase hexadecimal characters",
        ),
    };

    (
        StatusCode::BAD_REQUEST,
        Json(ReadOnlyHttpError {
            status: "malformed_request",
            error: ReadOnlyHttpErrorDetail { code, message },
        }),
    )
        .into_response()
}

#[cfg(test)]
mod tests {
    use super::*;
    use axum::{
        body::{self, Body},
        http::{Request, StatusCode},
        Router,
    };
    use ed25519_dalek::{Signer, SigningKey};
    use serde::de::DeserializeOwned;
    use std::{path::Path, sync::Arc};
    use tempfile::TempDir;
    use tokio::sync::Mutex;
    use tower::ServiceExt;

    use crate::{
        api::routes::api_router,
        api::state::{AccountBalanceSnapshot, AccountNonceSnapshot, TransactionLookupSnapshot},
        chain::{
            accept::tests_helpers::coinbase_tx,
            snapshots::save_snapshot,
            state::ChainState,
            storage::{persist_tip, store_block, store_height_index},
        },
        config::{constants::TARGET_BLOCK_TIME, settings::Settings},
        types::{
            transaction::{
                canonical_tx_id, canonical_unsigned_payload, simulate_tx_execution,
                CashTransferArgs, TxExecutionState, MIN_CASH_TRANSFER_FEE_LIMIT,
            },
            Block, BlockHeader, Tx,
        },
    };

    fn signing_key(seed: u8) -> SigningKey {
        SigningKey::from_bytes(&[seed; 32])
    }

    fn signing_address(seed: u8) -> String {
        hex::encode(signing_key(seed).verifying_key().to_bytes())
    }

    fn transfer_args(to: &str, amount: u128) -> Vec<u8> {
        serde_json::to_vec(&CashTransferArgs {
            to: to.to_string(),
            amount,
        })
        .unwrap()
    }

    fn sign_tx(mut tx: Tx, seed: u8) -> Tx {
        let sk = signing_key(seed);
        tx.sender_pubkey = hex::encode(sk.verifying_key().to_bytes());
        tx.sig.clear();
        tx.sig = hex::encode(sk.sign(&canonical_unsigned_payload(&tx)).to_bytes());
        tx
    }

    fn transfer_tx(seed: u8, nonce: u64, to: &str, amount: u128, tip: u64, fee_limit: u64) -> Tx {
        sign_tx(
            Tx {
                nonce,
                sender_pubkey: String::new(),
                module: "cash".to_string(),
                method: "transfer".to_string(),
                args: transfer_args(to, amount),
                tip,
                fee_limit,
                sig: String::new(),
            },
            seed,
        )
    }

    fn temp_dir() -> TempDir {
        tempfile::tempdir().unwrap()
    }

    fn temp_state() -> ChainState {
        let db = sled::Config::new().temporary(true).open().unwrap();
        ChainState::empty(db)
    }

    fn settings_for(dir: &Path) -> Settings {
        Settings {
            data_dir: dir.display().to_string(),
            http_addr: "127.0.0.1:0".to_string(),
            p2p_addr: "127.0.0.1:0".to_string(),
            p2p_auto_port: false,
            p2p_advertised_host: None,
            p2p_advertised_port: None,
            p2p_advertised_port_auto: false,
            allow_private_peer_addresses: true,
            miner_address: "0".repeat(64),
            mining_enabled: false,
            alpha_airdrop_enabled: false,
            mining_threads: 0,
            seed_peers: vec![],
        }
    }

    async fn open_node(dir: &TempDir) -> ChainState {
        let settings = settings_for(dir.path());
        let mut chain = ChainState::open_with_genesis(&settings.data_dir).unwrap();
        crate::node::bootstrap::bootstrap_chain(&mut chain, &settings).unwrap();
        let genesis_hash = chain.block_at(0).unwrap().hash().to_string();
        store_height_index(&chain, 0, &genesis_hash).unwrap();
        let current_height = chain.current_height();
        let _ = crate::chain::snapshots::restore_latest_snapshot(&mut chain, current_height);
        chain
    }

    fn canonical_test_block(chain: &mut ChainState, tx: Tx) -> Block {
        let parent_hash = chain.tip_hash();
        let height = chain.current_height() + 1;
        let timestamp = chain
            .block_at(chain.current_height())
            .unwrap()
            .header
            .timestamp
            + TARGET_BLOCK_TIME;

        let mut exec_state = TxExecutionState::from_balances_and_nonces(
            chain.balances.clone(),
            chain.nonces.clone(),
        );
        simulate_tx_execution(&mut exec_state, &tx).unwrap();
        chain.balances = exec_state.balances;
        chain.nonces = exec_state.nonces;

        let state_root = "11".repeat(32);
        let mut block = Block {
            header: BlockHeader {
                parent_hash,
                number: height,
                timestamp,
                difficulty: chain.difficulty,
                nonce: 0,
                pow_hash: format!("{:064x}", height + 0xabc),
                state_root: state_root.clone(),
                tx_root: String::new(),
                miner: signing_address(99),
            },
            txs: vec![coinbase_tx(height), tx],
            weight: 0,
        };
        block.header.tx_root = block.compute_tx_root();
        block
    }

    fn persist_canonical_block(chain: &mut ChainState, block: &Block) {
        store_block(chain, block).unwrap();
        store_height_index(chain, block.height(), block.hash()).unwrap();
        let cumulative = chain
            .cumulative_work
            .values()
            .next_back()
            .copied()
            .unwrap_or(0)
            + block.header.difficulty as u128;
        chain.blocks.push(block.clone());
        chain
            .canon_index
            .insert(block.hash().to_string(), block.height());
        chain
            .cumulative_work
            .insert(block.hash().to_string(), cumulative);
        chain.cached_state_root = Some((block.height(), block.header.state_root.clone()));
        persist_tip(chain).unwrap();
    }

    fn api_state(chain: Arc<Mutex<ChainState>>) -> NodeApiState {
        NodeApiState::new(chain, Arc::new(crate::mempool::Mempool::new()))
    }

    async fn router_response<T: DeserializeOwned>(router: Router, uri: String) -> (StatusCode, T) {
        let response = router
            .oneshot(Request::builder().uri(uri).body(Body::empty()).unwrap())
            .await
            .unwrap();
        let status = response.status();
        let bytes = body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        let value = serde_json::from_slice(&bytes).unwrap();
        (status, value)
    }

    async fn router_raw_response(
        router: Router,
        uri: String,
    ) -> (StatusCode, Option<String>, String) {
        let response = router
            .oneshot(Request::builder().uri(uri).body(Body::empty()).unwrap())
            .await
            .unwrap();
        let status = response.status();
        let content_type = response
            .headers()
            .get(axum::http::header::CONTENT_TYPE)
            .and_then(|value| value.to_str().ok())
            .map(str::to_owned);
        let bytes = body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        (
            status,
            content_type,
            String::from_utf8(bytes.to_vec()).unwrap(),
        )
    }

    #[tokio::test]
    async fn balance_and_nonce_endpoints_return_canonical_state() {
        let dir = temp_dir();
        let mut chain = open_node(&dir).await;
        let account = signing_address(1);
        chain.credit_balance(&account, 42_000);
        chain.advance_nonce(&account, 7);

        let state = Arc::new(Mutex::new(chain));
        let router = api_router(api_state(state.clone()));

        let (balance_status, balance): (StatusCode, AccountBalanceSnapshot) =
            router_response(router.clone(), format!("/balance/{}", account)).await;
        let (nonce_status, nonce): (StatusCode, AccountNonceSnapshot) =
            router_response(router.clone(), format!("/nonce/{}", account)).await;
        let unknown = signing_address(2);
        let (_, unknown_balance): (StatusCode, AccountBalanceSnapshot) =
            router_response(router.clone(), format!("/balance/{}", unknown)).await;
        let (_, unknown_nonce): (StatusCode, AccountNonceSnapshot) =
            router_response(router.clone(), format!("/nonce/{}", unknown)).await;

        assert_eq!(balance_status, StatusCode::OK);
        assert_eq!(nonce_status, StatusCode::OK);
        assert_eq!(
            balance,
            AccountBalanceSnapshot {
                address: account.clone(),
                exists: true,
                balance: 42_000
            }
        );
        assert_eq!(
            nonce,
            AccountNonceSnapshot {
                address: account.clone(),
                exists: true,
                nonce: 7
            }
        );
        assert_eq!(
            unknown_balance,
            AccountBalanceSnapshot {
                address: unknown.clone(),
                exists: false,
                balance: 0
            }
        );
        assert_eq!(
            unknown_nonce,
            AccountNonceSnapshot {
                address: unknown,
                exists: false,
                nonce: 0
            }
        );
    }

    #[tokio::test]
    async fn balance_and_nonce_use_the_same_account_existence_rule() {
        let mut chain = temp_state();
        let funded = signing_address(20);
        let used_nonce = signing_address(21);
        chain.balances.insert(funded.clone(), 42);
        chain.nonces.insert(used_nonce.clone(), 3);

        let router = api_router(api_state(Arc::new(Mutex::new(chain))));

        for (address, expected_balance, expected_nonce) in [(funded, 42, 0), (used_nonce, 0, 3)] {
            let (_, balance): (StatusCode, AccountBalanceSnapshot) =
                router_response(router.clone(), format!("/balance/{address}")).await;
            let (_, nonce): (StatusCode, AccountNonceSnapshot) =
                router_response(router.clone(), format!("/nonce/{address}")).await;

            assert_eq!(balance.address, address);
            assert_eq!(nonce.address, address);
            assert!(balance.exists);
            assert!(nonce.exists);
            assert_eq!(balance.balance, expected_balance);
            assert_eq!(nonce.nonce, expected_nonce);
        }
    }

    #[tokio::test]
    async fn read_only_routes_reject_noncanonical_identifiers_without_echoing_them() {
        let router = api_router(api_state(Arc::new(Mutex::new(temp_state()))));
        let invalid_values = [
            "A".repeat(64),
            "a".repeat(63),
            "a".repeat(65),
            "g".repeat(64),
        ];

        for hostile in invalid_values {
            for route in ["balance", "nonce"] {
                let (status, content_type, body) =
                    router_raw_response(router.clone(), format!("/{route}/{hostile}")).await;
                assert_eq!(status, StatusCode::BAD_REQUEST);
                assert_eq!(content_type.as_deref(), Some("application/json"));
                assert_eq!(
                    body,
                    "{\"status\":\"malformed_request\",\"error\":{\"code\":\"invalid_address\",\"message\":\"address must be exactly 64 lowercase hexadecimal characters\"}}"
                );
                assert!(!body.contains(&hostile));
            }

            let (status, content_type, body) =
                router_raw_response(router.clone(), format!("/transaction/{hostile}")).await;
            assert_eq!(status, StatusCode::BAD_REQUEST);
            assert_eq!(content_type.as_deref(), Some("application/json"));
            assert_eq!(
                body,
                "{\"status\":\"malformed_request\",\"error\":{\"code\":\"invalid_transaction_id\",\"message\":\"transaction identifier must be exactly 64 lowercase hexadecimal characters\"}}"
            );
            assert!(!body.contains(&hostile));
        }
    }

    #[tokio::test]
    async fn read_only_routes_map_invalid_utf8_path_rejections_to_wallet_errors() {
        let router = api_router(api_state(Arc::new(Mutex::new(temp_state()))));

        for route in ["balance", "nonce"] {
            let (status, content_type, body) =
                router_raw_response(router.clone(), format!("/{route}/%FF")).await;
            assert_eq!(status, StatusCode::BAD_REQUEST);
            assert_eq!(content_type.as_deref(), Some("application/json"));
            assert_eq!(
                body,
                "{\"status\":\"malformed_request\",\"error\":{\"code\":\"invalid_address\",\"message\":\"address must be exactly 64 lowercase hexadecimal characters\"}}"
            );
            assert!(!body.contains("%FF"));
        }

        let (status, content_type, body) =
            router_raw_response(router, "/transaction/%FF".to_string()).await;
        assert_eq!(status, StatusCode::BAD_REQUEST);
        assert_eq!(content_type.as_deref(), Some("application/json"));
        assert_eq!(
            body,
            "{\"status\":\"malformed_request\",\"error\":{\"code\":\"invalid_transaction_id\",\"message\":\"transaction identifier must be exactly 64 lowercase hexadecimal characters\"}}"
        );
        assert!(!body.contains("%FF"));
    }

    #[tokio::test]
    async fn read_only_endpoints_survive_restart() {
        let dir = temp_dir();
        let mut chain = open_node(&dir).await;
        let account = signing_address(3);
        chain.credit_balance(&account, 9_999);
        chain.advance_nonce(&account, 4);
        save_snapshot(&chain, chain.current_height()).unwrap();

        drop(chain);

        let mut restarted = open_node(&dir).await;
        let restarted_height = restarted.current_height();
        let restored_height =
            crate::chain::snapshots::restore_latest_snapshot(&mut restarted, restarted_height)
                .unwrap();
        assert_eq!(restored_height, 0);

        let state = Arc::new(Mutex::new(restarted));
        let router = api_router(api_state(state));
        let (balance_status, balance): (StatusCode, AccountBalanceSnapshot) =
            router_response(router.clone(), format!("/balance/{}", account)).await;
        let (nonce_status, nonce): (StatusCode, AccountNonceSnapshot) =
            router_response(router.clone(), format!("/nonce/{}", account)).await;

        assert_eq!(balance_status, StatusCode::OK);
        assert_eq!(nonce_status, StatusCode::OK);
        assert_eq!(balance.balance, 9_999);
        assert!(balance.exists);
        assert_eq!(nonce.nonce, 4);
        assert!(nonce.exists);
    }

    #[tokio::test]
    async fn transaction_lookup_returns_mined_tx_and_unknown_tx_returns_missing() {
        let dir = temp_dir();
        let mut chain = open_node(&dir).await;
        let sender = signing_address(4);
        let recipient = signing_address(5);
        chain.credit_balance(&sender, 50_000);

        let tx = transfer_tx(4, 0, &recipient, 10_000, 5, MIN_CASH_TRANSFER_FEE_LIMIT);
        let tx_id = canonical_tx_id(&tx);
        let block = canonical_test_block(&mut chain, tx.clone());
        persist_canonical_block(&mut chain, &block);
        save_snapshot(&chain, chain.current_height()).unwrap();

        let state = Arc::new(Mutex::new(chain));
        let router = api_router(api_state(state));
        let (status, lookup): (StatusCode, TransactionLookupSnapshot) =
            router_response(router.clone(), format!("/transaction/{}", tx_id)).await;
        let (_, missing): (StatusCode, TransactionLookupSnapshot) =
            router_response(router, format!("/transaction/{}", "ff".repeat(32))).await;

        assert_eq!(status, StatusCode::OK);
        assert!(lookup.found);
        assert_eq!(lookup.tx_id, tx_id);
        assert_eq!(lookup.block_height, Some(1));
        assert_eq!(lookup.tx, Some(tx));
        assert!(!missing.found);
        assert_eq!(missing.block_hash, None);
        assert_eq!(missing.tx, None);
    }
}
