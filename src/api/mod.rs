pub mod alpha;
pub mod mining;
pub mod peers;
pub mod read_only;
pub mod routes;
pub mod state;
pub mod status;
pub mod transactions;

pub(crate) fn is_canonical_hex_32(value: &str) -> bool {
    value.len() == 64
        && value
            .as_bytes()
            .iter()
            .all(|byte| matches!(byte, b'0'..=b'9' | b'a'..=b'f'))
}
