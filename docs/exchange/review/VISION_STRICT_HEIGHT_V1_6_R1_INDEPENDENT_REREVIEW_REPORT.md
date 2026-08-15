# Vision-Core v1.6-r1 Independent Adversarial Re-review

## Final disposition

**REVISE AND RE-REVIEW**

The r1 correction closes the prior database-migration HIGH finding and the
prior mechanical-downgrade HIGH finding at design level. It also defines a
sound terminal height, fixes the compatibility identities and disposition
vocabulary, and creates a credible external census gate.

One HIGH finding remains: the incident state machine declares its transition
list exhaustive but provides no legal halt/recovery transition from `STAGED`
or `PARTIAL_LAUNCH`, contradicting its own objective triggers and mandatory
partial-launch halt rehearsal. The independent r1 model therefore reports 30
passes and 1 design-conformance failure. Approval requires zero open Critical
or High findings, so the corrected design must be revised and re-reviewed.

This review authorizes no implementation, migration, merge, deployment,
timelock, wallet, or Exchange production action.

## Exact review object and isolation

| Item | Value |
| --- | --- |
| Repository supplied | `C:\Users\bighe\Documents\Codex\2026-08-14\referenced-chatgpt-conversation-this-is-an\work\Vision-Core-strict-height-v1.6-r1` |
| Candidate branch | `design/vision-core-strict-height-v1-6-r1` |
| Candidate commit | `2586fad9ea81e45d9ddbc1418c9b60943abf1b53` |
| Candidate tree | `d769fe6c1210c38da409ce6bb9d14d5d560b2b40` |
| Candidate parent / prior reviewed design | `ddb5c8ebb32fe4f6e2e2ee544bf15c2c9985a377` |
| Runtime baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Candidate starting status | clean |
| Runtime/Cargo delta from baseline | none |
| Isolated re-review branch | `review/vision-core-strict-height-v1-6-r1` |
| Isolated re-review worktree | `C:\Users\bighe\Documents\Codex\2026-08-15\files-mentioned-by-the-user-vision\work\Vision-Core-strict-height-v1.6-r1-independent-rereview` |
| Re-review changes | uncommitted report, findings, hash manifest, model, and model evidence only |

The exact candidate commit and tree matched the handoff. The source/Cargo diff
from both the prior reviewed commit and runtime baseline was empty. No Core
runtime, Cargo file, database, Desktop, Exchange runtime, remote ref, or
external system was modified.

## Reviewed artifacts and integrity

The full SHA-256 manifest is
`VISION_STRICT_HEIGHT_V1_6_R1_REVIEW_INPUT_SHA256.txt`. It covers the corrected
design package, governing policies, prior evidence, and every inspected source
file. Hashes are of Git object bytes exported with `core.autocrlf=false`.

The four prior independent-review artifacts are preserved exactly in Git:

| Artifact | Raw Git-object SHA-256 | Result |
| --- | --- | --- |
| Prior report | `124822668e4dac61154411ace7d74dccd07bb4915f37566d5fd98d2b31f379de` | MATCH |
| Prior findings | `4999a14f3ea766b5c1c420d94643435097e97611f3dba49e626824cc2a5b187a` | MATCH |
| Prior model evidence | `0ab36f14dfaf9c7b0c619fa2261bc8291d23c679165678e5cccab3133bb1691a` | MATCH |
| Prior model script | `cfa3d59a09f80d5bbd10955f792036b80d48824d530c014b905193e094da9ccd` | MATCH |

The package's literal Windows `Get-FileHash` reproduction command does not
return those hashes in this checkout because repository configuration has
`core.autocrlf=true` and the working copies contain CRLF. Raw object bytes do
match; the reproducibility defect is `SH16-R1-012`.

## Method, commands, and limits

Representative commands:

```powershell
git status --short --branch
git branch --show-current
git rev-parse HEAD
git rev-parse 'HEAD^{tree}'
git diff --name-status 890c98a02c7147e166805fe52002d22d1fcd81f9..HEAD -- src Cargo.toml Cargo.lock
git diff --check -- . ':(exclude)docs/exchange/review/*'
rg -n 'header.number|parent_hash|apply_block|tip_height|chain.db|PROTOCOL_VERSION' src
& .\docs\exchange\review\strict_height_independent_model.ps1
& .\VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_MODEL.ps1
git -c core.autocrlf=false archive --format=zip ...
Get-FileHash -Algorithm SHA256 ...
```

