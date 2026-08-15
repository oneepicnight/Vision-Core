# Vision-Core v1.6 Independent Model Evidence

- Classification: non-production review tooling/evidence
- Core dependency: none
- Future strict-height helper dependency: none
- Integer domain: unsigned 64-bit header numbers
- Branch rule: ordered exact parent identity followed by checked parent-relative height
- First-invalid behavior: stop at and report the first exact invalid block

The retained model is `strict_height_independent_model.ps1`. It returns only
`Accept`, `GenesisViolation`, `ParentHeightOverflow`,
`ParentRelativeHeightMismatch`, or `BrokenAncestry`.

## Pair vectors

| Vector | Parent -> child | Result |
| --- | --- | --- |
| HGT-001 | 0 -> 1 | Accept |
| HGT-002 | 0 -> 0 non-genesis | ParentRelativeHeightMismatch |
| HGT-003 | 0 -> 2 | ParentRelativeHeightMismatch |
| HGT-004 | 0 -> 100 | ParentRelativeHeightMismatch |
| HGT-005 | 0 -> `u64::MAX` | ParentRelativeHeightMismatch |
| HGT-006 | 100 -> 101 | Accept |
| HGT-007 | 100 -> 100 | ParentRelativeHeightMismatch |
| HGT-008 | 100 -> 102 | ParentRelativeHeightMismatch |
| HGT-009 | 100 -> 1 | ParentRelativeHeightMismatch |
| HGT-010 | `u64::MAX` -> any child | ParentHeightOverflow |
| GEN-001 | exact genesis identity with number 0 | Accept |
| GEN-002 | genesis identity with number 1 | GenesisViolation |

## Branch vectors

| Vector | Ordered headers | Result | First invalid block |
| --- | --- | --- | --- |
| BR-VALID-HIGHER-WORK | G(0), A(1), B(2) | Accept; remains eligible for existing work comparison | none |
| BR-MALFORMED-GREATER-WORK | G(0), A(1), C(3) | ParentRelativeHeightMismatch regardless of advertised/derived work | C |
| BR-BROKEN-ANCESTRY | G(0), D(1) with `D.parent != G` | BrokenAncestry | D |

## Interpretation

Genesis identity is supplied independently of the candidate's claimed number.
For a non-genesis header, exact parent identity is checked before height. A
parent at `u64::MAX` has no valid child. Work is deliberately absent from the
validity model: only a fully valid branch may reach the existing fork-choice
comparison.
