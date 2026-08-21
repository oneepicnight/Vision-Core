use crate::config::constants::{
    CONSENSUS_RULESET_ID, CONSENSUS_VERSION, MAX_BLOCK_HEIGHT, NETWORK_ID, PROTOCOL_VERSION,
    STRICT_DATABASE_MAGIC, STRICT_DATABASE_SCHEMA,
};

#[derive(Debug, Clone, PartialEq, Eq, serde::Serialize, serde::Deserialize)]
#[serde(deny_unknown_fields)]
pub struct StrictIdentity {
    pub consensus_version: u32,
    pub database_magic: String,
    pub database_schema: u32,
    pub genesis_hash: String,
    pub maximum_height: u64,
    pub network_id: String,
    pub protocol_version: u32,
    pub ruleset_id: String,
}

impl StrictIdentity {
    pub fn expected() -> Self {
        Self {
            consensus_version: CONSENSUS_VERSION,
            database_magic: STRICT_DATABASE_MAGIC.to_string(),
            database_schema: STRICT_DATABASE_SCHEMA,
            genesis_hash: crate::genesis::GENESIS_HASH.to_string(),
            maximum_height: MAX_BLOCK_HEIGHT,
            network_id: NETWORK_ID.to_string(),
            protocol_version: PROTOCOL_VERSION,
            ruleset_id: CONSENSUS_RULESET_ID.to_string(),
        }
    }

    pub fn validate_exact(&self) -> anyhow::Result<()> {
        let expected = Self::expected();
        anyhow::ensure!(
            self == &expected,
            "strict identity mismatch: expected {:?}, got {:?}",
            expected,
            self
        );
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn expected_identity_is_the_frozen_r5_tuple() {
        let identity = StrictIdentity::expected();
        assert_eq!(identity.protocol_version, 5);
        assert_eq!(identity.consensus_version, 4);
        assert_eq!(identity.database_schema, 2);
        assert_eq!(identity.maximum_height, 269_107_199);
        assert!(identity.validate_exact().is_ok());
    }

    #[test]
    fn changed_identity_fails_closed() {
        let mut identity = StrictIdentity::expected();
        identity.protocol_version = 4;
        assert!(identity.validate_exact().is_err());
    }
}
