use std::sync::Arc;

use serde::{Deserialize, Serialize};
use tokio::sync::Mutex;

use crate::api::is_canonical_hex_32;
use crate::api::mining::MiningInfoResponse;
use crate::api::transactions::{
    submit_transaction as submit_transaction_service, TransactionSubmissionResult,
};
use crate::chain::{snapshots::save_snapshot, state_root::compute_state_root, ChainState};
use crate::mempool::Mempool;
use crate::miner::MinerManager;
use crate::node::recovery::{RecoveryState, RecoveryStatusSnapshot};
use crate::p2p::peer_manager::PeerManager;
use crate::types::transaction::canonical_tx_id;
use crate::types::Tx;

pub(crate) const WALLET_STATUS_SCHEMA_VERSION: &str = "3";

#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
pub(crate) struct MiningStatusSnapshot {
    pub available: bool,
    pub active: bool,
    pub blocks_found: u64,
    pub recovery_state: &'static str,
    pub paused_reason: Option<String>,
}

impl MiningStatusSnapshot {
    fn unavailable() -> Self {
        Self {
            available: false,
            active: false,
            blocks_found: 0,
            recovery_state: "normal",
            paused_reason: None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
pub(crate) struct NodeStatusSnapshot {
    pub version: &'static str,
    pub canonical_tip_height: u64,
    pub canonical_tip_hash: String,
    pub cached_state_root_height: Option<u64>,
    pub cached_state_root: Option<String>,
    pub mempool_size: usize,
    pub peer_count: usize,
    pub durable_peer_count: usize,
    pub active_inbound_sessions: usize,
    pub active_outbound_sessions: usize,
    pub transient_peer_count: usize,
    pub dialable_peer_count: usize,
    pub mining: MiningStatusSnapshot,
    pub recovery: RecoveryStatusSnapshot,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub(crate) struct AccountBalanceSnapshot {
    pub address: String,
    pub exists: bool,
    pub balance: u128,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub(crate) struct AccountNonceSnapshot {
    pub address: String,
    pub exists: bool,
    pub nonce: u64,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub(crate) struct TransactionLookupSnapshot {
    pub tx_id: String,
    pub found: bool,
    pub block_hash: Option<String>,
    pub block_height: Option<u64>,
    pub tx_index: Option<usize>,
    pub tx: Option<Tx>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
pub(crate) struct AlphaAirdropSnapshot {
    pub status: &'static str,
    pub scope: &'static str,
    pub address: String,
    pub amount: u128,
    pub balance: u128,
    pub canonical_tip_height: u64,
    pub cached_state_root: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) enum AlphaAirdropError {
    Disabled,
    InvalidAddress,
    ZeroAmount,
    StateRootComputationFailed,
    SnapshotPersistenceFailed,
}
#[derive(Clone)]
pub(crate) struct NodeApiState {
    chain: Arc<Mutex<ChainState>>,
    mempool: Arc<Mempool>,
    peer_manager: Option<Arc<PeerManager>>,
    miner_manager: Option<Arc<MinerManager>>,
    recovery_state: Arc<RecoveryState>,
    alpha_airdrop_enabled: bool,
}

impl NodeApiState {
    pub(crate) fn new(chain: Arc<Mutex<ChainState>>, mempool: Arc<Mempool>) -> Self {
        Self {
            chain,
            mempool,
            peer_manager: None,
            miner_manager: None,
            recovery_state: Arc::new(RecoveryState::new()),
            alpha_airdrop_enabled: false,
        }
    }

    pub(crate) fn with_peer_manager(mut self, peer_manager: Arc<PeerManager>) -> Self {
        self.peer_manager = Some(peer_manager);
        self
    }
    pub(crate) fn with_miner_manager(mut self, miner_manager: Arc<MinerManager>) -> Self {
        self.miner_manager = Some(miner_manager);
        self
    }

    pub(crate) fn with_recovery_state(mut self, recovery_state: Arc<RecoveryState>) -> Self {
        self.recovery_state = recovery_state;
        self
    }

    pub(crate) fn with_alpha_airdrop_enabled(mut self, enabled: bool) -> Self {
        self.alpha_airdrop_enabled = enabled;
        self
    }

    pub(crate) fn has_miner_manager(&self) -> bool {
        self.miner_manager.is_some()
    }

    pub(crate) fn alpha_airdrop_enabled(&self) -> bool {
        self.alpha_airdrop_enabled
    }

    pub(crate) async fn submit_transaction(&self, tx: Tx) -> TransactionSubmissionResult {
        let chain = self.chain.lock().await;
        submit_transaction_service(&chain, &self.mempool, tx)
    }

    pub(crate) async fn status_snapshot(&self) -> NodeStatusSnapshot {
        let (canonical_tip_height, canonical_tip_hash, cached_state_root_height, cached_state_root) = {
            let chain = self.chain.lock().await;
            let (cached_state_root_height, cached_state_root) = chain
                .cached_state_root
                .as_ref()
                .filter(|(_, root)| is_canonical_hex_32(root))
                .map(|(height, root)| (Some(*height), Some(root.clone())))
                .unwrap_or((None, None));

            (
                chain.current_height(),
                chain.tip_hash(),
                cached_state_root_height,
                cached_state_root,
            )
        };

        let mempool_size = self.mempool.len();
        let (
            peer_count,
            durable_peer_count,
            active_inbound_sessions,
            active_outbound_sessions,
            transient_peer_count,
            dialable_peer_count,
        ) = self
            .peer_manager
            .as_ref()
            .map(|peers| {
                let counts = peers.peer_counts();
                (
                    peers.connected_count(),
                    counts.durable_peers,
                    counts.active_inbound_sessions,
                    counts.active_outbound_sessions,
                    counts.transient_connections,
                    counts.dialable_peers,
                )
            })
            .unwrap_or((0, 0, 0, 0, 0, 0));
        let mut recovery = self.recovery_state.snapshot();
        recovery.local_tip_hash = canonical_optional_hash(recovery.local_tip_hash);
        recovery.remote_tip_hash = canonical_optional_hash(recovery.remote_tip_hash);
        let mining = self
            .miner_manager
            .as_ref()
            .map(|miner| {
                let stats = miner.stats();
                MiningStatusSnapshot {
                    available: true,
                    active: miner.is_mining() && !self.recovery_state.should_pause_mining(),
                    blocks_found: stats.blocks_found,
                    recovery_state: recovery.state,
                    paused_reason: recovery.reason.clone(),
                }
            })
            .unwrap_or_else(MiningStatusSnapshot::unavailable);

        NodeStatusSnapshot {
            version: WALLET_STATUS_SCHEMA_VERSION,
            canonical_tip_height,
            canonical_tip_hash,
            cached_state_root_height,
            cached_state_root,
            mempool_size,
            peer_count,
            durable_peer_count,
            active_inbound_sessions,
            active_outbound_sessions,
            transient_peer_count,
            dialable_peer_count,
            mining,
            recovery,
        }
    }
    pub(crate) async fn mining_info_snapshot(&self) -> MiningInfoResponse {
        let (height, difficulty) = {
            let chain = self.chain.lock().await;
            (chain.current_height(), chain.difficulty)
        };

        let recovery = self.recovery_state.snapshot();

        MiningInfoResponse {
            enabled: self.has_miner_manager(),
            height,
            difficulty,
            epoch: crate::pow::visionx::VISIONX_PARAMS.epoch(height),
            active: self
                .miner_manager
                .as_ref()
                .map(|miner| miner.is_mining())
                .unwrap_or(false)
                && !self.recovery_state.should_pause_mining(),
            recovery_state: recovery.state,
            paused_reason: recovery.reason,
            hash_rate_estimate: None,
        }
    }

    pub(crate) async fn balance_snapshot(&self, address: &str) -> AccountBalanceSnapshot {
        let chain = self.chain.lock().await;
        AccountBalanceSnapshot {
            address: address.to_string(),
            exists: account_exists(&chain, address),
            balance: chain.balance_of(address),
        }
    }

    pub(crate) async fn nonce_snapshot(&self, address: &str) -> AccountNonceSnapshot {
        let chain = self.chain.lock().await;
        AccountNonceSnapshot {
            address: address.to_string(),
            exists: account_exists(&chain, address),
            nonce: chain.nonce_of(address),
        }
    }

    pub(crate) async fn transaction_snapshot(&self, tx_id: &str) -> TransactionLookupSnapshot {
        {
            let chain = self.chain.lock().await;
            for (block_height, block) in chain.blocks.iter().enumerate() {
                for (tx_index, tx) in block.txs.iter().enumerate() {
                    if canonical_tx_id(tx) == tx_id {
                        return TransactionLookupSnapshot {
                            tx_id: tx_id.to_string(),
                            found: true,
                            block_hash: Some(block.hash().to_string()),
                            block_height: Some(block_height as u64),
                            tx_index: Some(tx_index),
                            tx: Some(tx.clone()),
                        };
                    }
                }
            }
        }

        if let Some(tx) = self.mempool.get(tx_id) {
            return TransactionLookupSnapshot {
                tx_id: tx_id.to_string(),
                found: true,
                block_hash: None,
                block_height: None,
                tx_index: None,
                tx: Some(tx),
            };
        }

        TransactionLookupSnapshot {
            tx_id: tx_id.to_string(),
            found: false,
            block_hash: None,
            block_height: None,
            tx_index: None,
            tx: None,
        }
    }

    pub(crate) async fn alpha_airdrop(
        &self,
        address: &str,
        amount: u128,
    ) -> Result<AlphaAirdropSnapshot, AlphaAirdropError> {
        if !self.alpha_airdrop_enabled {
            return Err(AlphaAirdropError::Disabled);
        }
        if address.len() != 64
            || !address
                .as_bytes()
                .iter()
                .all(|b| matches!(b, b'0'..=b'9' | b'a'..=b'f'))
        {
            return Err(AlphaAirdropError::InvalidAddress);
        }
        if amount == 0 {
            return Err(AlphaAirdropError::ZeroAmount);
        }

        let mut chain = self.chain.lock().await;
        let previous_balance = chain.balances.get(address).copied();
        let previous_cached_state_root = chain.cached_state_root.clone();

        chain.credit_balance(address, amount);

        let result = (|| -> Result<AlphaAirdropSnapshot, AlphaAirdropError> {
            let height = chain.current_height();
            let state_root = compute_state_root(&chain.balances, &chain.nonces)
                .map_err(|_| AlphaAirdropError::StateRootComputationFailed)?;
            chain.cached_state_root = Some((height, state_root.clone()));
            save_snapshot(&chain, height)
                .map_err(|_| AlphaAirdropError::SnapshotPersistenceFailed)?;

            Ok(AlphaAirdropSnapshot {
                status: "accepted",
                scope: "alpha_dev_only",
                address: address.to_string(),
                amount,
                balance: chain.balance_of(address),
                canonical_tip_height: height,
                cached_state_root: state_root,
            })
        })();

        if result.is_err() {
            match previous_balance {
                Some(balance) => {
                    chain.balances.insert(address.to_string(), balance);
                }
                None => {
                    chain.balances.remove(address);
                }
            }
            chain.cached_state_root = previous_cached_state_root;
        }

        result
    }
}

fn account_exists(chain: &ChainState, address: &str) -> bool {
    chain.balances.contains_key(address) || chain.nonces.contains_key(address)
}

fn canonical_optional_hash(value: Option<String>) -> Option<String> {
    value.filter(|hash| is_canonical_hex_32(hash))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::chain::accept::{apply_block, tests_helpers::make_test_block};
    use crate::config::constants::TARGET_BLOCK_TIME;
    use crate::genesis::genesis_block;
    use crate::p2p::peer_manager::PeerState;
    use crate::pow::visionx::VisionXParams;
    use crate::types::Tx;

    fn temp_state() -> ChainState {
        let db = sled::Config::new().temporary(true).open().unwrap();
        ChainState::empty(db)
    }

    fn placeholder_tx(nonce: u64) -> Tx {
        Tx {
            nonce,
            sender_pubkey: "aa".repeat(32),
            module: "cash".to_string(),
            method: "transfer".to_string(),
            args: vec![],
            tip: 0,
            fee_limit: 0,
            sig: "11".repeat(64),
        }
    }

    #[tokio::test]
    async fn status_snapshot_reports_real_read_only_node_state() {
        let chain = Arc::new(Mutex::new(temp_state()));
        let mempool = Arc::new(Mempool::new());
        let peer_manager = Arc::new(PeerManager::new());
        let miner_manager = Arc::new(MinerManager::new(VisionXParams::default()));

        let expected_tip_hash;
        let expected_state_root;
        {
            let mut chain_guard = chain.lock().await;
            let genesis = genesis_block();
            apply_block(&mut chain_guard, &genesis, None);
            let block = make_test_block(
                genesis.hash(),
                1,
                genesis.header.timestamp + TARGET_BLOCK_TIME,
                0xAA,
            );
            expected_tip_hash = block.hash().to_string();
            expected_state_root = block.header.state_root.clone();
            apply_block(&mut chain_guard, &block, None);
            chain_guard.cached_state_root = Some((1, expected_state_root.clone()));
        }

        assert!(mempool.insert(placeholder_tx(0)));
        assert!(mempool.insert(placeholder_tx(1)));
        peer_manager.upsert("127.0.0.1:9001", true);
        peer_manager.upsert("127.0.0.1:9002", false);
        peer_manager.set_state("127.0.0.1:9001", PeerState::Connected);
        peer_manager.set_state("127.0.0.1:9002", PeerState::KnownOnly);

        let state = NodeApiState::new(chain.clone(), mempool)
            .with_peer_manager(peer_manager)
            .with_miner_manager(miner_manager);

        let snapshot = state.status_snapshot().await;

        assert_eq!(snapshot.version, WALLET_STATUS_SCHEMA_VERSION);
        assert_eq!(snapshot.canonical_tip_height, 1);
        assert_eq!(snapshot.canonical_tip_hash, expected_tip_hash);
        assert_eq!(snapshot.cached_state_root_height, Some(1));
        assert_eq!(snapshot.cached_state_root, Some(expected_state_root));
        assert_eq!(snapshot.mempool_size, 2);
        assert_eq!(snapshot.peer_count, 1);
        assert!(snapshot.mining.available);
        assert!(!snapshot.mining.active);
        assert_eq!(snapshot.mining.blocks_found, 0);
        assert_eq!(snapshot.mining.recovery_state, "normal");
        assert_eq!(snapshot.mining.paused_reason, None);
        assert_eq!(snapshot.recovery.state, "normal");
    }

    #[tokio::test]
    async fn status_snapshot_does_not_mutate_chain_or_mempool() {
        let chain = Arc::new(Mutex::new(temp_state()));
        let mempool = Arc::new(Mempool::new());
        assert!(mempool.insert(placeholder_tx(0)));

        {
            let mut chain_guard = chain.lock().await;
            chain_guard.balances.insert("aa".repeat(32), 100);
            chain_guard.nonces.insert("aa".repeat(32), 7);
        }

        let state = NodeApiState::new(chain.clone(), mempool.clone());
        let before = {
            let chain_guard = chain.lock().await;
            (
                chain_guard.blocks.len(),
                chain_guard.balances.clone(),
                chain_guard.nonces.clone(),
                chain_guard.cached_state_root.clone(),
                mempool.list_ids(),
            )
        };

        let first = state.status_snapshot().await;
        let second = state.status_snapshot().await;

        let after = {
            let chain_guard = chain.lock().await;
            (
                chain_guard.blocks.len(),
                chain_guard.balances.clone(),
                chain_guard.nonces.clone(),
                chain_guard.cached_state_root.clone(),
                mempool.list_ids(),
            )
        };

        assert_eq!(first, second);
        assert_eq!(after, before);
    }

    #[tokio::test]
    async fn transaction_snapshot_returns_pending_mempool_tx() {
        let chain = Arc::new(Mutex::new(temp_state()));
        let mempool = Arc::new(Mempool::new());
        let tx = placeholder_tx(9);
        let tx_id = canonical_tx_id(&tx);
        assert!(mempool.insert(tx.clone()));

        let state = NodeApiState::new(chain, mempool);
        let snapshot = state.transaction_snapshot(&tx_id).await;

        assert!(snapshot.found);
        assert_eq!(snapshot.tx_id, tx_id);
        assert_eq!(snapshot.block_hash, None);
        assert_eq!(snapshot.block_height, None);
        assert_eq!(snapshot.tx_index, None);
        assert_eq!(snapshot.tx, Some(tx));
    }

    #[tokio::test]
    async fn status_snapshot_reports_higher_work_recovery_state() {
        let chain = Arc::new(Mutex::new(temp_state()));
        let mempool = Arc::new(Mempool::new());
        let miner_manager = Arc::new(MinerManager::new(VisionXParams::default()));
        let recovery = Arc::new(RecoveryState::new());
        recovery.begin_higher_work_recovery(
            "127.0.0.1:9009",
            crate::p2p::protocol::ChainSummary::new(83, Some("local".to_string()), 1754),
            crate::p2p::protocol::ChainSummary::new(81, Some("remote".to_string()), 1757),
        );

        let state = NodeApiState::new(chain, mempool)
            .with_miner_manager(miner_manager)
            .with_recovery_state(recovery);
        let snapshot = state.status_snapshot().await;

        assert_eq!(snapshot.recovery.state, "higher_work_recovery");
        assert_eq!(
            snapshot.recovery.peer_addr.as_deref(),
            Some("127.0.0.1:9009")
        );
        assert_eq!(snapshot.mining.recovery_state, "higher_work_recovery");
        assert!(!snapshot.mining.active);
        assert!(snapshot.mining.paused_reason.is_some());
        assert_eq!(snapshot.recovery.local_tip_hash, None);
        assert_eq!(snapshot.recovery.remote_tip_hash, None);
    }

    #[tokio::test]
    async fn status_snapshot_preserves_only_canonical_recovery_hashes() {
        let recovery = Arc::new(RecoveryState::new());
        let local_hash = "ab".repeat(32);
        let remote_hash = "12".repeat(32);
        recovery.begin_higher_work_recovery(
            "127.0.0.1:9009",
            crate::p2p::protocol::ChainSummary::new(83, Some(local_hash.clone()), 1754),
            crate::p2p::protocol::ChainSummary::new(81, Some(remote_hash.clone()), 1757),
        );

        let state = NodeApiState::new(Arc::new(Mutex::new(temp_state())), Arc::new(Mempool::new()))
            .with_recovery_state(recovery);
        let snapshot = state.status_snapshot().await;

        assert_eq!(snapshot.recovery.local_tip_hash, Some(local_hash));
        assert_eq!(snapshot.recovery.remote_tip_hash, Some(remote_hash));
    }

    #[tokio::test]
    async fn status_snapshot_does_not_emit_noncanonical_optional_hashes() {
        let chain = Arc::new(Mutex::new(temp_state()));
        chain.lock().await.cached_state_root = Some((7, "NOT-A-HASH".to_string()));
        let recovery = Arc::new(RecoveryState::new());
        recovery.begin_higher_work_recovery(
            "127.0.0.1:9009",
            crate::p2p::protocol::ChainSummary::new(7, Some("short".to_string()), 20),
            crate::p2p::protocol::ChainSummary::new(8, Some("F".repeat(64)), 21),
        );

        let snapshot = NodeApiState::new(chain, Arc::new(Mempool::new()))
            .with_recovery_state(recovery)
            .status_snapshot()
            .await;

        assert_eq!(snapshot.cached_state_root_height, None);
        assert_eq!(snapshot.cached_state_root, None);
        assert_eq!(snapshot.recovery.local_tip_hash, None);
        assert_eq!(snapshot.recovery.remote_tip_hash, None);
    }
    #[test]
    fn status_snapshot_json_schema_is_deterministic() {
        let snapshot = NodeStatusSnapshot {
            version: WALLET_STATUS_SCHEMA_VERSION,
            canonical_tip_height: 0,
            canonical_tip_hash: "00".repeat(32),
            cached_state_root_height: None,
            cached_state_root: None,
            mempool_size: 0,
            peer_count: 0,
            durable_peer_count: 0,
            active_inbound_sessions: 0,
            active_outbound_sessions: 0,
            transient_peer_count: 0,
            dialable_peer_count: 0,
            mining: MiningStatusSnapshot::unavailable(),
            recovery: crate::node::recovery::RecoveryState::new().snapshot(),
        };

        let json = serde_json::to_string(&snapshot).unwrap();
        assert_eq!(
            json,
            format!(
                "{{\"version\":\"{}\",\"canonical_tip_height\":0,\"canonical_tip_hash\":\"{}\",\"cached_state_root_height\":null,\"cached_state_root\":null,\"mempool_size\":0,\"peer_count\":0,\"durable_peer_count\":0,\"active_inbound_sessions\":0,\"active_outbound_sessions\":0,\"transient_peer_count\":0,\"dialable_peer_count\":0,\"mining\":{{\"available\":false,\"active\":false,\"blocks_found\":0,\"recovery_state\":\"normal\",\"paused_reason\":null}},\"recovery\":{{\"state\":\"normal\",\"peer_addr\":null,\"local_height\":null,\"local_work\":null,\"local_tip_hash\":null,\"remote_height\":null,\"remote_work\":null,\"remote_tip_hash\":null,\"reason\":null}}}}",
                WALLET_STATUS_SCHEMA_VERSION,
                "00".repeat(32),
            )
        );
    }
}
