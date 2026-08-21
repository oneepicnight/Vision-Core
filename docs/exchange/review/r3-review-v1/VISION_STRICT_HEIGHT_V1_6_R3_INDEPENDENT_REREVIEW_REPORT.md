# Vision-Core v1.6-r3 Independent Adversarial Re-review

## Final disposition

**REVISE AND RE-REVIEW**

The r3 candidate closes `SH16-R2-014` and `SH16-R2-015`, and its Phase 4 text
correctly makes `DOWN-001` through `DOWN-012` mandatory. It does not yet close
`SH16-R2-013` as a coherent normative design object. Two MEDIUM and one LOW
findings remain in the r3 correction scope, so the package's zero-open-
Critical/High/Medium/Low approval threshold is not met.

No runtime or Cargo defect was introduced. This is a design-document result;
it does not disturb the exact owner-accepted r2 object.

## Exact review object

| Item | Value |
| --- | --- |
| Reviewed commit | `8dcea05860902dbcf7dd8eed11ce8dbedc183e8e` |
| Reviewed tree | `9eb9c49c771ddd81d49f99b7eccf7ccb70bdfc10` |
| Direct parent | `c8144e6010fa974a87e001d93fe8c9b44f0b5647` |
| Later status-only tip, not reviewed as r3 | `92dc639b73b431819f65edaec4f0cac63bbac4a0` |
| Later status-only tree | `a8f4d3c1edea4cc15204bc06e98209259e829459` |
| Accepted r2 commit/tree | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` / `21bf475c5e02de3fe147f5f6f228c4e8d784fb01` |
| Runtime baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Candidate worktree | clean before and after review |
| Runtime/Cargo delta | none |
| Remote operations | none |

The review used a `core.autocrlf=false` Git archive of the exact candidate
commit. The source worktree and candidate Git objects were not modified.

## Integrity and reproduced models

- R3 input-manifest SHA-256:
  `2469f506102855f570d21c750db496d7ccb5ac6be81989911fe85287c30e84ef`.
- Raw committed inputs: **19/19 PASS**.
- Preserved r1 artifacts: **5/5 PASS**, including input-manifest SHA-256
  `ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5`.
- Retained r2 independent model: **64/64 PASS**.
- R3 owner model: **50/50 PASS**.
- New independent r3 model: **46 PASS / 8 FAIL / 54 total**. The eight failed
  static attacks map to the three findings below rather than eight independent
  defects.
- `git diff --check`: PASS.

The r2 and owner models reproduced under Windows PowerShell 5.1 and PowerShell
7.6.4. The new independent model intentionally exits nonzero because the
reviewed normative text fails its authority, capacity, and durability attacks.

## Adversarial result by prior finding

### `SH16-R2-013` — not closed

The r3 downgrade document adds substantial and useful safeguards: canonical
and distinct-volume destinations, anti-alias/nesting rules, signed limits,
exclusive attempt IDs, durable incomplete markers, exact source/destination
manifest comparison, preservation on interruption, no startup deletion,
signed supersession, minimum retention, and owner-authorized offline
destruction. Those intended guards pass the independent abstract transition
model.

Three defects prevent closure:

1. The r3 rollout plan still declares the r2 downgrade and r2 incident
   documents governing; the consensus specification also says those r2
   documents define the mechanics and authority; ADR 0016 still calls the r2
   downgrade document normative. An implementer therefore has conflicting
   authority over whether the r3 startup-copy contract is mandatory.
2. The capacity equation reserves only `source_bytes + reserve`. It omits the
   incomplete marker, source and destination manifests, complete marker,
   directory entries, and filesystem allocation overhead. With free space
   exactly equal to the stated minimum, a successful copy necessarily leaves
   less than the promised reserve. No actual post-copy reserve/retained-byte
   check is required before quarantine open.
3. The complete path flushes the temporary marker and atomically renames it,
   but does not require durability of the rename/containing-directory metadata
   before the marker authorizes quarantine open.

### `SH16-R2-014` — closed

The five preserved r1 artifacts were exported from the r2 Git object with
`core.autocrlf=false`; all five hashes match. The input-manifest value contains
the restored `8` and is exactly `ec9bcc…43d5`. Historical r2 and r1 artifacts
remain unchanged.

### `SH16-R2-015` — closed

The r3 owner model denies both forbidden first-direction bindings. The
independent model independently denies `PARTIAL_LAUNCH -> ACTIVE` and
`ACTIVE -> STAGED` recovery targets, and rejects conflicting hashes, replay or
expiry, wrong key, wrong launch, skipped sequence, wrong prior hash, and
missing owner countersignature.

### `SH16-R2-016` — corrected locally; final closure blocked by authority split

R3 Phase 4 explicitly says `DOWN-001` through `DOWN-012` must pass and includes
the r3 startup-copy subcases. A set containing only `DOWN-001` through
`DOWN-009` cannot satisfy that sentence or the independent rollout model.
However, the same document still labels the r2 downgrade/runbook as governing,
so the r3 object must correct its authority references before the rollout
correction is fully coherent.

## Preserved boundaries

Strict parent-relative height, terminal height `269,107,199`, protocol `5`,
diagnostic consensus `4`, ruleset `vision-mainnet-consensus-v4-strict-height-v1`,
schema `2`, copy-before-open migration, origin-bound recovery, two-channel
enable/recovery authority, cumulative-work fork choice only among valid
branches, no checkpoint finality, excluded legacy import, signed census
closure, and all downstream NO-GO boundaries remain preserved.

## Required correction

1. Replace every governing/normative r2 downgrade and incident reference in
   the r3 object with the r3 documents, including ADR 0016, the consensus
   specification, and the r3 rollout plan. Preserve historical r2 evidence
   links where they are clearly labeled historical.
2. Define a checked worst-case copy budget that includes evidence metadata,
   filesystem allocation overhead, and retained-existing evidence. Require an
   actual post-copy free-space and retained-byte/count measurement to satisfy
   the signed reserve/ceilings before quarantine open. Source growth or any
   budget overrun must stop copying and remain incomplete.
3. Require the final complete marker and rename to be durably committed using
   the platform's reviewed persistence primitive, followed by reopen/content/
   identity verification, before quarantine open. Failure or ambiguity must
   preserve the attempt as incomplete.
4. Update the owner and independent model vectors to bind those exact
   requirements, freeze a new input manifest, and submit a new clean commit for
   fresh review.

## Gate result

R3 post-review owner acceptance remains **NO-GO**. Implementation, migration,
merge, release, deployment, Desktop, wallet, VIS timelocks, and Vision Exchange
production remain **NO-GO**.

