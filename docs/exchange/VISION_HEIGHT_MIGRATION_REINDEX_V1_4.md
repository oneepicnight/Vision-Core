# Vision Exchange v1.4 — Height Database Migration and Reindex Specification

- Status: design only; no migration implementation authority
- Applies to: rebuilt Vision-Core storage after an approved height activation
- Principle: block hashes and verified parent ancestry are authoritative;
  asserted-height indexes are not
- Automatic repair of malformed canonical history: **PROHIBITED**

## Purpose

Current rebuilt Core persists canonical data as:

```text
block:{hash}       -> bincode(Block)
height:{number}    -> block hash
meta:tip_hash      -> canonical tip hash
meta:tip_height    -> asserted tip number
snap:*:{number}    -> height-keyed state snapshots
```

v1.3 proved that a skipped number can leave an index gap and a repeated or
backward number can overwrite an earlier index. Startup then trusts
`meta:tip_height` and walks numeric keys without revalidating parent linkage.

Any strict-height release therefore needs a fail-closed preflight and a
reviewed migration. Merely adding a validation check to new incoming blocks
does not make an existing database safe.

## Safety invariants

1. Never open or mutate a potentially live database without exclusive
   ownership.
2. Never infer canonical ancestry from `height:*` alone.
3. Start from an authenticated `meta:tip_hash` and traverse `block:{hash}`
   parent links back to the configured genesis.
4. Treat `meta:tip_height`, height indexes, in-memory vector position, and
   snapshots as derived data.
5. Never renumber, rewrite, rehash, or re-mine an existing block as repair.
6. Never silently select a different tip when tip metadata is missing or
   inconsistent.
7. Build replacement indexes and state in a separate database or staging
   namespace; do not repair in place.
8. Preserve the original database and a cryptographic migration report until
   an owner-approved retention period ends.
9. Refuse startup when the node cannot prove the required activation checkpoint
   ancestry.
10. No Exchange or time-locked asset may activate merely because migration
    completed; consensus activation and maturity are separate gates.

## Preflight inputs

An approved migration release must carry immutable values for:

- network and genesis identity;
- source and destination schema identifiers;
- approved activation checkpoint hash and its expected header number;
- legacy and strict validation epochs;
- economics and PoW fingerprints;
- minimum supported source release/database format;
- expected backup and rollback procedures; and
- the exact migration-tool artifact hash.

The current database has no general schema-version framework. Adding one is a
separate persistence decision and must not be improvised by the Exchange track.

## Read-only preflight sequence

### 1. Acquire and identify

- Require the node process to be stopped.
- Acquire an exclusive database lock.
- Resolve and print the exact absolute database path.
- Verify network, genesis, release, and source schema identity.
- Record file sizes and cryptographic hashes where the storage engine permits a
  stable offline representation.
- Create and verify an owner-approved backup before any write-capable stage.

If identity is missing or ambiguous, halt. Do not guess from folder names.

### 2. Authenticate the tip

- Read `meta:tip_hash`.
- Load exactly `block:{tip_hash}`.
- Verify the block hashes to that key under the historical rule set applicable
  to it.
- Compare `meta:tip_height` only as a consistency observation.

If `meta:tip_hash` is absent, references a missing block, or hashes
inconsistently, halt and quarantine. Do not choose the numerically highest key
or heaviest-looking stored block automatically.

### 3. Reconstruct canonical ancestry

Walk backward from the authenticated tip by each block's `parent_hash` until
the configured genesis is reached. Maintain a visited-hash set and reject:

- cycles;
- missing parents;
- duplicate hashes with conflicting bytes;
- wrong genesis;
- hash or PoW failure;
- invalid timestamp, difficulty, transaction, reward, state-root, or economics
  behavior under the applicable historical rules; and
- any block after the activation anchor whose number is not exactly its
  parent's number plus one.

Before activation, record every height discontinuity even if the legacy rule
would accept it. An owner decision—not the migration tool—determines whether
such a history can proceed.

### 4. Establish activation ancestry

- Locate the exact approved checkpoint hash in the reconstructed path.
- Verify that all earlier blocks are its ancestors and all later blocks are its
  descendants.
- Verify the checkpoint's expected hash, header number, network, economics, and
  PoW identity.
- Reject a database whose post-activation tip does not descend from the
  checkpoint.

Activation is never inferred from `meta:tip_height` or a candidate header
number.