Environment and assumptions:

- Windows PowerShell 5.1 on Windows; candidate and review worktrees reside on
  a local Windows filesystem.
- Cross-platform durable rename, fsync/directory flush, symlink/reparse,
  canonical-path, and crash behavior were judged as contracts, not dynamically
  claimed for Linux/Windows implementations that do not yet exist.
- No sled database was opened or created. No production or test network was
  contacted. No signing key was used.
- Prior dynamic defect probes were not reinserted because runtime source is
  byte-identical to the already reviewed baseline. Their byte-preserved report
  and findings remain applicable. The optimized `0 -> u64::MAX` result remains
  unclaimed because the prior bounded run did not complete.
- Filesystem crash injection, Ed25519 verification, four-node process control,
  and actual old/new binary tests remain future implementation gates.

## Current defect and prior evidence

The unchanged runtime still resolves a known parent in `apply_block` without
checking `child.number == parent.number + 1` before asserted height reaches
timestamp/difficulty/VisionX/reward/state/persistence/work paths. Existing
source still includes:

- child-number-selected VisionX and reward operations in `accept.rs`;
- unchecked `tip.number + 1` candidate construction in `miner/job.rs`;
- height-index and `meta:tip_height` persistence in `storage.rs`;
- vector-position casts/lookups in `state.rs`;
- height-derived range/index operations in reorg, snapshot, bootstrap, and
  mining code; and
- exact protocol-4 handshake identity in `constants.rs`/`protocol.rs`.

Because the source blob is unchanged, the prior isolated reproductions remain
directly applicable: `[0,2]`, `[0,1,1]`, greater-work reorganization to
`[0,100,1]`, index-resolution panic, and debug extreme-height reward-shift
panic. This re-review neither weakens nor expands those claims.

The byte-preserved prior independent model was rerun. All 15 vectors passed:
12 pair/genesis cases and 3 ordered-branch cases.

## Parent-relative and terminal-height rule

The retained parent-relative invariant remains sound and correctly located:

```text
resolve exact parent
if parent + 1 overflows: reject
if candidate != parent + 1: reject
```

The r1 maximum is arithmetically coherent:

```text
MAX_BLOCK_HEIGHT = 2_102_400 * 128 - 1
                 = 269_107_199
MAX / HALVING_INTERVAL       = 127
(MAX + 1) / HALVING_INTERVAL = 128
```

Thus the terminal block uses a defined `u128` shift count, and an attempted
child is rejected before the undefined/invalid next reward shift. `MAX-1 ->
MAX` passes the independent model; every modeled child of `MAX` returns
`TerminalHeightReached`; an above-maximum child rejects. `MAX` and `MAX+1`
fit a 32-bit unsigned/platform index.

The design correctly makes the maximum an implementation-wide contract, not
just an `apply_block` constant. Future work must change every unchecked
height-derived addition, shift, range, allocation, index conversion,
snapshot, reorg, persistence, API, and miner path and prove identical debug
and optimized behavior. No such implementation evidence is claimed here.

## `SH16-001` database migration re-review

The prior HIGH finding is closed at design level.

The corrected protocol now supplies the missing safety structure:

- stopped exact source, path/reparse checks, exclusive operator ownership, and
  pre-open file manifest;
- sealed evidence copy and a second disposable working copy, with only the
  latter opened by the historical reader;
- explicit source reader admission and fail-closed handling of unknown/mixed/
  unsupported layouts;
- authenticated tip-hash parent walk with visited-set cycle detection, exact
  block key/hash checks, configured genesis, strict height, work, state,
  snapshot, and index comparisons;
- raw side-block quarantine rather than reorg eligibility;
- schema-2 `BUILDING -> COMPLETE -> ACTIVE` admission with failed/retry
  separation;
