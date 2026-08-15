# Vision-Core v1.6 Independent Adversarial Design Review

## Final disposition

**REVISE AND RE-REVIEW**

The parent-relative invariant and its primary placement are sound, but the
accepted design is not ready for post-review owner acceptance. Three open HIGH
findings leave database preflight/migration, downgrade prevention, and
post-launch incident recovery insufficiently deterministic and operationally
safe. This review authorizes no implementation.

## Exact review object and isolation

| Item | Value |
| --- | --- |
| Repository | `C:\Users\bighe\Documents\Codex\2026-08-14\referenced-chatgpt-conversation-this-is-an\work\Vision-Core-strict-height-v1.6` |
| Accepted design branch | `design/vision-core-strict-height-v1-6` |
| Exact review commit | `ddb5c8ebb32fe4f6e2e2ee544bf15c2c9985a377` |
| Runtime source baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Review branch | `review/vision-core-strict-height-v1-6` |
| Review worktree | `C:\Users\bighe\Documents\Codex\2026-08-15\files-mentioned-by-the-user-vision\work\Vision-Core-strict-height-v1.6-independent-review` |
| Starting status | clean at the exact review commit |
| Final intended status | uncommitted authorized review documents/tooling only; no runtime delta |

The accepted design branch was clean before review. `git diff
890c98a..ddb5c8e -- src/**` was empty; the complete candidate delta from the
runtime baseline was documentation/evidence only. The isolated review worktree
was created from the exact commit before review artifacts were written.

## Documents read completely

Repository instructions and their required reading:

- `AGENTS.md`
- `docs/PROJECT_CHARTER.md`
- `docs/PROJECT_VISION.md`
- `docs/CURRENT_STATUS.md`
- `docs/ARCHITECTURE_OVERVIEW.md`
- `docs/VISION_ENGINEERING_MANIFEST.md`
- `docs/ENGINEERING_PRINCIPLES.md`
- `docs/CONSENSUS_BOUNDARIES.md`
- `docs/TESTING_POLICY.md`
- `docs/CODING_STANDARDS.md`
- `docs/ENGINEERING_PLAYBOOK.md`
- `docs/DECISIONS/README.md`
- ADRs 0001, 0005, 0006, 0014, 0015, and 0016

Review-package documents:

- `docs/exchange/VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md`
- `docs/exchange/VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md`
- `docs/exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md`
- `docs/exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEW_PACKAGE.md`
- `docs/exchange/VISION_AUTHORITATIVE_LINEAGE_REPORT.md`
- `docs/exchange/VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md`

SHA-256 values for the principal review inputs:

| File | SHA-256 |
| --- | --- |
| ADR 0016 | `6BAFE14E07DA7582145597C3C09F8184EFAF9FBAABB18C0E156367FB2B7551FB` |
| v1.6 consensus specification | `BCDF8B18603262FD289C84B692F2FABB8B717E816A5AA7BA2B416144C52123AB` |
| v1.6 adversarial matrix | `654E8D0067DF67C5E5EEFE2D9F2091C55061F9BDFBA036F51E84D33BB0AB3B03` |
| v1.6 rollout/recovery plan | `F8A8E36BE0B93D5C43BA4831F73300B4DE9C39DAACE43257FD7CDDC687C8864B` |
| v1.6 independent review package | `0ABA9F20EF06C833F66785CED645CD7BE08E798E015E470F86DEDD3FC3A6894A` |
| v1.5 lineage report | `34CB694D6B9701699682D73FEECF65F587F7591EF49041F560DF55FA10A1FE1C` |
| v1.3 characterization | `12C06E00E463B1BFAE08BA01DC988D10F312BE14BEDCC4476C1680946D649D03` |
| Consensus Boundaries | `0EF4C03F664F4ED25DA8BA600E9D4D8FF01FCCAD9F54EEFD92044632ED4ADBD5` |
| Testing Policy | `535E4E15DD80D343E42BE513924D2B9EC7C4767A0A8807BFA2D9668B4F605584` |

## Source, tests, history, and evidence inspected

Minimum requested source was inspected:

