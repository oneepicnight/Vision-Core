# Vision-Core v1.6-r2 — Independent Re-review Response

- Reviewed r1 commit: `2586fad9ea81e45d9ddbc1418c9b60943abf1b53`
- Reviewed r1 tree: `d769fe6c1210c38da409ce6bb9d14d5d560b2b40`
- R1 re-review disposition: **REVISE AND RE-REVIEW**
- R2 status: proposed for independent re-review
- Runtime/Cargo/database changes: none
- Implementation and deployment: **NO-GO**

## Accepted evidence

The revision accepts the original 15/15 model result and the extended r1 result
of 30 passes and one design-conformance failure. `R1-INC-007` correctly exposed
that the exhaustive graph denied `PARTIAL_LAUNCH -> HALT_DECLARED` while the
runbook required that rehearsal.

The r1 re-review artifacts are preserved byte-for-byte under
`docs/exchange/review/`.

## Finding disposition

| Finding | R1 result | R2 correction | Re-review status |
| --- | --- | --- | --- |
| `SH16-001` | Closed in design | Copy-before-open migration contract unchanged. | **PRESERVED** |
| `SH16-002` | Prior HIGH closed | Mechanical path/config/schema isolation unchanged; startup ordering clarified under `SH16-R1-010`. | **PRESERVED** |
| `SH16-003` | HIGH / blocking | Exhaustive halt edges from `STAGED`, `PARTIAL_LAUNCH`, and `ACTIVE`; origin-bound abort/return/resume paths; continuing directive chain; aligned rehearsal and vectors. | **READY FOR RE-REVIEW** |
| `SH16-004` | Closed in design | Terminal-height contract unchanged. | **PRESERVED** |
| `SH16-005` | Open external gate | Signed census remains mandatory and unexecuted. | **OPEN; NOT WAIVED** |
| `SH16-006`–`009` | Closed/preserved | Identities, fork choice, and Exchange boundaries unchanged. | **PRESERVED** |
| `SH16-R1-010` | MEDIUM | Explicit Phase 1 pre-open filesystem/control checks and Phase 2 post-open/pre-service schema/key checks; sealed pre-open evidence copy; sled-recovery writes recorded. | **READY FOR RE-REVIEW** |
| `SH16-R1-011` | LOW | One authenticated channel suffices only for halt/evidence freeze; identical hash through both channels is mandatory for activation/recovery/amendment/return/resume. | **READY FOR RE-REVIEW** |
| `SH16-R1-012` | LOW | Reviewer hashes raw Git/export bytes with `core.autocrlf=false`; working-tree hashes are not compared with raw-object hashes. | **READY FOR RE-REVIEW** |

## Corrected exhaustive state contract

```text
DESIGN -> STAGED -> PARTIAL_LAUNCH -> ACTIVE

STAGED -> HALT_DECLARED
PARTIAL_LAUNCH -> HALT_DECLARED
ACTIVE -> HALT_DECLARED

HALT_DECLARED -> EVIDENCE_FROZEN
EVIDENCE_FROZEN -> RECOVERY_CANDIDATE
EVIDENCE_FROZEN -> LAUNCH_ABORTED              [pre-active only]
EVIDENCE_FROZEN -> RESET_OR_NEW_NETWORK_PENDING
RECOVERY_CANDIDATE -> REQUALIFYING
REQUALIFYING -> STAGED                          [pre-active only]
REQUALIFYING -> RESUME_AUTHORIZED               [ACTIVE origin only]
RESUME_AUTHORIZED -> ACTIVE
```

Every halt binds `origin_state`; the first post-evidence direction directive
then binds `recovery_target`. Both remain in the signed, sequenced,
prior-hash-chained directive record. Pre-active recovery repeats
`STAGED` and `PARTIAL_LAUNCH`; it cannot use `RESUME_AUTHORIZED`. Active
recovery cannot return to `STAGED`. `LAUNCH_ABORTED` is terminal for that launch
ID, and a retry starts a new manifest, ID, and directive chain.

A local halt is an immediate per-node safety overlay recorded by a signed
`LOCAL_HALT_RECORD`; it does not fabricate a network transition. The node stays
halted until valid network authority catches up.

## Re-review request

The reviewer must independently model every allowed and forbidden edge,
including the former failing `R1-INC-007`, and challenge the two-phase startup
and channel thresholds. Return exactly one:

- **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**;
- **REVISE AND RE-REVIEW**; or
- **REJECT DESIGN**.

Approval would not complete the census or authorize implementation, migration,
merge, release, deployment, VIS timelocks, or Vision Exchange production.