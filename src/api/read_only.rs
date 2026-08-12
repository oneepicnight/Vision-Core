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
        http::{Method, Request, StatusCode},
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
            accept::{
                apply_block, apply_coinbase_reward,
                tests_helpers::{coinbase_tx, make_test_block},
                AcceptResult,
            },
            snapshots::save_snapshot,
            state::ChainState,
            state_root::compute_state_root,
            storage::{persist_tip, store_block, store_height_index},
        },
        config::{constants::TARGET_BLOCK_TIME, settings::Settings},
        mempool::Mempool,
        pow::{visionx::historical_block_digest, VISIONX_PARAMS},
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

    #[derive(Debug, Clone, Copy, PartialEq, Eq)]
    enum LookupResultKind {
        NotFound,
        Pending,
        Mined,
    }

    #[derive(Debug, Clone, PartialEq, Eq)]
    struct LookupRecord {
        method: &'static str,
        route: String,
        tx_id: String,
        request_number: usize,
        observed_at: u64,
        canonical_nonce: u64,
        result: LookupResultKind,
        submission_authority_invoked: bool,
        admission_authority_invoked: bool,
        signing_authority_invoked: bool,
        replacement_authority_invoked: bool,
    }

    #[derive(Debug, Clone, PartialEq)]
    struct LookupStateFingerprint {
        canonical_blocks: Vec<String>,
        canonical_index: std::collections::BTreeMap<String, u64>,
        cumulative_work: std::collections::BTreeMap<String, u128>,
        side_blocks: Vec<String>,
        balances: std::collections::BTreeMap<String, u128>,
        nonces: std::collections::BTreeMap<String, u64>,
        cached_state_root: Option<(u64, String)>,
        mempool_ids: Vec<String>,
        mempool_transactions: Vec<Tx>,
    }

    #[derive(Default)]
    struct LookupRecorder {
        records: Vec<LookupRecord>,
        explicit_admissions: usize,
        explicit_submissions: usize,
        signing_operations: usize,
        replacement_operations: usize,
    }

    impl LookupRecorder {
        fn admit(&mut self, mempool: &Mempool, tx: Tx, current_nonce: u64) {
            self.explicit_admissions += 1;
            let decision = mempool
                .admit(tx, current_nonce)
                .expect("wallet transaction should pass normal mempool admission");
            assert_eq!(decision, crate::mempool::AdmissionDecision::Accept);
        }

        async fn observe(
            &mut self,
            router: Router,
            chain: &Arc<Mutex<ChainState>>,
            mempool: &Mempool,
            tx_id: &str,
            sender: &str,
            observed_at: u64,
        ) -> TransactionLookupSnapshot {
            let before = lookup_state_fingerprint(chain, mempool).await;
            let authority_before = (
                mempool.admission_attempts(),
                self.explicit_submissions,
                self.signing_operations,
                self.replacement_operations,
            );
            let route = format!("/transaction/{tx_id}");
            let (status, snapshot): (StatusCode, TransactionLookupSnapshot) =
                router_response_with_method(router, Method::GET, route.clone()).await;
            assert_eq!(status, StatusCode::OK);
            let authority_after = (
                mempool.admission_attempts(),
                self.explicit_submissions,
                self.signing_operations,
                self.replacement_operations,
            );
            let after = lookup_state_fingerprint(chain, mempool).await;
            assert_eq!(after, before, "GET lookup must not mutate chain or mempool");
            assert_eq!(authority_after, authority_before);

            let result = if !snapshot.found {
                LookupResultKind::NotFound
            } else if snapshot.block_hash.is_some() {
                LookupResultKind::Mined
            } else {
                LookupResultKind::Pending
            };
            let canonical_nonce = chain.lock().await.nonce_of(sender);
            self.records.push(LookupRecord {
                method: "GET",
                route,
                tx_id: tx_id.to_string(),
                request_number: self.records.len() + 1,
                observed_at,
                canonical_nonce,
                result,
                submission_authority_invoked: authority_after.1 != authority_before.1,
                admission_authority_invoked: authority_after.0 != authority_before.0,
                signing_authority_invoked: authority_after.2 != authority_before.2,
                replacement_authority_invoked: authority_after.3 != authority_before.3,
            });
            snapshot
        }
    }

    async fn router_response_with_method<T: DeserializeOwned>(
        router: Router,
        method: Method,
        uri: String,
    ) -> (StatusCode, T) {
        let response = router
            .oneshot(
                Request::builder()
                    .method(method)
                    .uri(uri)
                    .body(Body::empty())
                    .unwrap(),
            )
            .await
            .unwrap();
        let status = response.status();
        let bytes = body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        (status, serde_json::from_slice(&bytes).unwrap())
    }

    async fn lookup_state_fingerprint(
        chain: &Arc<Mutex<ChainState>>,
        mempool: &Mempool,
    ) -> LookupStateFingerprint {
        let chain = chain.lock().await;
        let mut side_blocks: Vec<String> = chain.side_blocks.keys().cloned().collect();
        side_blocks.sort();
        let mempool_ids = mempool.list_ids();
        let mempool_transactions = mempool_ids
            .iter()
            .filter_map(|tx_id| mempool.get(tx_id))
            .collect();
        LookupStateFingerprint {
            canonical_blocks: chain
                .blocks
                .iter()
                .map(|block| block.hash().to_string())
                .collect(),
            canonical_index: chain
                .canon_index
                .iter()
                .map(|(hash, height)| (hash.clone(), *height))
                .collect(),
            cumulative_work: chain.cumulative_work.clone(),
            side_blocks,
            balances: chain.balances.clone(),
            nonces: chain.nonces.clone(),
            cached_state_root: chain.cached_state_root.clone(),
            mempool_ids,
            mempool_transactions,
        }
    }

    fn rehash_test_block(block: &mut Block) {
        block.header.tx_root = block.compute_tx_root();
        block.header.pow_hash.clear();
        let epoch = VISIONX_PARAMS.epoch(block.header.number);
        let digest = historical_block_digest(&VISIONX_PARAMS, epoch, &block.header)
            .expect("test block VisionX digest should build");
        block.header.pow_hash = hex::encode(digest);
        block.weight = block.txs.len() as u64;
    }

    struct TestBlockSpec<'a> {
        parent_hash: &'a str,
        height: u64,
        timestamp: u64,
        slot: u8,
        miner: &'a str,
        extra_txs: Vec<Tx>,
    }

    fn production_valid_test_block(
        spec: TestBlockSpec<'_>,
        balances: &std::collections::BTreeMap<String, u128>,
        nonces: &std::collections::BTreeMap<String, u64>,
    ) -> (Block, TxExecutionState) {
        let mut block = make_test_block(spec.parent_hash, spec.height, spec.timestamp, spec.slot);
        block.header.miner = spec.miner.to_string();
        block.txs.extend(spec.extra_txs);
        let mut state =
            TxExecutionState::from_balances_and_nonces(balances.clone(), nonces.clone());
        for tx in block.txs.iter().skip(1) {
            simulate_tx_execution(&mut state, tx).expect("test transaction should execute");
        }
        apply_coinbase_reward(&mut state, spec.miner, spec.height)
            .expect("test block should credit its coinbase reward");
        block.header.state_root = compute_state_root(&state.balances, &state.nonces)
            .expect("test block should compute its state root");
        rehash_test_block(&mut block);
        (block, state)
    }

    fn assert_exact_signed_envelope(actual: &Tx, expected: &Tx, expected_id: &str) {
        assert_eq!(canonical_tx_id(actual), expected_id);
        assert_eq!(actual, expected);
        assert_eq!(actual.sender_pubkey, expected.sender_pubkey);
        assert_eq!(actual.nonce, expected.nonce);
        assert_eq!(actual.args, expected.args);
        assert_eq!(actual.tip, expected.tip);
        assert_eq!(actual.fee_limit, expected.fee_limit);
        assert_eq!(actual.sig, expected.sig);

        let actual_args: CashTransferArgs = serde_json::from_slice(&actual.args).unwrap();
        let expected_args: CashTransferArgs = serde_json::from_slice(&expected.args).unwrap();
        assert_eq!(actual_args, expected_args);
    }

    async fn funded_wallet_chain(sender: &str) -> (ChainState, Block, u64) {
        let mut chain = temp_state();
        let genesis = crate::genesis::genesis_block();
        assert_eq!(
            apply_block(&mut chain, &genesis, None),
            AcceptResult::CanonExtension { height: 0 }
        );
        let timestamp = genesis.header.timestamp + TARGET_BLOCK_TIME;
        let (funding, _) = production_valid_test_block(
            TestBlockSpec {
                parent_hash: genesis.hash(),
                height: 1,
                timestamp,
                slot: 0x41,
                miner: sender,
                extra_txs: Vec::new(),
            },
            &chain.balances,
            &chain.nonces,
        );
        assert_eq!(
            apply_block(&mut chain, &funding, None),
            AcceptResult::CanonExtension { height: 1 }
        );
        (chain, funding, timestamp)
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

    #[tokio::test]
    async fn wallet_lookup_tracks_unknown_pending_mined_and_reorg_pending() {
        let sender = signing_address(7);
        let recipient = signing_address(8);
        let tx = transfer_tx(7, 0, &recipient, 25_000, 0, MIN_CASH_TRANSFER_FEE_LIMIT);
        let tx_id = canonical_tx_id(&tx);
        assert_exact_signed_envelope(&tx, &tx, &tx_id);

        let (chain, funding_block, funding_timestamp) = funded_wallet_chain(&sender).await;
        let funded_balances = chain.balances.clone();
        let funded_nonces = chain.nonces.clone();
        let mempool = Arc::new(Mempool::new());
        let chain = Arc::new(Mutex::new(chain));
        let router = api_router(NodeApiState::new(chain.clone(), mempool.clone()));
        let mut recorder = LookupRecorder::default();

        let unknown = recorder
            .observe(router.clone(), &chain, &mempool, &tx_id, &sender, 10)
            .await;
        assert_eq!(
            unknown,
            TransactionLookupSnapshot {
                tx_id: tx_id.clone(),
                found: false,
                block_hash: None,
                block_height: None,
                tx_index: None,
                tx: None,
            }
        );

        recorder.admit(&mempool, tx.clone(), 0);
        let pending = recorder
            .observe(router.clone(), &chain, &mempool, &tx_id, &sender, 20)
            .await;
        assert!(pending.found);
        assert_eq!(pending.tx_id, tx_id);
        assert_eq!(pending.block_hash, None);
        assert_eq!(pending.block_height, None);
        assert_eq!(pending.tx_index, None);
        assert_exact_signed_envelope(pending.tx.as_ref().unwrap(), &tx, &tx_id);

        let mined_block = {
            let chain = chain.lock().await;
            production_valid_test_block(
                TestBlockSpec {
                    parent_hash: funding_block.hash(),
                    height: 2,
                    timestamp: funding_timestamp + TARGET_BLOCK_TIME,
                    slot: 0x42,
                    miner: &"0".repeat(64),
                    extra_txs: vec![tx.clone()],
                },
                &chain.balances,
                &chain.nonces,
            )
            .0
        };
        {
            let mut chain = chain.lock().await;
            assert_eq!(
                apply_block(&mut chain, &mined_block, None),
                AcceptResult::CanonExtension { height: 2 }
            );
        }
        mempool.remove_confirmed(std::slice::from_ref(&tx_id));
        let mined = recorder
            .observe(router.clone(), &chain, &mempool, &tx_id, &sender, 30)
            .await;
        assert!(mined.found);
        assert_eq!(mined.tx_id, tx_id);
        assert_eq!(mined.block_hash.as_deref(), Some(mined_block.hash()));
        assert_eq!(mined.block_height, Some(2));
        assert_eq!(mined.tx_index, Some(1));
        assert_exact_signed_envelope(mined.tx.as_ref().unwrap(), &tx, &tx_id);

        let (side_two, side_two_state) = production_valid_test_block(
            TestBlockSpec {
                parent_hash: funding_block.hash(),
                height: 2,
                timestamp: funding_timestamp + TARGET_BLOCK_TIME,
                slot: 0x52,
                miner: &"1".repeat(64),
                extra_txs: Vec::new(),
            },
            &funded_balances,
            &funded_nonces,
        );
        let (side_three, _) = production_valid_test_block(
            TestBlockSpec {
                parent_hash: side_two.hash(),
                height: 3,
                timestamp: funding_timestamp + (2 * TARGET_BLOCK_TIME),
                slot: 0x53,
                miner: &"1".repeat(64),
                extra_txs: Vec::new(),
            },
            &side_two_state.balances,
            &side_two_state.nonces,
        );
        {
            let mut chain = chain.lock().await;
            assert_eq!(
                apply_block(&mut chain, &side_two, None),
                AcceptResult::SideChain { height: 2 }
            );
            assert_eq!(
                apply_block(&mut chain, &side_three, None),
                AcceptResult::CanonExtension { height: 3 }
            );
            let recovery = chain
                .pending_reorg_recovery
                .take()
                .expect("higher-work side chain should produce reorg recovery");
            let report = mempool.requeue_after_reorg(&chain, recovery);
            assert_eq!(report.accepted, vec![tx_id.clone()]);
            assert!(report.rejected.is_empty());
        }

        let reorg_pending = recorder
            .observe(router.clone(), &chain, &mempool, &tx_id, &sender, 1_000)
            .await;
        assert!(reorg_pending.found);
        assert_eq!(reorg_pending.block_hash, None);
        assert_eq!(reorg_pending.block_height, None);
        assert_eq!(reorg_pending.tx_index, None);
        assert_exact_signed_envelope(reorg_pending.tx.as_ref().unwrap(), &tx, &tx_id);

        let later_pending = recorder
            .observe(router, &chain, &mempool, &tx_id, &sender, 1_000_000)
            .await;
        assert_eq!(later_pending, reorg_pending);
        assert_eq!(recorder.explicit_admissions, 1);
        assert_eq!(recorder.explicit_submissions, 0);
        assert_eq!(recorder.signing_operations, 0);
        assert_eq!(recorder.replacement_operations, 0);
        assert_eq!(
            recorder
                .records
                .iter()
                .map(|record| record.result)
                .collect::<Vec<_>>(),
            vec![
                LookupResultKind::NotFound,
                LookupResultKind::Pending,
                LookupResultKind::Mined,
                LookupResultKind::Pending,
                LookupResultKind::Pending,
            ]
        );
        for (index, record) in recorder.records.iter().enumerate() {
            assert_eq!(record.method, "GET");
            assert_eq!(record.route, format!("/transaction/{tx_id}"));
            assert_eq!(record.tx_id, tx_id);
            assert_eq!(record.request_number, index + 1);
            assert!(!record.submission_authority_invoked);
            assert!(!record.admission_authority_invoked);
            assert!(!record.signing_authority_invoked);
            assert!(!record.replacement_authority_invoked);
        }
        assert_eq!(
            recorder
                .records
                .iter()
                .map(|record| record.observed_at)
                .collect::<Vec<_>>(),
            vec![10, 20, 30, 1_000, 1_000_000]
        );
    }

    #[tokio::test]
    async fn wallet_lookup_becomes_missing_when_reorg_advances_sender_nonce() {
        let sender = signing_address(7);
        let recipient = signing_address(8);
        let tx = transfer_tx(7, 0, &recipient, 25_000, 0, MIN_CASH_TRANSFER_FEE_LIMIT);
        let tx_id = canonical_tx_id(&tx);
        let alternate = transfer_tx(
            7,
            0,
            &signing_address(9),
            30_000,
            0,
            MIN_CASH_TRANSFER_FEE_LIMIT,
        );
        assert_ne!(canonical_tx_id(&alternate), tx_id);

        let (mut chain, funding_block, funding_timestamp) = funded_wallet_chain(&sender).await;
        let funded_balances = chain.balances.clone();
        let funded_nonces = chain.nonces.clone();
        let mined_block = production_valid_test_block(
            TestBlockSpec {
                parent_hash: funding_block.hash(),
                height: 2,
                timestamp: funding_timestamp + TARGET_BLOCK_TIME,
                slot: 0x62,
                miner: &"2".repeat(64),
                extra_txs: vec![tx.clone()],
            },
            &funded_balances,
            &funded_nonces,
        )
        .0;
        assert_eq!(
            apply_block(&mut chain, &mined_block, None),
            AcceptResult::CanonExtension { height: 2 }
        );

        let mempool = Arc::new(Mempool::new());
        let chain = Arc::new(Mutex::new(chain));
        let router = api_router(NodeApiState::new(chain.clone(), mempool.clone()));
        let mut recorder = LookupRecorder::default();
        let mined = recorder
            .observe(router.clone(), &chain, &mempool, &tx_id, &sender, 100)
            .await;
        assert_exact_signed_envelope(mined.tx.as_ref().unwrap(), &tx, &tx_id);

        let (winning_two, winning_two_state) = production_valid_test_block(
            TestBlockSpec {
                parent_hash: funding_block.hash(),
                height: 2,
                timestamp: funding_timestamp + TARGET_BLOCK_TIME,
                slot: 0x72,
                miner: &"3".repeat(64),
                extra_txs: vec![alternate],
            },
            &funded_balances,
            &funded_nonces,
        );
        let (winning_three, _) = production_valid_test_block(
            TestBlockSpec {
                parent_hash: winning_two.hash(),
                height: 3,
                timestamp: funding_timestamp + (2 * TARGET_BLOCK_TIME),
                slot: 0x73,
                miner: &"3".repeat(64),
                extra_txs: Vec::new(),
            },
            &winning_two_state.balances,
            &winning_two_state.nonces,
        );
        {
            let mut chain = chain.lock().await;
            assert_eq!(
                apply_block(&mut chain, &winning_two, None),
                AcceptResult::SideChain { height: 2 }
            );
            assert_eq!(
                apply_block(&mut chain, &winning_three, None),
                AcceptResult::CanonExtension { height: 3 }
            );
            let recovery = chain
                .pending_reorg_recovery
                .take()
                .expect("higher-work winning branch should produce recovery data");
            let report = mempool.requeue_after_reorg(&chain, recovery);
            assert!(report.accepted.is_empty());
            assert_eq!(report.rejected.len(), 1);
            assert_eq!(report.rejected[0].0, tx_id);
            assert_eq!(chain.nonce_of(&sender), 1);
        }

        for observed_at in [1_000, 10_000, 10_000_000] {
            let missing = recorder
                .observe(
                    router.clone(),
                    &chain,
                    &mempool,
                    &tx_id,
                    &sender,
                    observed_at,
                )
                .await;
            assert_eq!(
                missing,
                TransactionLookupSnapshot {
                    tx_id: tx_id.clone(),
                    found: false,
                    block_hash: None,
                    block_height: None,
                    tx_index: None,
                    tx: None,
                }
            );
        }

        assert_eq!(
            recorder
                .records
                .iter()
                .map(|record| (record.result, record.canonical_nonce))
                .collect::<Vec<_>>(),
            vec![
                (LookupResultKind::Mined, 1),
                (LookupResultKind::NotFound, 1),
                (LookupResultKind::NotFound, 1),
                (LookupResultKind::NotFound, 1),
            ]
        );
        assert!(recorder.records.iter().all(|record| {
            record.method == "GET"
                && record.route == format!("/transaction/{tx_id}")
                && record.tx_id == tx_id
                && !record.submission_authority_invoked
                && !record.admission_authority_invoked
                && !record.signing_authority_invoked
                && !record.replacement_authority_invoked
        }));
        assert_eq!(recorder.explicit_admissions, 0);
        assert_eq!(recorder.explicit_submissions, 0);
        assert_eq!(recorder.signing_operations, 0);
        assert_eq!(recorder.replacement_operations, 0);
        assert!(mempool.is_empty());
    }
}
