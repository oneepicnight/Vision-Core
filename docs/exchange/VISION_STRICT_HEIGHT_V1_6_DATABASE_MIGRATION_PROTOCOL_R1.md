# Vision-Core v1.6-r1 — Strict Database Preflight and Migration Protocol

- Status: corrected design for independent re-review; no implementation authority
- Closes: `SH16-001`
- Source database rule: never opened by sled or Vision-Core
- Migration shape: sealed evidence copy, disposable working copy, separately
  built versioned destination, signed activation pointer
- In-place repair: prohibited

## Fixed identities

The corrected design assigns these review values. Changing any value requires
re-review before implementation:

| Identity | Value |
| --- | --- |
| Strict P2P protocol | `5` |
| Strict consensus diagnostic version | `4` |
| Consensus ruleset ID | `vision-mainnet-consensus-v4-strict-height-v1` |
| Strict database format magic | `VISION-STRICT-CHAIN` |
| Strict database schema | `2` |
| Migration protocol | `vision-strict-migration-v1` |
| Hash algorithm for files/reports | SHA-256 |
| Report signature algorithm | Ed25519 |

Protocol 5 maps immutably to exactly this ruleset and schema. Reuse for another
ruleset is prohibited.

## Directory and artifact layout

Strict Core does not consume the legacy `VISION_DATA_DIR/chain.db` layout. It
uses a new mandatory `VISION_STRICT_DATA_DIR` root:

```text
<strict-root>/
  STRICT_ROOT.json
  ACTIVE.json
  stores/
    <store-id>/
      STORE_COMPLETE.json
      store-v2.sled/
      reports/
  staging/
    <migration-id>/
      BUILDING.json
      store-v2.sled/
      reports/
  quarantine/
    <migration-id>/
      side-blocks/
      QUARANTINE_MANIFEST.json
```

Strict runtime opens only the `store-v2.sled` named by a valid `ACTIVE.json`.
It never scans for a likely database and never falls back to `chain.db`.

`STRICT_ROOT.json`, `STORE_COMPLETE.json`, `ACTIVE.json`, and signed reports use canonical
UTF-8 JSON with lexicographically sorted keys, no insignificant whitespace,
decimal integers, lowercase hexadecimal hashes, and a trailing newline.

## Authority and signatures

The strict release manifest freezes two distinct Ed25519 public keys:

1. a repository-owner/release authority key; and
2. the launch node operator's migration-attestation key.

Migration completion and activation require detached signatures from both
keys over:

```text
SHA256("VISION-STRICT-MIGRATION-V1\0" || canonical_report_bytes)
```

Neither key can spend VIS or redirect chain state. They authorize only a local
database migration/cutover assertion. Private keys are never stored in the
database or node configuration. Key replacement requires a separately signed
release manifest and cannot retroactively validate an earlier migration.

## Source acquisition: no source sled open

The source node must be stopped. The migration process then performs these
steps before any database library is invoked:

1. Resolve and display the exact absolute source path.
2. Refuse a root path, home directory, workspace root, strict active store, or
   path containing a live node lock/process.
3. Resolve final handle-based identity and record every symlink, junction,
   mount, or reparse point; refuse ambiguous/redirection paths and require the
   copy destination to be a distinct physical location.
4. Acquire an exclusive operator lock outside the source database directory.
5. Enumerate every source file by normalized relative path, size, and SHA-256.
6. Copy the complete source tree to `sealed-evidence/<source-id>` using the
   filesystem copy mechanism.
7. Hash every sealed-copy file and require exact manifest equality.
8. Mark the sealed copy non-writable where supported and never open it with
   sled.
9. Create a second `working-preflight/<source-id>` copy from the sealed copy.
10. Verify its pre-open manifest exactly.
11. Open only the disposable working copy with the historical reader.

Sled may alter the working copy during recovery. That is permitted and
recorded. The source and sealed evidence copy are never opened. At preflight
completion, their file manifests are recomputed and must remain identical to
the acquisition manifest.

If a platform cannot produce and verify both copies while the source is
exclusively offline, migration halts.

## Source schema admission

The migration tool supports only explicitly enumerated source readers. For the
initial strict release:

- `vision-core-unversioned-schema-v1` is recognized only when the expected Core
  key families, exact configured genesis, supported bincode block shape, and
  approved source release range all match;
- genesis-only Core databases are admitted through the same checks;
- old Vision Node and Constellation layouts are classified
  `UnsupportedLegacyTestnet` before any source-specific parser opens them; and
- unknown, mixed, or ambiguous layouts halt.

Folder names, `mainnet` strings, and `node_version` labels are never identity
proof.

## Canonical preflight algorithm

The working-copy reader:

1. reads `meta:tip_hash`; absence is a hard failure when block data exists;
2. loads exactly `block:<tip_hash>` and verifies the serialized block hashes to
   that key;
3. walks `parent_hash` backward while maintaining a visited-hash set;
4. rejects cycles, missing parents, conflicting bytes, malformed hashes, and
   any path not ending at exact configured genesis;
5. reverses the authenticated path;
6. validates genesis identity and every block under its governing rule;
7. applies strict parent-relative height from the first child;
8. enforces `MAX_BLOCK_HEIGHT = 269_107_199` and terminal-chain behavior;
9. recomputes VisionX, difficulty, timestamps, transactions, rewards, balances,
   nonces, state roots, and cumulative work with checked arithmetic;