- `src/chain/accept.rs`
- `src/chain/reorg.rs`
- `src/chain/storage.rs`
- `src/chain/state.rs`
- `src/chain/orphan.rs`
- `src/chain/snapshots.rs`
- `src/node/bootstrap.rs`
- `src/miner/job.rs`
- `src/miner/manager.rs`
- `src/p2p/protocol.rs`
- `src/p2p/sync.rs`
- `src/config/constants.rs`
- `src/types/header.rs`

Additional call-path source included `src/node/services.rs`,
`src/p2p/connection.rs`, `src/p2p/messages.rs`, and `src/api/state.rs`. Existing
acceptance, reorg, storage, bootstrap, snapshot, sync, P2P, miner, and
multi-node test call sites were searched. Git history for `accept.rs`, release
tags/branches, runtime-baseline ancestry, worktree topology, and the preserved
lineage JSON evidence were inspected. No blockchain database was opened.

## Commands and temporary tooling

Representative read-only commands:

```powershell
git status --short --branch
git branch --show-current
git rev-parse HEAD
git describe --tags --always
git diff --name-status 890c98a..ddb5c8e
git diff --stat 890c98a..ddb5c8e -- 'src/**'
git worktree list --porcelain
rg -n "header.number|parent_hash|apply_block|cumulative_work|tip_height|height:" src
rg -n "apply_block\(" src -g '*.rs'
git log --all --oneline -- src/chain/accept.rs
Get-FileHash -Algorithm SHA256 <review inputs>
```

A temporary test-only probe was added to `src/chain/accept.rs` in the isolated
worktree, run against temporary sled databases, and removed. The first compile
attempt failed because the probe omitted the existing helper's miner argument;
the probe was corrected before evidence was accepted. Successful commands:

```powershell
cargo test --locked independent_review_probe -- --test-threads=1 --nocapture
cargo test --release --locked independent_review_probe -- --test-threads=1 --nocapture
cargo test --locked independent_review_probe_u64max -- --test-threads=1 --nocapture
```

The first two successful commands each ran 2 tests: 2 passed, 0 failed, 0
ignored, 583 filtered out, with the existing 29 test-target warnings. The
debug `u64::MAX` probe ran 1 test: 1 passed, 0 failed, 0 ignored, 585 filtered
out, and asserted the expected caught panic. The optimized `u64::MAX` probe
was terminated after a bounded wait because far-future VisionX epoch work did
not finish; no acceptance result is claimed for that run.

The retained independent model is explicitly non-production review tooling:

```powershell
& .\docs\exchange\review\strict_height_independent_model.ps1
```

It produced 15 PASS rows: 12 pair/genesis vectors and 3 branch vectors.

## Reproduced current defect

### Parent resolution omits parent-relative height

`apply_block` treats `number == 0` as the genesis special case, confirms that a
nonzero candidate's parent hash is in `canon_index` or `side_blocks`, and then
materializes the parent. There is no comparison between
`parent.header.number` and `child.header.number` before timestamp, difficulty,
VisionX, state execution, persistence, or fork choice.

### Malformed heights become canonical

The independent temporary probes built internally consistent blocks with
matching coinbase, reward-derived state root, difficulty, transaction root,
and VisionX proof. They reproduced:

- skipped canonical sequence `[0,2]`;
- repeated canonical sequence `[0,1,1]`, overwriting `height:1`;
- malformed greater-work reorganization to `[0,100,1]`; and
- a panic at `accept.rs:501` when the skipped canonical tip's hash mapped to
  asserted height 2 but `blocks` contained only two elements.

Both debug and optimized builds reproduced the ordinary malformed-height and
greater-work cases. The debug extreme-height path reproduced the v1.3 reward
shift panic at `miner/job.rs:101`.

### Asserted-number consumers

Source confirms the child-provided number selects or affects:

- coinbase encoding and reward/halving (`accept.rs`, `miner/job.rs`);
- VisionX epoch (`accept.rs:228` and mining job construction);
- canonical `height:{number}` index and `meta:tip_height` (`storage.rs`);
- `canon_index` and the assumed `blocks[number]` lookup (`state.rs`);
- snapshot scheduling/metadata and cached state-root height;
- chain summaries, API status height, mining/sync decisions; and
- startup numeric iteration/replay.

