# 0016: Strict Parent-Relative Block Height

- Status: Proposed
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

## Proposed decision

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

The strict release must use a new exact P2P protocol epoch and must reject
broader-rule peers before block exchange. The precise protocol and consensus
version numbers remain **Owner Decision Required**. A protocol bump isolates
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

## Owner decisions required before implementation

1. Accept, revise, or reject this exact consensus rule and validation order.
2. Select the new protocol/consensus epoch identifiers.
3. Confirm that no authoritative post-genesis production Core lineage exists
   and freeze the launch evidence supporting that conclusion.
4. Decide whether legacy Vision Node testnet import is excluded or separately
   supported.
5. Approve database schema, preflight, backup, reindex, downgrade, and incident
   recovery policy.
6. Approve the rollout topology and the minimum strict-chain maturity required
   before any height-dependent VIS primitive may hold value.
7. Approve an isolated implementation only after independent review closes all
   blocking findings.

## Gate

| Gate | Status |
| --- | --- |
| Exact parent-relative rule | **PROPOSED** |
| Modern lineage compatibility | **GO, conditional on no production post-genesis history** |
| Legacy testnet import | **OUT OF SCOPE / OWNER DECISION** |
| Independent design review | **PENDING** |
| Consensus implementation | **NO-GO** |
| Height-dependent VIS implementation | **NO-GO** |
| Production Vision Exchange | **NO-GO** |

## Evidence

- [v1.3 consensus characterization](../exchange/VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md)
- [v1.5 authoritative lineage report](../exchange/VISION_AUTHORITATIVE_LINEAGE_REPORT.md)
- [v1.6 strict-height specification](../exchange/VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
- [v1.6 adversarial matrix](../exchange/VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
- [v1.6 rollout and recovery plan](../exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md)
- [v1.6 independent review package](../exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEW_PACKAGE.md)
- [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
