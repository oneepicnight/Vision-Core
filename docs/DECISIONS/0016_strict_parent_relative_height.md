# 0016: Strict Parent-Relative Block Height

- Status: Exact r5 correction independently approved and owner-accepted for
  design governance; a bounded non-migration implementation tranche is in
  local review and remains NO-GO
- Prior owner disposition: accepted for independent review at `ddb5c8e`
- Independent review result: r2 **APPROVE DESIGN FOR POST-REVIEW OWNER
  ACCEPTANCE**; r5 **APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE**;
  earlier reviews failed
- Revision: v1.6-r5 correction independently reviewed at `412a4f1`; r2 base
  independently reviewed at `06445a8`
- Post-review owner disposition: r2 design and exact r5 correction accepted
  `2026-08-21`
- Runtime/implementation authority: plan boundaries 1–13 and 16–18 only,
  explicitly authorized `2026-08-21` against baseline `65978a0`; migration
  boundaries 14–15 and every downstream action remain unauthorized
- Scope: modern Vision-Core consensus design
- Supersedes: proposed ADR 0015 for modern Vision-Core activation design
- Depends on: ADR 0014 and the v1.5 authoritative-lineage investigation

## Context

ADR 0014 proved that current Vision-Core accepts producer-asserted nonzero
block numbers that do not equal the parent number plus one. A valid-PoW skipped,
repeated, or backward number can become canonical by direct extension or
higher-work reorganization. The malformed number then reaches rewards, VisionX
epoch selection, persistence indexes, restart, APIs, and any future height
timelock.

The v1.5 lineage investigation corrected the activation premise used by
proposed ADR 0015:

- the preserved 37,015-block lineage is an obsolete pre-rebuild Vision Node
  testnet;
- the legacy block-9 checkpoint belongs to the separate synthetic
  Constellation v3 testnet; and
- neither lineage is modern Vision-Core production history.

The rebuilt Vision-Core network identity is authoritative going forward. No
approved post-genesis production Vision-Core lineage was found. Therefore the
modern network does not need a child-height-selected activation or finalizing
checkpoint merely to preserve either historical testnet.

## Prior owner disposition at reviewed commit

The repository owner accepts this document as the design baseline to send to
independent adversarial review. Acceptance does not authorize Core source,
consensus behavior, protocol constants, persistence, release, deployment,
timelock, wallet, Desktop, or Exchange production changes.

| Item | Owner disposition |
| --- | --- |
| ADR 0016 design | **ACCEPTED FOR INDEPENDENT REVIEW** |
| Strict-height consensus concept | **ACCEPTED** |
| Protocol epoch separation | **ACCEPTED** |
| No checkpoint finality | **ACCEPTED** |
| Legacy testnet import exclusion | **ACCEPTED** |
| Core implementation | **NO-GO** |
| Merge to release Core | **NO-GO** |
| Deployment | **NO-GO** |
| VIS timelocks | **NO-GO** |
| Vision Exchange production | **NO-GO** |

The required lifecycle is:

```text
design
  -> attack design
  -> fix design
  -> approve design
  -> separately authorize implementation
  -> attack implementation
  -> qualify
```

This disposition advances only from design to attack-design.

The first independent attack reproduced the defect and returned **REVISE AND
RE-REVIEW** with three blocking HIGH findings. The r1 correction closed
migration and mechanical downgrade at design level, but its independent
re-review returned **REVISE AND RE-REVIEW** because the exhaustive incident
graph omitted halt/recovery from `STAGED` and `PARTIAL_LAUNCH`. The r2 revision
received independent approval for post-review owner acceptance at the exact
commit and tree recorded below. The external census subsequently passed its
complete signed threshold, and the owner accepted that exact r2 design on
`2026-08-21`. Neither independent approval nor owner design acceptance grants
implementation authority.

