# Vision-Core v1.6 — Strict Height Consensus Specification

- Status: accepted for independent adversarial design review; no runtime authorization
- Date: 2026-08-15, America/New_York
- Issue: `VIS-HEIGHT-01`
- Source baseline: `1438110023a6a2c6b673b9fe6369b58ff63d5683`
- Runtime source delta from `origin/main` `890c98a02c7147e166805fe52002d22d1fcd81f9`: none
- Proposed activation: unconditional from the first non-genesis block in a new
  modern Vision-Core validator/network epoch
- Consensus implementation: **NO-GO pending independent review and separate authorization**

## Executive result

Modern Vision-Core should define block height as derived consensus state, not a
producer-selected label:

```text
for every non-genesis block B with verified parent P:
    B.header.number MUST equal P.header.number + 1
```

The addition is checked. Overflow rejects. The child's number does not activate,
disable, or alter the rule.

The preferred activation is strict-from-genesis for the rebuilt Vision-Core
network in a new exact protocol epoch. That recommendation is now possible
because v1.5 established that the 37,015-block database and the Constellation
block-9 checkpoint are different obsolete testnets, not modern Core production
history. No checkpoint finality rule is needed solely to preserve them.

This document defines a future implementation contract. It changes no block
validity, network message, database, executable, wallet, or Exchange behavior.

## Scope and non-scope

In scope:

- exact height validity rule and error conditions;
- validation location and ordering;
- all ingestion paths;
- fork-choice and reorganization behavior;
- startup, persistence, snapshot, and reindex implications;
- protocol isolation and rollout requirements;
- adversarial acceptance criteria; and
- rollback and recovery boundaries.

Out of scope:

- Rust implementation or tests;
- selecting actual protocol/version numbers;
- modifying genesis, header encoding, VisionX, difficulty, rewards, or fork
  choice;
- importing the old Vision Node testnet into Core;
- activating native VIS swaps;
- Desktop or wallet exposure;
- public-network deployment; and
- production Exchange value movement.

## Current defect

The unified `apply_block` path resolves a known parent but does not compare the
two header numbers. Other rules use the asserted child number:

- coinbase arguments must match it;
- reward calculation receives it;
- VisionX epoch selection receives it;
- canonical indexing and tip metadata persist it; and
- `ChainState` lookups assume it equals vector position.

Consequently an attacker can build an internally consistent malformed-height
block. v1.3 dynamically reproduced canonical `[0,2]`, `[0,1,1]`, and
`[0,100,1]` sequences, including a higher-work reorganization.

## Normative rule

### Genesis

Genesis remains the unique configured block with number zero and the exact
locked genesis hash. The strict-height rule does not redefine genesis.

### Non-genesis child

For a non-genesis candidate `B`, after resolving `P` from
`B.header.parent_hash`:

```text
expected = checked_add(P.header.number, 1)

if expected is undefined:
    reject B with InvalidParentHeightOverflow

if B.header.number != expected:
    reject B with InvalidParentRelativeHeight {
        parent_hash,
        parent_height: P.header.number,
        candidate_height: B.header.number,
        expected_height: expected
    }
```

No saturating, wrapping, platform-width, floating-point, or inferred-vector
arithmetic is permitted.

### Required rejection effects

A parent-height rejection must occur before:

- difficulty or VisionX computation;
- transaction or reward execution;
- state-root mutation;
- side-block or canonical persistence;
- cumulative-work insertion or comparison;
- snapshot creation;
- canonical index or tip changes; and
- orphan-child promotion beyond ordinary validation.

The only permitted residue is bounded diagnostic/peer-policy evidence. The
candidate is not a valid stored side block and contributes no chain work.

## Validation location and ordering

The primary consensus check belongs in `chain::accept::apply_block` after the
existing parent-membership test and `resolve_block` call, and before timestamp
validation. This provides:

1. the actual parent block rather than a claimed height or vector position;
2. one validity decision for live P2P, synchronization, orphan promotion, and
   local mining;
3. cheap rejection before VisionX and state replay; and
4. no database mutation before failure.