### Ingestion paths

- Local mining submits through `MinerManager::submit_solution -> apply_block`.
- Announced peer blocks use `node::services::import_announced_blocks -> apply_block`.
- Range synchronization imports each fetched block through `apply_block`.
- Orphan promotion removes orphan bookkeeping and re-enters `apply_block`.
- Startup canonical tail and full rebuild replay stored blocks through
  `apply_block`, although current startup first trusts numeric metadata/indexes.
- No production/admin/file import bypass was found in the inspected source.

### Persistence/restart consequences

Current persistence writes the asserted number into the canonical index and tip
metadata. Current startup reads `meta:tip_height`, loops every integer through
that value, and loads corresponding indexes without first proving parent
ancestry. Skips yield missing keys; repeats/backward heights overwrite keys;
hash lookup can return the wrong vector position or panic; extreme metadata can
drive impractical numeric iteration. The v1.3 persistence/index/restart claims
are confirmed by source and the reproduced vector-index panic.

### v1.3 claims not fully reproduced

The optimized-build claim that a `0 -> u64::MAX` block completes VisionX and
canonicalizes was not fully reproduced: the bounded optimized probe was
terminated while computing the asserted far-future epoch. The debug panic was
reproduced. The earlier release-baseline commit `6a065df` was inspected through
history but not dynamically rerun; current candidate runtime is unchanged from
the requested `890c98a` baseline.

## Normative rule analysis

The rule is unambiguous when genesis identity is supplied independently of the
candidate number:

```text
expected = parent.header.number.checked_add(1)
overflow -> ParentHeightOverflow
child.header.number != expected -> ParentRelativeHeightMismatch
otherwise -> Accept height predicate
```

`u64::checked_add` is fixed-width and has identical debug/release semantics.
No normalization, saturating/wrapping arithmetic, floating point, or
platform-sized integer is needed. Required pair results were independently
reproduced: `0->1` and `100->101` accept; repeated, skipped, backward, zero
child, and extreme child mismatches reject; a `u64::MAX` parent rejects every
child by overflow. Exact configured genesis number 0 accepts; a non-genesis
number-0 child is not allowed to select genesis handling.

One boundary remains incomplete: `u64::MAX-1 -> u64::MAX` is valid, while
downstream code still has unchecked height-derived operations. See SH16-004.

## Validation placement and bypass analysis

The selected primary location—after exact parent resolution and before
timestamp/difficulty/VisionX/state/work eligibility/persistence—is correct.
It is cheap, uses verified parent data, and is independent of block origin.
Unknown-parent candidates may only remain bounded orphans and are checked on
promotion. A cached/prevalidated PoW result cannot bypass an earlier height
check. Side blocks cannot be valid-stored before it; local mining has no
acceptance fast path.

Startup and recovery require defense in depth because persisted indexes may be
corrupt. Reorg replay should call the same pure rule while also verifying exact
hash ancestry. Those callers must not invent different genesis or overflow
semantics. Moving live cumulative-work calculation until after the height check
is preferable even though current early calculation does not itself make the
candidate eligible.

No supported production ingestion path bypassing `apply_block` was found.
Genesis bootstrap writes the exact configured genesis directly; it is an
identity initialization, not a non-genesis bypass. No file/import/admin block
loader was found.

## Strict-from-genesis activation analysis

Available evidence supports, but cannot exhaustively prove, the premise that
modern Vision-Core has no authoritative post-genesis production history. The
37,015-block Vision Node history and Constellation checkpoint are separately
explained obsolete testnets. Modern post-genesis artifacts are documented as
qualification, soak, replay, adversarial, multi-node, or WAN dry-run data. The
WAN seed reaching 3,055 is explained as a failed dry-run gate, not production.
No contrary production evidence was found, so the mandatory stop condition was
not triggered. An external/offline operator census remains absent (SH16-005).

Strict-from-genesis:

- avoids candidate-height and timestamp activation circularity;
- preserves the exact configured genesis;
- adds no checkpoint finality;
- allows valid cumulative-work reorgs back to genesis;
- excludes obsolete testnet import without destroying archives; and
- remains authoritative for local, persisted, imported, and out-of-band blocks
  only when `apply_block` and preflight both enforce the same rule.