| Independent r2 review object | Value |
| --- | --- |
| Commit | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` |
| Tree | `21bf475c5e02de3fe147f5f6f228c4e8d784fb01` |
| Disposition | **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE** |
| Critical/High open | 0 |
| Independent model | 64 pass, 0 fail |
| Census | **CLOSED; COMPLETE SIGNATURE THRESHOLD; NOT WAIVED** |

The review also leaves `SH16-R2-013` MEDIUM and `SH16-R2-014` through
`SH16-R2-016` LOW open for correction before implementation authorization.
Any normative correction creates a new exact review object.

## Post-review owner disposition

The repository owner accepted the exact r2 commit/tree after `SH16-005` closed.
The binding disposition and retained NO-GO boundaries are recorded in
`VISION_STRICT_HEIGHT_V1_6_R2_POST_REVIEW_OWNER_ACCEPTANCE.md`.

The owner then authorized correction of `SH16-R2-013` through
`SH16-R2-016`. Those corrections are a separate candidate, not a rewrite of
the accepted r2 object. Independent r3 review of commit `8dcea05`, tree
`9eb9c49`, returned **REVISE AND RE-REVIEW**: `SH16-R2-014` and
`SH16-R2-015` closed, while `SH16-R3-017` through `SH16-R3-019` identified a
split normative authority chain, incomplete capacity accounting/post-copy
verification, and a missing durable final-rename/directory barrier. The
r3/r4/r5 correction sequence addresses only those findings and preserves each
prior exact review object.

Independent r4 review closed the capacity and durability findings but found
`SH16-R4-020`: the exchange index still presented the byte-preserved r2 rollout
as the generic v1.6 rollout and left adjacent r2 control links unlabeled. The r5
correction changes navigation and review coverage only. The historical rollout
bytes remain unchanged and non-governing. Independent r5 review approved the
exact correction at commit `412a4f17e2eb6de23505e1bc16c66f986066ea34`,
tree `b4981205be247e3e8e5c7d918b69693b623bcec7`, and closed
`SH16-R4-020`. On `2026-08-21`, the owner accepted that exact commit/tree for
design governance only. That acceptance did not grant implementation
authority. The later bounded authorization does not amend the accepted design
object and does not authorize migration or downstream action. The binding r5
disposition is recorded in
`VISION_STRICT_HEIGHT_V1_6_R5_POST_REVIEW_OWNER_ACCEPTANCE.md`.

## Retained rule baseline

### Consensus rule

Genesis remains governed by its exact locked identity. For every non-genesis
candidate whose parent is known and valid:

```text
expected_height = parent.header.number.checked_add(1)

if checked_add overflows:
    reject InvalidParentHeightOverflow

if candidate.header.number != expected_height:
    reject InvalidParentRelativeHeight