Unknown-parent candidates cannot yet be evaluated. They may be held only under
the existing bounded orphan policy. When the parent arrives,
`orphan::process_orphans` re-enters `apply_block`, where the check becomes
mandatory.

Defense-in-depth checks should call the same rule in:

- reorganization branch reconstruction;
- startup canonical preflight and replay;
- staged reindex/migration tooling; and
- local candidate construction, where parent overflow must halt mining.

P2P, sync, API, miner, or Desktop checks may improve diagnostics but cannot
substitute for `apply_block`.

## Rule coverage by block origin

| Origin | Required path and result |
| --- | --- |
| Live block gossip | Decode, resolve parent, apply strict rule in `apply_block`. |
| Range synchronization | Every downloaded block enters `apply_block`; no batch trust. |
| Unknown-parent orphan | Bounded holding only; validate after parent arrival before valid storage. |
| Side-chain child | Validate against the named side/canonical parent before side storage. |
| Higher-work branch | Every member must already be strict-valid; replay checks continuity again. |
| Local miner | Construct with checked parent plus one and submit through `apply_block`. |
| Startup/restart | Preflight by tip-hash ancestry, then replay the same rule. |
| Snapshot recovery | Snapshot lineage cannot bypass canonical ancestry validation. |
| File/bootstrap/import tool | Must use the same validator or independently equivalent preflight. |

## Fork choice and reorganization

Strict height does not replace cumulative work.

For every individually valid candidate:

```text
candidate_work = parent_work + candidate.difficulty
```

The existing greater-work and equal-work policies remain unchanged. The new
height predicate is evaluated before work eligibility.

During reorg reconstruction, for `ancestor A` and ordered branch blocks
`B[0..n]`:

```text
B[0].parent_hash == hash(A)
B[0].number      == checked_add(A.number, 1)

for i > 0:
    B[i].parent_hash == hash(B[i-1])
    B[i].number      == checked_add(B[i-1].number, 1)
```

A malformed branch is rejected regardless of total PoW. A valid strict branch
may reorganize from genesis or any later common ancestor according to existing
cumulative-work rules. This proposal adds no finality checkpoint and no maximum
reorg depth.

## Activation model

### Selected proposal

Use a new software/network compatibility epoch whose validator applies strict
height to every non-genesis modern Core block. Genesis ancestry is the boundary:

```text
configured genesis
    -> first child must be 1
    -> every descendant is parent + 1
```

There is no in-chain activation height. The validator rule is unconditional.

The network epoch must include:

- an exact `PROTOCOL_VERSION` change so protocol-4 peers are rejected;
- an exact `CONSENSUS_VERSION` update for diagnostics/release identity;
- immutable genesis, economics, VisionX, and network identity checks; and
- release documentation declaring the broad and strict validators
  incompatible.

Adding an independently validated consensus-rules fingerprint to the handshake
is a reviewable hardening option, not required by this proposal if the exact
protocol epoch already partitions peers. The exact constants are owner-selected
only after review.

### Preconditions

Strict-from-genesis is valid only if all remain true at approval:

1. modern Vision-Core has no authoritative post-genesis production history
   requiring legacy validity;
2. the launch population can be upgraded or freshly initialized as one epoch;
3. no release promises import of the old Vision Node or Constellation testnets;
4. all launch databases pass strict preflight or are clean genesis-only stores;
5. old protocol peers are excluded before block exchange; and
6. independent review approves the rule, implementation plan, and evidence.

Discovery of contrary evidence is a stop condition, not a reason to weaken the
rule silently.

## Database and reindex contract

Current height indexes are not trustworthy evidence because the defect can
create gaps or overwrites. Preflight must be offline and read-only first:

1. acquire exclusive ownership and identify the exact database path;
2. preserve and verify a backup or forensic copy;
3. read `meta:tip_hash`, load that exact block, and verify the hash/key;
4. walk parent hashes backward with cycle and missing-parent detection;
5. reach the exact configured genesis;
6. reverse the path and validate every block, including strict height;
7. recompute cumulative work with checked arithmetic;
8. replay transactions, rewards, state roots, and snapshots;
9. compare `height:*`, `meta:tip_height`, and snapshot metadata as derived data;
10. produce a signed/machine-readable report before any staged write.

