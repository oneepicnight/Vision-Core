//! Independent strict-height oracle over serialized cross-platform vectors.
//!
//! This module deliberately does not import the production helper.

#[derive(Debug, serde::Deserialize)]
struct Vector {
    id: String,
    parent_height: u64,
    candidate_height: u64,
    expected: String,
}

fn independent_outcome(parent_height: u64, candidate_height: u64) -> &'static str {
    let Some(expected_height) = parent_height.checked_add(1) else {
        return "InvalidParentHeightOverflow";
    };
    if parent_height >= 269_107_199 || candidate_height > 269_107_199 {
        return "TerminalHeightReached";
    }
    if candidate_height != expected_height {
        return "InvalidParentRelativeHeight";
    }
    "Accept"
}

#[test]
fn independent_serialized_vectors_match_frozen_r5_outcomes() {
    let vectors: Vec<Vector> = serde_json::from_str(include_str!(concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/tests/fixtures/strict_height_v1_6.json"
    )))
    .expect("strict-height vectors must be valid JSON");

    assert_eq!(vectors.len(), 11);
    for vector in vectors {
        assert_eq!(
            independent_outcome(vector.parent_height, vector.candidate_height),
            vector.expected,
            "independent outcome mismatch for {}",
            vector.id
        );
    }
}