```

The r1 ruleset also defines:

```text
MAX_BLOCK_HEIGHT = 269_107_199
```

A valid block at that number is a terminal tip. Every larger candidate and
every attempted child of the terminal tip is rejected before height-derived
reward, epoch, range, allocation, persistence, or mining work.

The candidate's claimed number never selects whether this rule applies.

The primary check belongs in the unified `chain::accept::apply_block` path
immediately after the parent block is resolved and before timestamp,
difficulty, VisionX, transaction/state execution, cumulative-work eligibility,
side-block persistence, or canonical persistence. Unknown-parent blocks may
remain bounded orphans, but must pass the rule when their parent arrives before
they become valid side or canonical blocks.

The same helper should be used defensively by branch replay and offline
database preflight. Caller-side checks in P2P, synchronization, mining, or
Desktop are not consensus authority.

### Activation for modern Vision-Core

The strict rule applies to every non-genesis block in the new strict validator
epoch, beginning with the first child of the configured modern Vision-Core
genesis. Activation is software/network-epoch based, not selected by a block
number, timestamp, local clock, advertised work, or candidate-controlled field.

The strict release uses exact P2P protocol `5`, consensus diagnostic version
`4`, and ruleset ID `vision-mainnet-consensus-v4-strict-height-v1`. It rejects
broader-rule peers before block exchange. This immutable mapping isolates
routine peer traffic; `apply_block` remains authoritative for blocks arriving
through every path.

This proposal does not change the configured genesis hash and does not add
checkpoint finality. Ordinary cumulative-work fork choice continues among
branches whose every non-genesis block satisfies the strict rule.

If an authoritative post-genesis production Vision-Core history is discovered
before approval, this activation recommendation is invalidated and review must
stop for renewed lineage and compatibility analysis.

### Existing databases

An upgraded node must not trust `meta:tip_height` or `height:*` indexes before
preflight. Starting at `meta:tip_hash`, it must reconstruct the canonical path
through authenticated `block:{hash}` parent links to the configured genesis,
then verify strict height, hashes, PoW, state transitions, cumulative work,
indexes, snapshots, and tip metadata.

- A genesis-only database may pass without migration.
- A sequential post-genesis Vision-Core database may proceed only after the
  approved full validation/reindex procedure succeeds.
- A malformed, ambiguous, cross-network, or incomplete database fails closed
  and is never renumbered or repaired in place.
- Old Vision Node and Constellation databases are archival testnet evidence,
  not automatic Vision-Core import inputs.

Whether modern Core will ever support legacy Vision Node testnet import is a
separate product and migration decision. It does not block strict height when
legacy import is excluded from this release.

The exact copy-before-open, schema-2, signed-report, quarantine, staged-build,
atomic activation, downgrade-isolation, evidence-capacity, durable-marker, and
interruption behavior is normative in the linked r1 database protocol. The r3 downgrade document is normative for mechanical isolation and the pre-open
evidence gate. The r3 incident runbook is normative for launch, halt,
evidence, correction, recovery, and resume authority. The r2 downgrade and
incident documents are retained only as historical owner-accepted evidence;
they do not govern the correction object.

## Reorganization behavior

Cumulative work remains the fork-choice metric. Height does not become chain
weight.

- A valid higher-work branch with strict sequential height may reorganize the
  canonical chain under the existing depth and tie rules.
- The first malformed-height child is invalid and contributes no eligible work.
- A branch cannot become eligible by recomputing internally consistent
  coinbase, reward, state-root, or VisionX values around a false number.
- Reorg replay must assert both parent-hash ancestry and parent-relative height
  before persistence changes.
- Restart and reindex must reconstruct the same valid canonical tip and state.

## Network and operational consequences

- Older protocol-4 validators accept a broader block set and must not peer with
  strict validators.
- A node-count or hash-power majority does not make a malformed block valid to
  strict nodes.
- Downgrade to a broader validator is unsafe after strict-network operation
  begins; recovery is halt or forward correction.
- Wallet and Desktop readiness must remain false when Core cannot prove strict
  database and network identity.
- No height-dependent asset becomes safe merely because this ADR is accepted.
  Implementation, independent review, release, activation maturity, and the
  asset-specific reorg model remain separate gates.

## Rejected alternatives

| Alternative | Reason rejected |
| --- | --- |
| Activate when `candidate.number >= H` | Circular; the candidate controls the predicate being secured. |
| Timestamp or wall-clock activation | Miner/clock influenced and fork-dependent. |
| Handshake-only enforcement | Does not govern local mining, storage replay, orphan promotion, or out-of-band blocks. |
| Checkpoint-anchored finality for the two legacy testnets | Unnecessary for modern Core and adds a second consensus change. |
| Preserve producer-asserted height | Leaves persistence, restart, reward, epoch, API, and timelock security defects. |
| Silently renumber malformed blocks | Changes committed block bytes, hashes, rewards, PoW, and ledger history. |
| New genesis solely for strict height | Not presently necessary; remains an owner option if modern network identity changes before launch. |

## Decisions and evidence still required before implementation completion

1. Preserve the accepted r2 object, rejected r3/r4 review evidence, exact r5
   independent approval, and exact r5 post-review owner acceptance without
   rewriting any prior review object.
2. Preserve the owner-accepted protocol `5`, consensus version `4`, ruleset,
   schema, and maximum-height identities; any revision requires a new review.
3. Preserve the completed signed census, repeat it at implementation/release
   freeze, and stop on any possible or unexplained post-genesis production Core
   lineage.
4. Keep legacy Vision Node testnet import excluded; any later import is a
   separately designed and authorized product.
5. Freeze and independently review the exact schema-2 key/value contract,
   control-object/signature schemas, and Windows/Linux filesystem-adapter
   profiles before wiring strict startup or persistence.
6. Approve the rollout topology and the minimum strict-chain maturity required
   before any height-dependent VIS primitive may hold value.
7. Independently review the partial local candidate, then separately authorize
   any remaining implementation boundary. Migration remains a distinct owner
   authorization.

## Gate

| Gate | Status |
| --- | --- |
| Prior design review at `ddb5c8e` | **FAIL — REVISE AND RE-REVIEW** |
| v1.6-r1 corrected design | **FAIL — REVISE AND RE-REVIEW** |
| v1.6-r2 corrected design | **INDEPENDENTLY APPROVED AND OWNER-ACCEPTED; DESIGN ONLY** |
| Exact parent-relative rule | **RETAINED; CONCEPT VALIDATED BY REVIEW** |
| Modern lineage compatibility | **GO, conditional on no production post-genesis history** |
| Protocol epoch separation | **PROTOCOL 5 PASSED DESIGN RE-REVIEW AND OWNER ACCEPTANCE** |
| Checkpoint finality | **NOT PART OF THE CORRECTED DESIGN** |
| Legacy testnet import | **EXCLUDED** |
| Independent r2 re-review | **PASS — APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE** |
| Signed network/database census | **COMPLETE SIGNATURE THRESHOLD VERIFIED; `SH16-005` CLOSED, NOT WAIVED** |
| Post-review owner acceptance | **COMPLETE FOR EXACT R2 DESIGN AND EXACT R5 CORRECTION; DESIGN GOVERNANCE ONLY** |
| R3 independent review | **REVISE AND RE-REVIEW** |
| R4 independent review | **REVISE AND RE-REVIEW** |
| R5 correction object | **INDEPENDENTLY APPROVED AND OWNER-ACCEPTED; DESIGN GOVERNANCE ONLY** |
| Consensus implementation | **PARTIAL LOCAL CANDIDATE; INDEPENDENT REVIEW REQUIRED; NO-GO FOR PROMOTION** |
| Merge to release Core | **NO-GO** |
| Deployment | **NO-GO** |
| Height-dependent VIS implementation | **NO-GO** |
| Production Vision Exchange | **NO-GO** |

## Evidence

- [v1.3 consensus characterization](../exchange/VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md)
- [v1.5 authoritative lineage report](../exchange/VISION_AUTHORITATIVE_LINEAGE_REPORT.md)
- [v1.6 strict-height specification](../exchange/VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
- [v1.6 adversarial matrix](../exchange/VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
- [historical/non-governing v1.6-r2 rollout and recovery plan](../exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md)
- [v1.6-r2 independent re-review package](../exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R2.md)
- [v1.6-r1 review response](../exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R1.md)
- [v1.6-r1 database migration protocol](../exchange/VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md)
- [historical owner-accepted v1.6-r2 downgrade prevention](../exchange/VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R2.md)
- [historical owner-accepted v1.6-r2 incident runbook](../exchange/VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R2.md)
- [v1.6-r2 review response](../exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R2.md)
- [v1.6-r2 post-review owner acceptance](../exchange/VISION_STRICT_HEIGHT_V1_6_R2_POST_REVIEW_OWNER_ACCEPTANCE.md)
- [v1.6-r3 review response](../exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R3.md)
- [normative v1.6-r3 downgrade prevention](../exchange/VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md)
- [normative v1.6-r3 incident runbook](../exchange/VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md)
- [normative v1.6-r3 rollout/recovery plan](../exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md)
- [r3 independent re-review report](../exchange/review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_REREVIEW_REPORT.md)
- [r3 independent findings](../exchange/review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_REREVIEW_FINDINGS.md)
- [r3 independent disposition](../exchange/VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_REVIEW_DISPOSITION.md)
- [v1.6-r3 independent re-review package](../exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R3.md)
- [v1.6-r4 review response](../exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R4.md)
- [v1.6-r4 independent re-review package](../exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R4.md)
- [r4 independent disposition](../exchange/VISION_STRICT_HEIGHT_V1_6_R4_INDEPENDENT_REVIEW_DISPOSITION.md)
- [v1.6-r5 review response](../exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R5.md)
- [v1.6-r5 independent re-review package](../exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R5.md)
- [r5 independent disposition](../exchange/VISION_STRICT_HEIGHT_V1_6_R5_INDEPENDENT_REVIEW_DISPOSITION.md)
- [v1.6-r5 post-review owner acceptance](../exchange/VISION_STRICT_HEIGHT_V1_6_R5_POST_REVIEW_OWNER_ACCEPTANCE.md)
- [v1.6 implementation status R1](../exchange/VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_STATUS_R1.md)
- [v1.6-r1 network/database census attestation](../exchange/VISION_STRICT_HEIGHT_V1_6_NETWORK_CENSUS_ATTESTATION_R1.md)
- [initial independent review report](../exchange/review/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEW_REPORT.md)
- [r1 independent re-review report](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_REREVIEW_REPORT.md)
- [r2 independent re-review report](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_REREVIEW_REPORT.md)
- [r2 independent findings](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R2_REREVIEW_FINDINGS.md)
- [r2 independent review closeout](../exchange/VISION_STRICT_HEIGHT_V1_6_R2_REVIEW_CLOSEOUT.md)
- [census execution status](../exchange/VISION_STRICT_HEIGHT_V1_6_CENSUS_EXECUTION_STATUS.md)
- [census signature-gate closeout](../exchange/VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md)
- [r2 owner model evidence](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R2_OWNER_MODEL_EVIDENCE.md)
- [r3 owner model evidence](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R3_OWNER_MODEL_EVIDENCE.md)
- [r3 reviewed-input SHA-256 manifest](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R3_REVIEW_INPUT_SHA256.txt)
- [r4 owner model evidence](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R4_OWNER_MODEL_EVIDENCE.md)
- [r4 reviewed-input SHA-256 manifest](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R4_REVIEW_INPUT_SHA256.txt)
- [r5 owner model evidence](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R5_OWNER_MODEL_EVIDENCE.md)
- [r5 reviewed-input SHA-256 manifest](../exchange/review/VISION_STRICT_HEIGHT_V1_6_R5_REVIEW_INPUT_SHA256.txt)
- [r5 independent re-review output](../exchange/review/r5-review-v1/VISION_STRICT_HEIGHT_V1_6_R5_INDEPENDENT_REREVIEW_REPORT.md)
- [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
