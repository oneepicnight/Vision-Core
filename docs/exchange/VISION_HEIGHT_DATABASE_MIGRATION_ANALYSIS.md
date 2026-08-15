# Vision Height Database Migration Analysis

Status: investigation/design only; no production database was migrated
Issue: malformed block heights can corrupt canonical indexes and restart
reconstruction even when the block graph still exists.

## Scope separation

There are three database classes and they must not be crossed:

1. **Legacy Vision Node databases** use legacy JSON records and key schemes.
   The 37,015-block and Constellation databases are obsolete test-network
   archives. Vision-Core import compatibility is `UNKNOWN / NOT TESTED`.
2. **Vision-Core test databases** use `block:{hash}`, `height:{n}`, and
   `meta:tip_*` with bincode blocks. Hundreds of retained copies belong to
   qualification, soak, replay, adversarial, and dry-run work.
3. **Future authoritative Vision-Core database** must carry an approved strict
   protocol/network identity and trustworthy canonical indexes.

A legacy database must never be placed in a Core data directory and “tried.” A
conversion, if ever desired for archival research, requires a separate format
specification and destination database.

## Why an in-place rule change is insufficient

Current Core persistence uses:

```text
block:{hash}      -> bincode(Block)
height:{n}        -> canonical block hash
meta:tip_height   -> decimal height text
meta:tip_hash     -> canonical tip hash
```

Startup iterates numeric heights from zero through `meta:tip_height`. A
previously accepted child with a repeated, skipped, backward, or enormous
number can cause:

- overwrite or collision in `height:{n}`;
- missing numeric mappings;
- a tip height inconsistent with parent ancestry;
- blocks reachable by hash but unreachable by numeric replay;
- a canonical index that names the wrong block;
- incorrect cumulative work or state replay order;
- restart failure; or
- allocation/iteration/panic denial of service.

Adding a strict check to new block acceptance does not repair or even reliably
detect old persisted corruption.

## Recommended preflight

Before an upgraded binary writes anything:

1. Resolve and display the exact absolute database path.
2. Acquire an exclusive lock; fail if another process may be using it.
3. Hash/copy the original database and record file sizes and timestamps.
4. Read immutable network, genesis, protocol epoch, schema, and economics
   identity. Missing identity is a halt, not a default.
5. Read `meta:tip_hash`; do not trust `meta:tip_height` as authority.
6. Walk parent hashes from the claimed tip to exact genesis using a visited set.
7. Reject missing parents, cycles, duplicate hashes with different bytes,
   malformed encodings, wrong genesis, or unbounded traversal.
8. Recompute each block hash, transaction root, PoW, cumulative work, and state
   transition under the correct epoch rules.
9. Check parent-relative height at every strict-epoch edge.
10. Compare reconstructed ancestry with every existing `height:` key and tip
    field. Report differences without repairing the source.

For the preferred pre-launch epoch, any non-genesis Core database belongs to a
test network unless separately approved. The safest default is refusal plus a
fresh authoritative database.

## Migration/reindex choices

### Fresh sync or fresh genesis

Preferred when there is no authoritative post-genesis Core history. Preserve
test databases as evidence and launch the strict network in a new empty data
directory. This avoids legitimizing arbitrary test forks or malformed indexes.

### Offline reindex into a new database

Use only for an owner-approved retained Core lineage:

1. keep the source immutable;
2. reconstruct the canonical parent graph from exact genesis/checkpoint and
   verified cumulative work;
3. replay consensus/state in parent order;
4. write `block:`, `height:`, snapshots, cumulative-work metadata, and tip into
   a newly created destination;
5. bind the destination to an explicit schema/network/epoch identity;
6. flush, close, reopen, and repeat the entire verification;
7. compare pre/post canonical block hashes and state roots;
8. atomically select the destination only after approval; and
9. retain the source and signed/hash manifest for rollback investigation.

### In-place migration

Not recommended. It weakens rollback evidence, risks partially rewritten
indexes, and cannot safely distinguish a crash from an intentionally completed
transition without a schema/migration journal that Core does not presently
have.

## Malformed-input outcomes

| Finding | Required outcome |
| --- | --- |
| Wrong genesis/network/epoch | Halt before writes |
| Missing parent or cycle | Halt; database structurally invalid |
| Duplicate/repeated canonical number | Halt; never choose by numeric key |
| Skipped/backward/overflow height in strict epoch | Halt; invalid chain |
| Malformed height only in disposable pre-launch test chain | Archive or discard; do not promote |
| Height index disagrees with verified parent walk | Rebuild only into a new destination after approval |
| Stored hash differs from recomputed hash | Halt; preserve forensic evidence |
| PoW/transaction/state replay failure | Halt; report exact first failing block |
| Activation checkpoint absent | Cannot enter strict epoch |
| Extra side blocks | Preserve or prune only under an approved policy; never let them define canonical index by height |
| Unknown legacy Vision Node format | Refuse; separate converter/research required |

## Required database identity additions

A future design should bind at least:

- schema version;
- network ID and exact genesis hash;
- consensus/protocol epoch;
- canonical block-encoding version;
- economics and VisionX/PoW fingerprints;
- activation checkpoint hash if Option 2 is chosen;
- last successfully completed migration/reindex ID; and
- downgrade prohibition marker after strict activation.

These fields support detection; they are not substitutes for replay.

## Snapshot impact

Snapshots can preserve state while hiding malformed ancestry. A snapshot may be
used only after proving:

- its network/epoch identity;
- its exact canonical block hash;
- that the block descends from genesis and any activation checkpoint;
- that the snapshot state root equals the block's committed state root; and
- that the tail from snapshot to tip passes strict height and full consensus
  replay.

Never activate strict rules based on a snapshot's self-reported height alone.

## Restart, downgrade, and rollback

The release gate must include:

- clean start;
- restart after one strict block and after many blocks;
- restart after a reorg among strict descendants;
- crash at each reindex phase;
- source/destination selection after crash;
- downgrade attempt after strict activation; and
- recovery with corrupted `height:` and `meta:tip_*` values.

An old binary must fail closed on a strict-epoch database. Operational rollback
may restore a preserved pre-activation database only if governance also defines
the network-level consequences; local file rollback cannot undo blocks already
accepted by peers.

## Decision

For the currently supported historical conclusion—no authoritative
post-genesis Core history—the database recommendation is:

**fresh strict-epoch Vision-Core database; archive all prior test databases.**

If the owner later elects to preserve a particular Core dry-run chain, require
an offline full validation scan and reindex into a new database. No production
migration is authorized by this report.