A new exact protocol epoch is required. A consensus version remains useful for
diagnostics/release identity but is not currently handshake-validated. A
separate rules fingerprint is defense-in-depth if the strict protocol value is
unique and immutable; it is not a replacement for the protocol bump.

## Reorganization analysis

Every side-branch block must pass strict height before side persistence and
cumulative-work insertion. Therefore the first malformed child contributes no
eligible work and descendants cannot become a valid branch. Greater work never
overrides validity.

For fully strict-valid branches:

- greater cumulative work still wins;
- a shorter branch may win if its difficulty yields greater work;
- equal work remains first-seen/no-reorg;
- branch reconstruction must validate both the exact parent hash and checked
  parent-relative height in order;
- reorg from genesis remains possible; and
- no maximum depth or checkpoint finality is introduced.

Current replay verifies parent hashes and state roots but not height; the
proposed shared defense-in-depth helper closes that gap. Restart equivalence
depends on resolving the database findings: tip, work, balances, nonces, state
root, indexes, and snapshots must all reproduce after close/reopen.

## Database and reindex analysis

Beginning from `meta:tip_hash` is correct. A bounded visited-set parent walk can
authenticate each `block:{hash}` key/value hash, detect cycles/missing parents,
reach exact genesis, reverse the path, and identify the first strict-height
violation without trusting `meta:tip_height` or iterating to `u64::MAX`.
Height indexes, tip height, and snapshots must be derived comparisons. Full
replay must recompute cumulative work with checked arithmetic, rewards,
balances, nonces, transaction/state roots, and applicable snapshot roots.

The design is not yet safely implementable. It does not specify a read-only
sled mechanism, schema/epoch version, build-complete marker, cutover state
machine, backup/restore proof, side-block disposition, or downgrade-resistant
namespace. These are blocking SH16-001 and SH16-002.

Old Vision Node/Constellation archives should be identified before opening,
rejected as unsupported inputs, and left untouched. They must never be
auto-renumbered, auto-imported, or deleted. Any future import product requires
a separate design.

## Protocol/network analysis

Current protocol matching is exact. Inbound, configured seed/outbound, and
dedicated sync connections validate the handshake before block exchange.
Before handshake, only Handshake and Disconnect messages are allowed. Seeds,
reconnects, liar height/work advertisements, and old nodes with more hash power
do not change strict validity. Advertised height/work remains discovery input;
downloaded blocks must validate.

An exact unique protocol bump is sufficient to isolate ordinary strict/old P2P
traffic. The new strict rule must still govern local mining, stored blocks,
orphans, startup, and out-of-band ingestion. A rules fingerprint is optional
defense-in-depth. The major remaining network-adjacent risk is downgrade of the
database/runtime, not handshake comparison itself (SH16-002).

## Rollback and recovery analysis

The safety boundary is correct:

- before strict launch, abandon an unpromoted candidate and preserve evidence;
- after strict-network operation begins, halt or correct forward; and
- never return strict data/network operation to the broader validator.

It is not operationally complete. Partial rollout, migration interruption,
strict-node disagreement, protocol isolation failure after propagation, loss of
one node database, newly discovered historical production data, and a defect
found after strict blocks propagate require named authority and deterministic
state transitions. SH16-003 is blocking. Migration interruption additionally
depends on the destination completeness/cutover protocol in SH16-001.

## Exchange boundary analysis

Strict height establishes an ordered block-count coordinate, not elapsed time
or finality. It does not prove:

- wall-clock time;
- deterministic PoW finality;
- VIS lock/claim/refund correctness;
- Bitcoin commitment safety;
- cross-chain atomicity; or
- production Exchange readiness.

All reviewed documents preserve these boundaries. VIS timelocks and production
Exchange remain NO-GO.

## Independent model result

The retained model does not call Vision-Core and has exactly five results:
`Accept`, `GenesisViolation`, `ParentHeightOverflow`,
`ParentRelativeHeightMismatch`, and `BrokenAncestry`. It reports the first exact
invalid block in an ordered branch. All required numeric vectors passed. A
valid strict branch remained eligible for later work comparison; a malformed
greater-work branch failed at its first mismatching header; a broken parent
identity failed as `BrokenAncestry`.