Outcomes:

| Database | Result |
| --- | --- |
| Empty/new | Initialize exact genesis under strict release. |
| Genesis only | Pass after exact identity checks. |
| Sequential modern Core qualification chain | Eligible for staged full replay/reindex; not automatically production authority. |
| Malformed canonical number | Fail closed; never renumber. |
| Missing parent, cycle, tip conflict, wrong genesis/network | Halt and quarantine. |
| Old Vision Node/Constellation encoding | Reject as unsupported unless a separate import product is approved. |

Any replacement indexes, state, and snapshots are built in a separate database
or namespace, flushed, reopened, and revalidated. No live database is repaired
in place. Exact schema and migration markers remain owner decisions.

## Restart, snapshot, and readiness

Restart must derive the same canonical chain and state as live validation.
Numeric iteration from zero through an untrusted tip number is not sufficient.
Startup must fail closed on ancestry, strict-height, index, snapshot, work, or
state mismatch.

Core must not report chain readiness to Desktop, wallets, miners, or future
Exchange consumers until strict epoch and database identity are established.
Diagnostic errors should identify parent hash, parent/candidate/expected
numbers, and database phase without dumping secrets or unbounded peer data.

## Compatibility and downgrade

The strict validator accepts a subset of blocks accepted by protocol-4 Core.
Old nodes may follow a malformed greater-work chain that strict nodes reject.
Therefore mixed validation is an intentional network partition, not a rolling
compatibility mode.

- Old and strict peers reject each other at handshake.
- Out-of-band blocks still receive strict validation.
- Node count and hash power do not override validity.
- Downgrade after strict operation is unsafe even if the old binary can read
  the database.
- After strict-network launch, recovery is a corrected strict release or halt,
  never rejoining the broad-rule epoch.

## Exchange consequences

Strict height is necessary but not sufficient for height-locked VIS assets.
After implementation and release, Exchange still requires:

- strict-chain maturity selected by owner policy;
- deterministic claim/refund state and reorg semantics;
- independently reviewed VIS/BTC timeout algebra;
- the reserved-buyer BTC commitment proof;
- crash/restart and two-wallet reconstruction tests; and
- production security authorization.

Until then, native VIS lock/claim/refund and production Exchange remain
**NO-GO**.

## Implementation-gate checklist

| Gate | Required evidence |
| --- | --- |
| Review authorization | ADR accepted for independent adversarial review. |
| Version epoch | Owner-selected exact constants and handshake vectors. |
| Database policy | Approved schema/preflight/reindex/backup design. |
| Independent design review | No open critical/high findings. |
| Post-review design approval | Owner explicitly approves the corrected design after review. |
| Implementation authorization | Owner separately authorizes a named isolated Core implementation. |
| Characterization regression | Tests fail on current broad validator for the expected reason. |
| Isolated implementation | Consensus-only commits with no product/runtime feature mixing. |
| Expanded validation | Exact vectors, release suite, VisionX, persistence, restart, reorg, snapshots, sync, and multi-node evidence. |
| Release authorization | Separately approved candidate commit and immutable release process. |

Owner acceptance authorizes independent adversarial review of this design only.
No item in this document authorizes implementation.

## Source evidence map

Line references use source baseline `1438110`; source is unchanged from
`origin/main` `890c98a`:

- unified acceptance and parent resolution: `src/chain/accept.rs:416–501`;
- timestamp/difficulty/PoW stages after the proposed check:
  `src/chain/accept.rs:503–545`;
- child-number consumers and canonical/side lanes:
  `src/chain/accept.rs:549–682`;
- reorg branch reconstruction and persistence:
  `src/chain/reorg.rs:117–291`;
- numeric persistence and startup loading: `src/chain/storage.rs`;
- canonical vector/index invariant: `src/chain/state.rs:17–155`;
- orphan re-entry: `src/chain/orphan.rs:10–25`;
- local height construction and submission: `src/miner/job.rs:133` and
  `src/miner/manager.rs:137–138`;
- exact protocol handshake: `src/p2p/protocol.rs:45–196`; and
- consensus/protocol constants: `src/config/constants.rs:23–42`.