### 5. Compare derived data

For every reconstructed canonical block, compare:

- expected sequence position;
- header number;
- `height:{number}` mapping;
- canonical hash/index entries;
- cumulative work reconstructed with checked arithmetic;
- tip metadata;
- balances and nonces produced by deterministic replay; and
- snapshot metadata, block hash, and state root.

All mismatches enter the signed migration report. A mismatch is not repaired
during the read-only phase.

## Staged rebuild

Only after a clean preflight and explicit operator confirmation may an approved
tool create a replacement database.

1. Create a new destination database with the approved schema identity.
2. Copy or replay raw canonical blocks in verified parent order.
3. Derive sequential canonical indexes from verified ancestry.
4. Recompute cumulative work with overflow checked and consensus-defined.
5. Replay account state, transactions, rewards, and nonces.
6. Recreate snapshots from canonical state; do not copy height-keyed snapshot
   authority blindly.
7. Store the checkpoint and validation-epoch metadata.
8. Preserve side blocks in a quarantine namespace or separate evidence bundle
   according to owner policy; do not make them reorg-eligible until revalidated.
9. Flush, close, reopen, and perform the full startup validation against the
   destination.
10. Repeat the scan and prove that a second migration attempt is idempotent.

The destination is not activated by overwriting the source directory. An
approved atomic directory switch or explicit configuration selection must keep
rollback possible.

## Malformed database outcomes

| Finding | Required behavior |
| --- | --- |
| Missing height index but complete clean parent path | Report; staged indexes may be rebuilt after approval |
| Repeated/backward index overwrite but complete clean parent path | Report; reconstruct by hash, never by numeric key |
| Malformed height before activation | Halt for owner adjudication; never auto-renumber |
| Malformed height after activation | Reject database as invalid for strict network |
| Missing parent block | Halt and quarantine |
| Tip metadata disagreement | Halt; do not auto-select a tip |
| Snapshot mismatch | Reject snapshot and rebuild only from verified replay |
| Side branch crosses checkpoint | Quarantine/reject as reorg candidate |
| Unknown schema/network/genesis | Halt |
| Arithmetic overflow | Halt; never saturate or wrap |

Renumbering is forbidden because the number is consensus-committed into PoW,
coinbase, reward calculation, and state. Changing it creates a different block
and potentially a different ledger.

## Startup behavior after migration

A strict node should fail closed unless it can verify:

- schema and network identity;
- canonical tip hash and parent chain;
- exact checkpoint ancestry;
- continuous post-activation height;
- canonical index agreement;
- reconstructed cumulative work;
- state and snapshot integrity; and
- a migration-complete marker bound to the approved tool and report.

Startup must not fall back to an empty chain when persisted tip metadata exists,
must not silently resync over inconsistent local state, and must not expose
wallet or Exchange readiness until these checks pass.

## Sync and reorganization requirements

- Remote height summaries are hints, not activation evidence.
- Block ingestion, orphan promotion, bootstrap replay, local mining, file
  import, and reorg replay must share the same checkpoint/height rule.
- A reorg may replace descendants of the checkpoint only.
- A branch that omits the checkpoint is invalid regardless of claimed height
  or cumulative work.
- Side-chain cumulative work must be reconstructed from verified parent hashes.
- Restart after a successful descendant reorg must produce the same canonical
  sequence and state.

## Rollback boundary

A rollback to software that accepts the broader legacy block set is unsafe once
strict activation has occurred. Such a node can follow a chain the strict
network rejects.

Operational rollback may restore the pre-migration database only before the
activation checkpoint's strict child is accepted. After activation, recovery
means deploying a corrected strict validator or halting—not downgrading into
mixed consensus.

This irreversible operational boundary must be explicit in the release plan,
operator prompts, and signed migration report.

## Migration report minimum fields

- source and destination absolute paths;
- source/destination schema and release identifiers;
- tool artifact hash;
- genesis, checkpoint, and tip hashes;
- canonical block count and number range;
- parent, number, hash, PoW, state, index, and snapshot violation counts;
- reconstructed cumulative work;
- side-block disposition counts;
- backup location and verification result;
- destination reopen/replay result;
- operator identity and timestamps; and
- an explicit statement that no block was renumbered or rewritten.

## Gate

This specification is ready for owner and independent review. No migration
tool, schema change, startup change, database write, or runtime validation rule
is authorized. Height-dependent assets remain **NO-GO**.