Evidence is in
`docs/exchange/review/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_MODEL_EVIDENCE.md`.

## Complete finding list

| ID | Severity | Summary | Status |
| --- | --- | --- | --- |
| SH16-001 | HIGH | Safe database preflight/migration not specified | BLOCKING |
| SH16-002 | HIGH | Unsafe downgrade not mechanically prevented | BLOCKING |
| SH16-003 | HIGH | Partial-rollout/post-launch incident recovery incomplete | BLOCKING |
| SH16-004 | MEDIUM | Terminal-height/downstream arithmetic incomplete | Required before implementation |
| SH16-005 | MEDIUM | No-production premise lacks exhaustive external census | Conditional launch/implementation gate |
| SH16-006 | LOW | Protocol isolation depends on unique immutable epoch assignment | Non-blocking |
| SH16-007 | LOW | Disposition vocabulary mismatch | Non-blocking |
| SH16-008 | INFORMATIONAL | Core rule/placement/fork-choice concept coherent | Informational |
| SH16-009 | INFORMATIONAL | Exchange boundaries preserved | Informational |

Full evidence, consequence, correction, and blocking status are in
`VISION_STRICT_HEIGHT_V1_6_REVIEW_FINDINGS.md`.

## Unresolved owner decisions

Before corrected design acceptance:

1. exact strict protocol and diagnostic consensus identifiers;
2. immutable protocol-to-rules mapping and optional rules fingerprint;
3. strict database schema/epoch identity and physically separate data root;
4. forensic-copy/preflight implementation, destination state machine, cutover,
   backup/restore, retention, side-block, snapshot, and signed-report policy;
5. downgrade-attempt detection and recovery;
6. launch participants/topology and signed no-production-history census;
7. incident commander, authenticated halt channel, halt/resume criteria, and
   network-reset/new-genesis governance;
8. handling of a valid terminal `u64::MAX` tip and all downstream arithmetic;
9. post-launch maturity threshold for any height-dependent value; and
10. release promotion, tag, publication, and deployment actions.

Legacy Vision Node/Constellation import remains excluded. Any later import is a
separate owner/product decision.

## Limitations

- No external census of every operator, offline machine, or remote database was
  available.
- Historical legacy reward/state replay was not repeated; the preserved
  reports/evidence were reviewed.
- The current optimized `0 -> u64::MAX` canonicalization claim did not complete
  within the bounded VisionX probe and is not independently asserted here.
- No runtime implementation exists, so no future strict helper, migration tool,
  strict handshake constant, cross-platform implementation suite, or full
  release suite could be reviewed.
- This was a design review. The temporary characterization tests were not
  retained; only independent non-production model tooling/evidence remains.

## Final safety audit

At handoff:

- the review worktree contains only authorized report/findings/model artifacts
  relative to the exact review commit;
- temporary `accept.rs` probes were removed and the file's Git blob matches
  `HEAD` (`a0c997b62bdc77ada496359807deabc6513d26fe`);
- the accepted v1.6 design branch remains clean and unmodified;
- release Core retains only its pre-existing changes to `src/config/settings.rs`,
  `src/main.rs`, and `data/`;
- Vision Exchange retains its pre-existing clean/ahead state. Vision Desktop
  was initially observed clean on `feat/frozen-core-artifact-admission` and was
  later observed on dirty `feat/atomic-wallet-exposure`; this concurrent
  external change was not made, staged, cleaned, or otherwise touched by this
  review;
- no blockchain database was opened or mutated;
- no runtime source, protocol constant, genesis, checkpoint, tag, remote ref,
  remote system, or external service was changed; and
- no temporary forensic probe remains unintentionally.

## Final report gates

ADR 0016 design review: **FAIL**  
Post-review owner acceptance: **PENDING**  
Core implementation: **NO-GO**  
Merge to release Core: **NO-GO**  
Deployment: **NO-GO**  
VIS timelocks: **NO-GO**  
Vision Exchange production: **NO-GO**

**REVISE AND RE-REVIEW**
