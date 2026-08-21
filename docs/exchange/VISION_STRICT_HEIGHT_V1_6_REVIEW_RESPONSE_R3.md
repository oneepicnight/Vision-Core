# Vision-Core v1.6-r3 — Independent Re-review Response

- Accepted r2 design commit: `06445a841f8273e48c7921f8a7ba0f146c6c80b4`
- Accepted r2 design tree: `21bf475c5e02de3fe147f5f6f228c4e8d784fb01`
- R2 independent disposition: **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**
- R2 post-review owner acceptance: **COMPLETE — DESIGN ONLY**
- Census gate: **`SH16-005` CLOSED; COMPLETE THRESHOLD; NOT WAIVED**
- R3 status: proposed for fresh independent re-review
- Runtime/Cargo/database changes: none
- Implementation and deployment: **NO-GO**

## Revision rule

The accepted r2 commit, tree, reviewer report, findings, models, and evidence
remain unchanged. The owner authorized correction of the remaining MEDIUM/LOW
findings. Because `SH16-R2-013` changes a normative startup contract, these
corrections form a new exact r3 design object and do not silently amend the
accepted r2 object.

## Finding disposition

| Finding | R2 result | R3 correction | Status |
| --- | --- | --- | --- |
| `SH16-R2-013` | MEDIUM; startup evidence-copy destination/lifecycle under-specified | New r3 downgrade and incident documents freeze canonical paths, distinct-volume and anti-alias/nesting controls, signed capacity/count/byte limits, unique attempt state, exact copy verification, interruption behavior, and retention/supersession/destruction authority. | **CORRECTED; READY FOR RE-REVIEW** |
| `SH16-R2-014` | LOW; r2 package table omitted one `8` | The r3 package declares the preserved r1 input-manifest hash as `ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5`. The r2 package and preserved evidence are unchanged. | **CORRECTED; READY FOR RE-REVIEW** |
| `SH16-R2-015` | LOW evidence defect; owner model accepted two cross-origin targets and overstated channel attacks | Separate r3 owner model denies both cross-origin bindings and explicitly tests conflicting hashes, replay, expiry, wrong key/launch, skipped sequence, prior hash, and owner countersignature. Result: 50/50 pass. | **CORRECTED; READY FOR RE-REVIEW** |
| `SH16-R2-016` | LOW; rollout Phase 4 required only `DOWN-001`–`009` | The r3 rollout plan requires `DOWN-001` through `DOWN-012` and the evidence-copy subcases before mechanical downgrade qualification. | **CORRECTED; READY FOR RE-REVIEW** |

## R3 startup evidence-copy contract

The owner-signed launch manifest binds the policy, evidence root and final
handle/volume identity, node/store identities, minimum pre-copy free capacity,
minimum post-copy reserve, maximum retained count/bytes, and retention and
supersession authority.

Startup fails before sled open when any path is unsafe, aliased, nested,
redirected, or on the active-store volume; when capacity or signed ceilings are
insufficient; when the attempt ID is reused; when the durable incomplete marker
is absent; when source/copy manifests differ; or when the durable complete
marker is absent. Interrupted attempts remain evidence and cannot be promoted,
reused, or automatically deleted.

Only a later signed stopped-node backup can supersede a complete attempt.
Evidence destruction remains a separately owner-authorized offline operation
after the longer of 90 days or two independently qualified strict releases.
Reaching a signed retention ceiling halts startup; startup never frees space by
deleting evidence.

## Preserved boundaries

- Strict parent-relative height, maximum height, protocol `5`, consensus
  diagnostic version `4`, ruleset ID, schema `2`, and cumulative-work fork
  choice are unchanged.
- Legacy Vision Node and Constellation testnet import remains excluded.
- No checkpoint finality is introduced.
- The signed census facts and unmounted-USB limitation remain unchanged.
- Core implementation, database migration, merge, release, deployment,
  Desktop, wallet, VIS timelock, and Vision Exchange production remain NO-GO.

## Re-review request

A fresh reviewer must verify the exact r3 input manifest, rerun the owner model,
create or adapt an independent model, attack every path/capacity/attempt/
interruption/retention control, confirm the corrected r1 hash, and verify that
rollout Phase 4 cannot pass without `DOWN-010` through `DOWN-012`.

Return exactly one:

- **APPROVE R3 CORRECTIONS FOR POST-REVIEW OWNER ACCEPTANCE**;
- **REVISE AND RE-REVIEW**; or
- **REJECT DESIGN**.

Approval does not authorize implementation. Any accepted r3 object still
requires a separate owner disposition and a separately named implementation
authorization.