- close/reopen/full semantic replay before completion;
- two-key Ed25519 threshold over a domain-separated canonical report;
- same-filesystem directory promotion and atomic active-pointer replacement;
- startup rejection of missing, malformed, unsigned, staging, mismatched, or
  semantically invalid stores; and
- restore drill, retained source/evidence/backup, and no in-place repair.

Design tabletop of `MIG-001` through `MIG-014` found no path that permits the
migration tool to open the only source/evidence copy or select a partial store.
The independent model exercises admitted, building, unsigned,
cross-filesystem, control-tampered, and semantic-replay-failed states. The
remaining vectors require actual filesystem/sled/signature implementation and
must not be marked passed at this design stage.

## `SH16-002` mechanical downgrade re-review

The prior HIGH finding is closed at design level.

The strict runtime's new root/config/package/schema path is mechanically
different from legacy Core. The inspected protocol-4 runtime always opens
`<configured-data-dir>/chain.db`; it does not scan for `store-v2.sled`.
Consequently:

- legacy pointed at the strict root reaches a sibling `chain.db`;
- legacy pointed at the exact strict store directory reaches nested
  `store-v2.sled/chain.db`;
- strict startup has no legacy-variable fallback and rejects both/legacy-only
  configuration;
- signed root/active identity, fixed schema/ruleset/protocol, and residue walk
  prevent strict startup from trusting a contaminated layout; and
- if unsupported filesystem manipulation exposes the actual tree as legacy
  `chain.db`, the nonnumeric legacy `meta:tip_height` sentinel makes current
  `open_with_genesis/load_canon_chain` fail before application block writes or
  service startup.

The model confirms supported legacy path isolation and strict config/residue
outcomes. `DOWN-001` through `DOWN-009` are now concrete tests rather than
policy slogans. Actual sled-open file changes, canonical aliases, junctions,
case variants, and backup recovery remain required implementation evidence.

A narrower MEDIUM inconsistency remains (`SH16-R1-010`): a pre-sled filesystem
manifest walk cannot inspect database-internal legacy key namespaces. The
contract must distinguish pre-open filesystem checks from post-open,
pre-service schema/key checks or define a real raw-store inspector.

## `SH16-003` incident re-review

Much of the correction is strong:

- owner-signed launch membership and distinct release/operational keys;
- domain-separated signed, sequenced, expiring, hash-chained directives;
- immediate local safety halt without waiting for authority;
- unanimous launch and resume readiness, with owner-only cohort amendment;
- mining/relay/transaction/readiness disabled during staging and partial
  launch;
- objective validator/protocol/persistence/restart/identity/history/key halt
  triggers;
- ordered readiness/mining/relay/store/session shutdown;
- two offline evidence copies and signed node census;
- explicit lost-database, migration-interruption, disagreement, protocol
  failure, historical-lineage, reset, and key-compromise paths; and
- corrected-release qualification and four-node rehearsal before resume.

However, the state machine says only its printed transitions are allowed and
provides this sole pre-active path:

```text
DESIGN -> STAGED -> PARTIAL_LAUNCH -> ACTIVE
```

The halt/recovery path begins only at `ACTIVE`. There is no legal transition
from `STAGED` or `PARTIAL_LAUNCH` to `HALT_DECLARED`, `EVIDENCE_FROZEN`, an
abort state, or a recoverable staging state. That contradicts the objective
triggers and mandatory rehearsal during partial launch. The independent model
passes the active halt edge and fails the required partial-launch halt edge.

This is not merely cosmetic: the prior HIGH finding expressly required an
executable partial-rollout incident path. A failure before activation must not
force operators to violate an exhaustive state graph or improvise evidence,
directive sequencing, requalification, and restart. `SH16-003` remains HIGH
and blocking until the pre-active transitions are defined consistently in the
runbook, rollout plan, matrix, and model.

The runbook also says directives must be verified through two configured
channels, while `INC-003` permits either channel. That separate LOW ambiguity
is `SH16-R1-011`.

## Network, fork choice, and compatibility

