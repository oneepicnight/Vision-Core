//! Pure strict parent-relative-height validation.

use std::fmt;

use crate::config::constants::MAX_BLOCK_HEIGHT;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StrictHeightError {
    InvalidParentHeightOverflow {
        parent_hash: String,
        parent_height: u64,
    },
    InvalidParentRelativeHeight {
        parent_hash: String,
        parent_height: u64,
        candidate_height: u64,
        expected_height: u64,
    },
    TerminalHeightReached {
        parent_hash: String,
        parent_height: Option<u64>,
        candidate_height: u64,
        maximum_height: u64,
    },
}

impl fmt::Display for StrictHeightError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidParentHeightOverflow {
                parent_hash,
                parent_height,
            } => write!(
                f,
                "InvalidParentHeightOverflow: parent_hash={parent_hash} parent_height={parent_height}"
            ),
            Self::InvalidParentRelativeHeight {
                parent_hash,
                parent_height,
                candidate_height,
                expected_height,
            } => write!(
                f,
                "InvalidParentRelativeHeight: parent_hash={parent_hash} parent_height={parent_height} candidate_height={candidate_height} expected_height={expected_height}"
            ),
            Self::TerminalHeightReached {
                parent_hash,
                parent_height,
                candidate_height,
                maximum_height,
            } => match parent_height {
                Some(parent_height) => write!(
                    f,
                    "TerminalHeightReached: parent_hash={parent_hash} parent_height={parent_height} candidate_height={candidate_height} maximum_height={maximum_height}"
                ),
                None => write!(
                    f,
                    "TerminalHeightReached: parent_hash={parent_hash} parent_height=unresolved candidate_height={candidate_height} maximum_height={maximum_height}"
                ),
            },
        }
    }
}

impl std::error::Error for StrictHeightError {}

/// Validate a non-genesis child against its resolved parent.
///
/// The function allocates no memory proportional to either height and has no
/// side effects, so callers can invoke it before every dependent operation.
pub fn validate_child_height(
    parent_hash: &str,
    parent_height: u64,
    candidate_height: u64,
) -> Result<u64, StrictHeightError> {
    let expected_height = parent_height.checked_add(1).ok_or_else(|| {
        StrictHeightError::InvalidParentHeightOverflow {
            parent_hash: parent_hash.to_string(),
            parent_height,
        }
    })?;

    if parent_height >= MAX_BLOCK_HEIGHT || candidate_height > MAX_BLOCK_HEIGHT {
        return Err(StrictHeightError::TerminalHeightReached {
            parent_hash: parent_hash.to_string(),
            parent_height: Some(parent_height),
            candidate_height,
            maximum_height: MAX_BLOCK_HEIGHT,
        });
    }

    if candidate_height != expected_height {
        return Err(StrictHeightError::InvalidParentRelativeHeight {
            parent_hash: parent_hash.to_string(),
            parent_height,
            candidate_height,
            expected_height,
        });
    }

    Ok(expected_height)
}

/// Reject a candidate that is unconditionally above the strict maximum even
/// when its parent is not yet available. This prevents invalid high-numbered
/// blocks from entering the orphan pool.
pub fn validate_candidate_height_ceiling(
    parent_hash: &str,
    candidate_height: u64,
) -> Result<(), StrictHeightError> {
    if candidate_height > MAX_BLOCK_HEIGHT {
        return Err(StrictHeightError::TerminalHeightReached {
            parent_hash: parent_hash.to_string(),
            parent_height: None,
            candidate_height,
            maximum_height: MAX_BLOCK_HEIGHT,
        });
    }
    Ok(())
}

/// Construct the only valid child height for a resolved parent.
pub fn next_child_height(parent_hash: &str, parent_height: u64) -> Result<u64, StrictHeightError> {
    let candidate_height = parent_height.checked_add(1).ok_or_else(|| {
        StrictHeightError::InvalidParentHeightOverflow {
            parent_hash: parent_hash.to_string(),
            parent_height,
        }
    })?;
    validate_child_height(parent_hash, parent_height, candidate_height)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn accepts_exact_non_genesis_child() {
        assert_eq!(validate_child_height("aa", 0, 1), Ok(1));
        assert_eq!(
            validate_child_height("aa", MAX_BLOCK_HEIGHT - 1, MAX_BLOCK_HEIGHT),
            Ok(MAX_BLOCK_HEIGHT)
        );
    }

    #[test]
    fn rejects_gap_duplicate_and_regression() {
        for candidate in [0, 1, 4, 100] {
            assert!(matches!(
                validate_child_height("aa", 2, candidate),
                Err(StrictHeightError::InvalidParentRelativeHeight { .. })
            ));
        }
    }

    #[test]
    fn rejects_parent_arithmetic_overflow() {
        assert!(matches!(
            validate_child_height("aa", u64::MAX, 0),
            Err(StrictHeightError::InvalidParentHeightOverflow { .. })
        ));
    }

    #[test]
    fn rejects_every_child_of_terminal_height() {
        for candidate in [0, MAX_BLOCK_HEIGHT, MAX_BLOCK_HEIGHT + 1, u64::MAX] {
            assert!(matches!(
                validate_child_height("aa", MAX_BLOCK_HEIGHT, candidate),
                Err(StrictHeightError::TerminalHeightReached { .. })
            ));
        }
    }

    #[test]
    fn rejects_candidate_above_maximum_before_relative_mismatch() {
        assert!(matches!(
            validate_child_height("aa", 1, MAX_BLOCK_HEIGHT + 1),
            Err(StrictHeightError::TerminalHeightReached { .. })
        ));
    }

    #[test]
    fn candidate_construction_is_checked_and_terminal() {
        assert_eq!(next_child_height("aa", 0), Ok(1));
        assert!(matches!(
            next_child_height("aa", MAX_BLOCK_HEIGHT),
            Err(StrictHeightError::TerminalHeightReached { .. })
        ));
        assert!(matches!(
            next_child_height("aa", u64::MAX),
            Err(StrictHeightError::InvalidParentHeightOverflow { .. })
        ));
    }

    #[test]
    fn above_maximum_candidate_is_rejected_without_resolved_parent() {
        assert!(matches!(
            validate_candidate_height_ceiling("unknown", MAX_BLOCK_HEIGHT + 1),
            Err(StrictHeightError::TerminalHeightReached {
                parent_height: None,
                ..
            })
        ));
        assert!(validate_candidate_height_ceiling("unknown", MAX_BLOCK_HEIGHT).is_ok());
    }
}
