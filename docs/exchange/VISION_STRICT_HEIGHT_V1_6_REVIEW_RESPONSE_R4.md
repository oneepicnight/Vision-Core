# Vision-Core v1.6-r4 — Response to r3 Independent Re-review

- Accepted r2 design: commit `06445a841f8273e48c7921f8a7ba0f146c6c80b4`,
  tree `21bf475c5e02de3fe147f5f6f228c4e8d784fb01`
- Rejected r3 review object: commit
  `8dcea05860902dbcf7dd8eed11ce8dbedc183e8e`, tree
  `9eb9c49c771ddd81d49f99b7eccf7ccb70bdfc10`
- R3 disposition: **REVISE AND RE-REVIEW**
- R3 review-output manifest SHA-256:
  `8aeffc7ec62cfba278349f51cab3bc85c259be937cb188a4d904fbcdea96bc78`
- R4 status: corrected design proposed for fresh independent re-review
- Runtime/Cargo/database changes: none
- Implementation and every downstream action: **NO-GO**

## Revision rule

The accepted r2 object, rejected r3 commit/tree, and exact read-only r3 review
output remain preserved. This response does not rewrite either object. The
normative r3-named downgrade, incident, and rollout documents are revised only
in the new r4 correction object because r3 was not accepted.

## Finding disposition

| Finding | R3 result | R4 correction | Status |
| --- | --- | --- | --- |
| `SH16-R3-017` | MEDIUM; split normative authority | ADR 0016, the consensus specification, and the rollout plan now designate downgrade prevention r3 and incident runbook r3 as normative. R2 links are explicitly historical evidence only. | **CORRECTED; RE-REVIEW REQUIRED** |
| `SH16-R3-018` | MEDIUM; metadata/filesystem overhead and post-copy measurements absent | The signed policy now binds allocation-unit/accounting adapters, evidence-metadata and filesystem-overhead budgets, checked arithmetic, actual allocated retained bytes, and pre-copy projections. Before quarantine open it remeasures actual free bytes, attempt allocation, retained allocation/count, and rejects growth or any exceeded budget/ceiling as `INCOMPLETE`. | **CORRECTED; RE-REVIEW REQUIRED** |
| `SH16-R3-019` | LOW; final rename/directory durability not established | A signed reviewed platform durability adapter must flush the temporary marker, perform a no-replace atomic rename, durably persist containing-directory metadata, reopen the final marker through the pinned handle, and verify identity/bytes/hash/state. Unsupported, failed, or ambiguous persistence remains `INCOMPLETE`. | **CORRECTED; RE-REVIEW REQUIRED** |
| `SH16-R2-014` | CLOSED by r3 review | Preserved r1/r2 bytes remain unchanged. | **CLOSED; PRESERVED** |
| `SH16-R2-015` | CLOSED by r3 review | Origin and directive attack coverage remains unchanged. | **CLOSED; PRESERVED** |
| `SH16-R2-016` | Locally corrected; closure blocked by r3 authority split | Phase 4 still requires `DOWN-001` through `DOWN-012`; the authority split is removed. | **CORRECTED; RE-REVIEW REQUIRED** |

## Capacity and state invariant

The new budget is a checked upper bound over payload allocation rounding,
evidence metadata, filesystem metadata/journal overhead, copy-tool temporary
allocation, and already retained evidence. Logical source bytes alone are not
a capacity measure. A successful pre-copy projection cannot substitute for
post-copy measurements.

`ATTEMPT_COMPLETE.json` is necessary but not sufficient by name or existence.
The attempt evaluates to `COMPLETE` only when its durable rename/directory
barrier, final reopen/identity verification, unchanged source/copy manifests,
post-copy reserve, attempt budget, retained count, and retained allocated-byte
ceiling all pass. Otherwise it remains `INCOMPLETE` and sled is never opened.

## Model evidence

- Preserved r2 independent model: 64/64 pass.
- Preserved r3 owner model: 50/50 pass.
- Prior reviewer independent model, unchanged against corrected text: 54/54
  pass (previously 46/54 on the rejected r3 object).
- Expanded r4 owner model: 75/75 pass.

These are design/contract models, not implementation or filesystem crash-safety
proof. A fresh reviewer must construct or adapt an independent model and attack
the revised exact object.

## Preserved boundaries

Consensus identity, terminal height, protocol `5`, diagnostic version `4`,
ruleset, schema `2`, excluded legacy import, no-checkpoint policy, cumulative-
work fork choice, census facts/signatures/limitations, and the accepted r2
object are unchanged. Implementation, migration, merge, release, deployment,
Desktop, wallet, VIS timelock, and Vision Exchange production remain **NO-GO**.