Protocol `5`, diagnostic consensus `4`, schema `2`, and ruleset
`vision-mainnet-consensus-v4-strict-height-v1` are fixed and declared
non-reusable. Exact protocol comparison isolates protocol-4/2 traffic before
block exchange in both directions; out-of-band and persisted blocks remain
subject to strict validation. This closes `SH16-006` at design level.

Height does not become chain weight. A block is eligible for cumulative-work
fork choice only after exact ancestry and strict height pass. A malformed
greater-work branch fails at the first malformed child; a fully valid shorter
branch may still win by existing work rules; equal-work behavior and the lack
of checkpoint finality are preserved.

## Census and lineage gate

The census template is a credible falsifiable gate. It requires named
operators, searched/unavailable scope, endpoints, binaries, repositories,
databases, archives, classifications, limitations, and signatures. Possible
production history, unknown identity, a material unreachable operator, or a
signature/artifact mismatch fails closed.

The census is explicitly unexecuted. This reviewer has not signed it and does
not attest that the owner-supplied operator list is exhaustive. `SH16-005`
therefore remains an open external gate. Even after a corrected r2 design were
approved, post-review owner acceptance and implementation would remain blocked
until the census passes; it must be repeated at release freeze.

## Exchange boundary

All corrected documents preserve the required boundary. Strict height does
not establish wall-clock time, deterministic finality, native VIS lock/claim/
refund correctness, Bitcoin commitment safety, timeout algebra, cross-chain
atomicity, or production Exchange readiness. VIS timelocks and Vision Exchange
production remain **NO-GO**.

## Independent model result

The r1 model imports no Core helper and opens no database. Results:

| Area | Passed | Failed |
| --- | ---: | ---: |
| Height and ordered branches | 12 | 0 |
| Migration admission | 6 | 0 |
| Downgrade path/config | 5 | 0 |
| Directive authentication | 5 | 0 |
| Incident transitions | 2 | 1 |
| **Total** | **30** | **1** |

Failure `R1-INC-007`: required `PARTIAL_LAUNCH -> HALT_DECLARED`; documented
exhaustive graph result `Denied`.

## Finding disposition

| Finding | Result |
| --- | --- |
| `SH16-001` | CLOSED IN DESIGN |
| `SH16-002` | CLOSED AS PRIOR HIGH; narrower new MEDIUM remains |
| `SH16-003` | **OPEN HIGH / BLOCKING** |
| `SH16-004` | CLOSED IN DESIGN; implementation proof pending |
| `SH16-005` | OPEN EXTERNAL CENSUS GATE; not waived |
| `SH16-006` | CLOSED IN DESIGN |
| `SH16-007` | CLOSED |
| `SH16-008` | PRESERVED |
| `SH16-009` | PRESERVED |
| `SH16-R1-010` | OPEN MEDIUM — pre-open key-inspection contradiction |
| `SH16-R1-011` | OPEN LOW — directive channel threshold inconsistency |
| `SH16-R1-012` | OPEN LOW — Windows checkout hash reproducibility |

The complete evidence, consequences, and required corrections are in
`VISION_STRICT_HEIGHT_V1_6_R1_REREVIEW_FINDINGS.md`.

## Gates after re-review

| Workstream | Status |
| --- | --- |
| Prior v1.6 review | **FAIL — REVISE AND RE-REVIEW** |
| Corrected v1.6-r1 re-review | **FAIL — REVISE AND RE-REVIEW** |
| Network/database census | **PENDING; NOT WAIVED** |
| Post-review owner acceptance | **PENDING / BLOCKED** |
| Core implementation | **NO-GO** |
| Database migration | **NO-GO** |
| Merge to release Core | **NO-GO** |
| Deployment | **NO-GO** |
| VIS timelocks | **NO-GO** |
| Vision Exchange production | **NO-GO** |

## Required next correction

Add explicit legal halt/abort/evidence/recovery transitions from `STAGED` and
`PARTIAL_LAUNCH`, align the rollout and `INC-*` matrix, clarify directive
channel thresholds, and split pre-open filesystem checks from post-open
schema/key checks. Re-run the independent state model. Preserve all current
migration, downgrade-isolation, terminal-height, census, protocol, fork-choice,
and Exchange boundaries.

## Final disposition

**REVISE AND RE-REVIEW**