10. derives canonical height indexes and tip height from path position;
11. compares existing `height:*`, tip metadata, and snapshots as non-authority;
12. records the first exact failure plus complete violation counts; and
13. emits a canonical preflight report.

The algorithm never loops to `meta:tip_height`, allocates from a claimed
height, or chooses another tip.

## Side blocks and snapshots

All `block:*` records not on the authenticated canonical path are enumerated by
hash into the quarantine manifest. Their bytes are preserved in a separately
hashed evidence bundle. They are not copied into the active strict store and
are not reorg-eligible.

Snapshots are never copied as authority. Each snapshot is classified valid,
stale, corrupt, or foreign by canonical block hash and state root. The strict
destination rebuilds snapshots from verified replay only.

## Destination build state machine

Only these transitions exist:

```text
ABSENT -> BUILDING -> COMPLETE -> ACTIVE
                   \-> FAILED
```

There is no transition from `FAILED` to `COMPLETE` and no transition backward.
A retry receives a new migration ID and directory.

### BUILDING

Before the destination database is created, write and durably flush
`BUILDING.json` containing:

- migration ID and protocol;
- tool binary SHA-256 and source commit;
- source/sealed/working manifest hashes;
- network, genesis, ruleset, protocol, schema, and maximum height;
- canonical source tip and block count;
- destination absolute path; and
- creation time and operator public-key identity.

The strict runtime refuses every store under `staging/`.

### COMPLETE

Build `store-v2.sled` from verified canonical blocks in parent order using
strict schema-2 keys. Flush and close it. Reopen it through the strict reader,
replay it completely, and require identical tip hash, state root, cumulative
work, balances, nonces, indexes, snapshots, and block count.

Close it again, hash the complete initial destination artifact set, produce the
canonical migration report, and obtain both detached signatures. Write and
flush a new `STORE_COMPLETE.json.tmp` containing the report hash, initial
database-file manifest, both signatures, and all strict identities. Atomically
rename that file to `STORE_COMPLETE.json`, then atomically rename the closed
directory from `staging/<migration-id>` to `stores/<store-id>` on the same
filesystem. The final store ID and destination path were frozen in
`BUILDING.json`; neither may change during promotion. Flush the `staging/` and
`stores/` parent directories after the directory rename. If durable
same-filesystem file and directory rename are unavailable, the platform is
unsupported.

The initial database-file manifest proves what was activated; it is not an
assertion that a live sled store stays byte-identical while accepting blocks.
After activation, `STRICT_ROOT.json`, `ACTIVE.json`, `STORE_COMPLETE.json`,
reports, and signatures are immutable control artifacts. Database integrity is
proved semantically at startup/replay and by later stopped-node evidence
manifests and backups.

### ACTIVE

Activation is an explicit operator step after COMPLETE verification. Write
`ACTIVE.json.tmp`, containing the complete store ID, manifest/report hashes,
both signatures, and ruleset identity. Flush file and parent directory, then
atomically replace `ACTIVE.json`.

Strict runtime opens no database when `ACTIVE.json` is absent, malformed,
unsigned, references staging, references a missing/non-`COMPLETE` store, or
disagrees with the store's immutable control artifacts and internal schema and
epoch markers.

## Interruption behavior

| Interruption | Required result |
| --- | --- |
| Before sealed copy verification | No reader open; restart acquisition. |
| During working-copy preflight | Source/sealed copy unchanged; discard working copy. |
| During BUILDING | No active pointer exists; destination is unstartable. |
| During flush/reopen verification | State remains BUILDING; mark FAILED on next inspection. |
| During report signing | Store may be complete internally but remains unstartable without signatures. |
| Before ACTIVE atomic replace | Prior ACTIVE remains authoritative or none exists. |
| After ACTIVE replace | Runtime verifies the complete pointer/store contract before opening. |

No recovery procedure edits a partial destination into completeness.

## Backup, restore, and retention

Before activation, make a new disposable restore working copy from the sealed
source copy; the sealed copy itself remains unopened. Separately restore a
backup of the completed strict store. The drills must reproduce the same
report hash and strict tip/state. Activation requires a signed
`RESTORE_DRILL_PASS` record.

Retain:

- the untouched source;
- sealed evidence copy and manifest;
- completed strict-store backup;
- quarantine bundle;
- reports and signatures; and
- restore evidence

for at least 90 days and through two independently qualified strict releases,
whichever is longer. Destruction after that period is a separate authorized
operation, never part of migration.

## Report minimum fields

The canonical report includes every identity above plus source and destination
paths, file manifests, block counts, first/last hashes, violation counts,
reconstructed work and state root, snapshot results, quarantine counts,
interruption/retry ID, close/reopen result, restore-drill result, tool timing,
and an explicit statement that no block was renumbered or rewritten.

## Fail-closed outcomes

Any identity mismatch, missing parent, cycle, malformed height, hash/PoW/state
failure, arithmetic overflow, unknown source, incomplete marker, signature
failure, cross-filesystem cutover, changed source/sealed manifest, failed
restore drill, or unexpected file halts without activation.

This protocol authorizes no migration implementation or database write.
