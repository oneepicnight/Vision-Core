# Vision-Core v1.6-r1 Independent Model Evidence

- Candidate: `2586fad9ea81e45d9ddbc1418c9b60943abf1b53`
- Tree: `d769fe6c1210c38da409ce6bb9d14d5d560b2b40`
- Model: `VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_MODEL.ps1`
- Classification: non-production review tooling
- Core dependency: none
- Database access: none
- Result: **30 PASS, 1 FAIL, 31 total**

## Prior model

The byte-preserved prior independent model was rerun from
`docs/exchange/review/strict_height_independent_model.ps1`. All 15 original
vectors passed: 12 pair/genesis vectors and 3 ordered-branch vectors.

## r1 model coverage

The independent r1 model represents:

- parent-relative height with `MAX_BLOCK_HEIGHT = 269_107_199`;
- `MAX-1 -> MAX` acceptance and terminal rejection of every child of `MAX`;
- rejection of an above-maximum child and a `u64::MAX` parent;
- ordered ancestry and malformed greater-work branch ineligibility;
- `COMPLETE`/two-signature/same-filesystem/atomic-pointer/identity/control/
  semantic-replay admission requirements;
- supported protocol-4 `chain.db` path semantics against the strict root and
  strict store directory;
- strict configuration ambiguity and downgrade-residue rejection;
- signed directive key, expiry, sequence, prior-hash, and launch identity; and
- the exact incident transitions printed in the r1 runbook.

All height, branch, migration, downgrade, and directive-authentication vectors
passed the modeled contract. The only failure was:

| Vector | Required | Documented transition result | Status |
| --- | --- | --- | --- |
| `R1-INC-007` | `PARTIAL_LAUNCH -> HALT_DECLARED` allowed | Denied by the runbook's exhaustive transition graph | **FAIL** |

The runbook says only the printed transitions are allowed. That graph permits
`PARTIAL_LAUNCH -> ACTIVE` but not `PARTIAL_LAUNCH -> HALT_DECLARED`, while the
same runbook requires objective network-wide halt triggers and a mandatory
partial-launch halt rehearsal. The rollout plan also draws halt/recovery only
from `ACTIVE`. This is the executable contradiction recorded as the remaining
blocking portion of `SH16-003`.

## Command and exit status

```powershell
& .\docs\exchange\review\strict_height_independent_model.ps1
# 15 PASS, exit 0

& .\VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_MODEL.ps1
# SUMMARY pass=30 fail=1 total=31, exit 1
```

The nonzero r1-model exit is expected review evidence: it reports a design
conformance failure rather than a tooling crash.

## Implementation-dependent limits

This design-only model cannot execute filesystem crash injection, durable
rename semantics, Ed25519 verification, sled open behavior, four-node process
shutdown, evidence-copy custody, or corrected-release distribution because no
r1 implementation exists and runtime modification was prohibited. The
`MIG-*`, `DOWN-*`, and `INC-*` cases requiring those effects remain mandatory
future implementation gates. Their design contracts were table-topped in the
re-review report.
