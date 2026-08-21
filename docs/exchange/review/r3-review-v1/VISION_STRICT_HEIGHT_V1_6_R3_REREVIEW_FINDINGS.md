# Vision-Core v1.6-r3 Independent Re-review Findings

- Reviewed commit: `8dcea05860902dbcf7dd8eed11ce8dbedc183e8e`
- Reviewed tree: `9eb9c49c771ddd81d49f99b7eccf7ccb70bdfc10`
- Disposition: **REVISE AND RE-REVIEW**

| ID | Severity | Result | Evidence | Required correction | Blocks r3 acceptance? |
| --- | --- | --- | --- | --- | --- |
| `SH16-R3-017` | MEDIUM | OPEN | ADR 0016 line 191 calls the r2 downgrade document normative. The consensus specification lines 319 and 327 delegates downgrade/incident authority to r2. The r3 rollout plan lines 15–16 also declares r2 governing. These references exclude the new r3 contract that is supposed to close `SH16-R2-013`. | Make the r3 downgrade prevention and incident runbook governing everywhere in the r3 object. Keep r2 references only as clearly historical evidence. Add a model vector that fails on any stale normative r2 reference. | **Yes** |
| `SH16-R3-018` | MEDIUM | OPEN | Downgrade r3 lines 133–145 defines `source_bytes` as store-file bytes and validates `minimum_free >= source_bytes + reserve`; no allowance covers marker/manifests, directories, allocation units, or copy-tool overhead, and no actual post-copy reserve check precedes open. | Bind a checked worst-case overhead budget and actual allocated/retained bytes. Recheck actual free space, reserve, count, and byte ceilings after copy and before quarantine open. Budget overrun or source growth stays incomplete and never opens. | **Yes** |
| `SH16-R3-019` | LOW | OPEN | Downgrade r3 lines 165–166 flushes `ATTEMPT_COMPLETE.json.tmp` and atomically renames it, but does not require durable persistence of the rename/parent-directory metadata before the marker authorizes open. | Require the reviewed platform-specific directory/rename durability barrier plus final-marker reopen, identity, byte/hash, and state verification before open. Ambiguity preserves `INCOMPLETE`. | **Yes** |
| `SH16-R2-014` | LOW | CLOSED | Raw r2 Git export reproduces all five preserved r1 hashes; the corrected input-manifest SHA-256 is `ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5`. | Preserve historical artifacts unchanged. | No |
| `SH16-R2-015` | LOW | CLOSED | Owner model 50/50 and the independent model both deny the two cross-origin first-direction targets and exercise the required directive attacks. | Preserve the corrected model/evidence. | No |
| `SH16-R2-016` | LOW | CORRECTED LOCALLY | Rollout Phase 4 explicitly requires `DOWN-001` through `DOWN-012`; 001–009 alone cannot pass. The stale governing references in `SH16-R3-017` still block coherent closure of the r3 object. | Correct governing references and retain the exact Phase 4 requirement. | Via `SH16-R3-017` |
| `SH16-R3-020` | Boundary | PRESERVED | Runtime/Cargo delta is empty; consensus/network/schema identities, census closure, legacy exclusion, no-checkpoint policy, fork choice, and downstream prohibitions remain unchanged. | Keep all downstream gates NO-GO. | N/A |

## Severity summary

| Severity | Open |
| --- | ---: |
| CRITICAL | 0 |
| HIGH | 0 |
| MEDIUM | 2 |
| LOW | 1 |

The r3 package requires zero open Critical, High, Medium, or Low findings for
approval. That threshold is not met.

