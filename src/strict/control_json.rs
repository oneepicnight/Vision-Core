//! Canonical control-object bytes and detached Ed25519 verification.

use std::collections::BTreeMap;

use anyhow::{anyhow, bail, ensure, Result};
use ed25519_dalek::{Signature, VerifyingKey};
use serde_json::Value;
use sha2::{Digest, Sha256};

pub const RELEASE_KEY_ID_DOMAIN: &[u8] = b"VISION-STRICT-ED25519-KEY-ID-V1\0";
pub const MIGRATION_REPORT_DOMAIN: &[u8] = b"VISION-STRICT-MIGRATION-V1\0";
pub const INCIDENT_DIRECTIVE_DOMAIN: &[u8] = b"VISION-STRICT-INCIDENT-V1\0";

fn write_value(value: &Value, output: &mut Vec<u8>) -> Result<()> {
    match value {
        Value::Null => output.extend_from_slice(b"null"),
        Value::Bool(true) => output.extend_from_slice(b"true"),
        Value::Bool(false) => output.extend_from_slice(b"false"),
        Value::Number(number) if number.is_i64() || number.is_u64() => {
            output.extend_from_slice(number.to_string().as_bytes());
        }
        Value::Number(_) => bail!("floating-point numbers are forbidden in canonical controls"),
        Value::String(string) => {
            output.extend_from_slice(serde_json::to_string(string)?.as_bytes());
        }
        Value::Array(values) => {
            output.push(b'[');
            for (index, item) in values.iter().enumerate() {
                if index != 0 {
                    output.push(b',');
                }
                write_value(item, output)?;
            }
            output.push(b']');
        }
        Value::Object(values) => {
            output.push(b'{');
            let sorted: BTreeMap<&str, &Value> = values
                .iter()
                .map(|(key, value)| (key.as_str(), value))
                .collect();
            for (index, (key, item)) in sorted.into_iter().enumerate() {
                if index != 0 {
                    output.push(b',');
                }
                output.extend_from_slice(serde_json::to_string(key)?.as_bytes());
                output.push(b':');
                write_value(item, output)?;
            }
            output.push(b'}');
        }
    }
    Ok(())
}

/// Produce UTF-8 canonical JSON with sorted object keys, no insignificant
/// whitespace, no raw CR bytes, and exactly one trailing LF.
pub fn canonical_json_bytes(value: &Value) -> Result<Vec<u8>> {
    let mut output = Vec::new();
    write_value(value, &mut output)?;
    ensure!(
        !output.contains(&b'\r'),
        "canonical output contains CR byte"
    );
    output.push(b'\n');
    Ok(output)
}

pub fn sha256(bytes: &[u8]) -> [u8; 32] {
    Sha256::digest(bytes).into()
}

pub fn domain_separated_digest(domain: &[u8], canonical_bytes: &[u8]) -> [u8; 32] {
    let mut hasher = Sha256::new();
    hasher.update(domain);
    hasher.update(canonical_bytes);
    hasher.finalize().into()
}

pub fn stable_key_id(public_key_raw: &[u8]) -> Result<String> {
    ensure!(
        public_key_raw.len() == 32,
        "Ed25519 public key must be exactly 32 raw bytes"
    );
    Ok(hex::encode(domain_separated_digest(
        RELEASE_KEY_ID_DOMAIN,
        public_key_raw,
    )))
}

pub fn verify_detached_digest_signature(
    public_key_raw: &[u8],
    signature_raw: &[u8],
    digest: &[u8; 32],
) -> Result<()> {
    let public_key: [u8; 32] = public_key_raw
        .try_into()
        .map_err(|_| anyhow!("Ed25519 public key must be exactly 32 raw bytes"))?;
    let signature_bytes: [u8; 64] = signature_raw
        .try_into()
        .map_err(|_| anyhow!("Ed25519 signature must be exactly 64 raw bytes"))?;
    let key = VerifyingKey::from_bytes(&public_key)?;
    let signature = Signature::from_bytes(&signature_bytes);
    key.verify_strict(digest, &signature)
        .map_err(|error| anyhow!("Ed25519 signature verification failed: {error}"))
}

pub fn verify_canonical_control_signature(
    domain: &[u8],
    value: &Value,
    public_key_raw: &[u8],
    signature_raw: &[u8],
) -> Result<[u8; 32]> {
    let bytes = canonical_json_bytes(value)?;
    let digest = domain_separated_digest(domain, &bytes);
    verify_detached_digest_signature(public_key_raw, signature_raw, &digest)?;
    Ok(digest)
}

#[cfg(test)]
mod tests {
    use ed25519_dalek::{Signer, SigningKey};
    use serde_json::json;

    use super::*;

    #[test]
    fn canonical_bytes_sort_keys_and_end_in_one_lf() {
        let bytes = canonical_json_bytes(&json!({"z":2,"a":{"y":true,"x":"v"}})).unwrap();
        assert_eq!(bytes, b"{\"a\":{\"x\":\"v\",\"y\":true},\"z\":2}\n");
        assert!(!bytes.contains(&b'\r'));
        assert!(!bytes[..bytes.len() - 1].ends_with(b"\n"));
    }

    #[test]
    fn canonical_bytes_reject_float() {
        assert!(canonical_json_bytes(&json!({"bad":1.5})).is_err());
    }

    #[test]
    fn raw_detached_signature_round_trip_and_mutation_rejection() {
        let signing_key = SigningKey::from_bytes(&[7; 32]);
        let value = json!({"action":"halt","sequence":1});
        let bytes = canonical_json_bytes(&value).unwrap();
        let digest = domain_separated_digest(INCIDENT_DIRECTIVE_DOMAIN, &bytes);
        let signature = signing_key.sign(&digest).to_bytes();
        let public = signing_key.verifying_key().to_bytes();

        verify_detached_digest_signature(&public, &signature, &digest).unwrap();
        let mut changed = digest;
        changed[0] ^= 1;
        assert!(verify_detached_digest_signature(&public, &signature, &changed).is_err());
        assert!(verify_detached_digest_signature(&public[..31], &signature, &digest).is_err());
        assert!(verify_detached_digest_signature(&public, &signature[..63], &digest).is_err());
    }

    #[test]
    fn stable_key_id_is_lowercase_hex_and_domain_separated() {
        let public = [9u8; 32];
        let key_id = stable_key_id(&public).unwrap();
        assert_eq!(key_id.len(), 64);
        assert!(key_id
            .bytes()
            .all(|byte| byte.is_ascii_digit() || matches!(byte, b'a'..=b'f')));
        assert_ne!(key_id, hex::encode(sha256(&public)));
    }
}
