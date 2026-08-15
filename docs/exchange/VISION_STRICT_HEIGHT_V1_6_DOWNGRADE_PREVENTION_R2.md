# Vision-Core v1.6-r2 — Mechanical Downgrade Prevention

- Status: second correction proposed for independent re-review; no implementation authority
- Closes: `SH16-002`
- Also addresses: `SH16-R1-010`
- Safety target: a supported legacy Core launch cannot open, mutate, or serve
  the active strict store

## Immutable compatibility mapping

| Item | Strict value |
| --- | --- |
| P2P protocol | `5` |
| Consensus diagnostic version | `4` |
| Ruleset | `vision-mainnet-consensus-v4-strict-height-v1` |
| Database schema | `2` |
| Legacy data setting | rejected/ignored by strict package |
| Strict data setting | `VISION_STRICT_DATA_DIR` |
| Strict database path | `<strict-root>/stores/<store-id>/store-v2.sled` |

Protocol 5 is never reused. Protocol-4 and protocol-2 peers are rejected before
block exchange in both directions.

## Mechanical isolation layers

### Separate configuration and path semantics

Strict Core does not read `VISION_DATA_DIR` and never appends `chain.db`.
It requires `VISION_STRICT_DATA_DIR` and a signed `ACTIVE.json` pointer.

The strict binary—not only its launcher—canonicalizes the configured root by
handle/final path, requires the signed canonical absolute root to match, and
rejects symbolic links, junctions, mount redirection, or other reparse points
in the root, active-store path, or their existing ancestors. Root, staging,
and stores must be on the same approved filesystem/volume. These checks occur
before creating or opening any database path.

Legacy Core always appends `chain.db` to its configured data directory.
Therefore:

- pointed at `<strict-root>`, it can only create/open the sibling
  `<strict-root>/chain.db`, never `store-v2.sled`; and
- pointed at `store-v2.sled`, it can only create/open a nested
  `store-v2.sled/chain.db`, never the strict sled tree itself.

Strict startup recursively rejects either legacy `chain.db` residue and
requires operator quarantine before reopening. It also rejects unexpected
control files or directories outside `store-v2.sled`. Files inside the live
sled tree may legitimately rotate or grow; pre-open traversal does not pretend
that their activation-time hashes remain constant. It specifically rejects
any nested path named `chain.db` and any link/reparse redirection, then relies
on schema identity and semantic replay for live database contents.

### Incompatible schema and fail-closed identity

The strict store uses schema-2 key namespaces and mandatory magic/ruleset/epoch
records. Strict startup refuses missing or mismatched records before chain
loading.

For defense in depth, schema 2 reserves legacy `meta:tip_height` with the
non-numeric value `STRICT_SCHEMA_2_REFUSES_LEGACY_CORE`. If a legacy binary is
deliberately directed at the exact strict sled tree through an unsupported
filesystem manipulation, its existing numeric parse fails before application
block writes or service startup.

The authoritative protection remains physical path separation; the sentinel
does not make arbitrary administrator tampering safe.

### Package and launcher boundary

The strict artifact has a distinct package identity and launcher profile. The
launcher freezes binary SHA-256, protocol/ruleset identity, strict root, and
configuration hash. It refuses:

- the legacy data variable;
- a root containing the legacy `chain.db` layout;
- a strict root owned by another network/ruleset;
- an unsigned or incomplete active pointer; and
- a binary/config hash not present in the signed launch manifest.

Desktop may later invoke only the verified strict launcher. Direct Desktop
database access remains prohibited.

## Downgrade-attempt detection and startup order

Detection has two distinct phases. Neither phase permits network, mining,
relay, transaction-admission, API, or application-level database writes.

### Phase 1: pre-open filesystem and control checks

Without opening sled, strict startup validates canonical paths, links/reparse
points, immutable control artifacts, signed root/active/store identities, and
the filesystem namespace. It fails with `DowngradeResidueDetected` on:

- `<strict-root>/chain.db` or any nested `chain.db`;
- an unexpected top-level/control path;
- a changed immutable control artifact;
- a symlink, junction, mount redirection, or other reparse point;
- a control-level ruleset/schema/protocol mismatch; or
- evidence that a store was copied or renamed outside activation protocol.

Phase 1 never claims to inspect sled key namespaces. On failure, the active
store remains unopened and the incident runbook controls recovery.

### Phase 2: post-open, pre-service schema and key checks

After Phase 1 passes, startup creates and verifies a sealed stopped-store
evidence copy in the launch-manifest evidence location. The copy is made before
sled open and is never opened. If the platform cannot create and verify it,
startup halts.

Strict Core then opens the active store only through the schema-2 reader in
quarantine startup mode. Sled-internal recovery writes may occur; their
before/after file manifests and logs are recorded. Before chain loading or any
application write, the reader validates mandatory magic, schema, ruleset,
epoch, sentinel, and an allowlist of key namespaces. It then performs full
semantic ancestry/replay validation before readiness.

Missing, mismatched, foreign, or legacy internal keys close the store, preserve
the pre-open evidence copy and post-open file manifest, set readiness false,
and enter the incident runbook. No wording may classify sled-internal recovery
as an application or consensus write. A successful startup retains the sealed
pre-open copy until a later signed stopped-node backup supersedes it under the
approved retention procedure.

## Attempted-downgrade recovery

1. Stop every Core process.
2. Preserve strict root, legacy residue, binaries, environment, and logs as
   hashed evidence.
3. Do not delete the legacy sibling/nested database in place.
4. Verify immutable control artifacts against the signed activation manifest;
   compare stopped database files with the most recent stopped-node evidence
   manifest/backup and perform full semantic preflight.
5. If strict semantic integrity is proved and any file-level differences are
   fully attributable to normal strict operation, copy the verified store into
   a new clean strict root through the migration protocol and activate it with
   a new signed report.
6. If integrity is uncertain, restore the verified strict backup or perform a
   fresh strict sync only after incident authority permits recovery.
7. Retire/quarantine the contaminated root; never resume it directly.

## Required downgrade tests

| ID | Test | Required result |
| --- | --- | --- |
| `DOWN-001` | Launch protocol-4 binary with `<strict-root>` as `VISION_DATA_DIR` | It cannot open strict store; strict-store manifest/hash unchanged; sibling residue detected later. |
| `DOWN-002` | Launch protocol-4 binary with `store-v2.sled` as data root | It creates at most nested legacy residue; strict data keys unchanged; strict startup refuses the root. |
| `DOWN-003` | Present strict schema directly to legacy startup | Numeric sentinel causes startup failure before services/application writes. |
| `DOWN-004` | Strict package receives `VISION_DATA_DIR` only | Startup fails; no fallback. |
| `DOWN-005` | Strict package sees both legacy and strict variables | Startup fails as ambiguous. |
| `DOWN-006` | Strict root has protocol/ruleset/schema mismatch | Startup fails before sled open. |
| `DOWN-007` | Protocol-4 peer connects to protocol-5 strict node and reverse | Both reject before block exchange. |
| `DOWN-008` | Copy strict blocks out of band | Strict validator enforces strict rules; old handshake is irrelevant. |
| `DOWN-009` | Recover from sibling/nested downgrade residue | New clean root reproduces exact prior tip/state; contaminated root remains preserved. |

Repeat `DOWN-001`, `DOWN-002`, `DOWN-006`, and `DOWN-009` with canonical-path
aliases, relative paths, case variants, symlinks, and Windows junction/reparse
fixtures. Every redirection fixture must fail before database open.

Tests must record application-level and byte/file-level changes caused by the
legacy process. The supported safety claim is that legacy path semantics cannot
reach the active strict sled tree. A malicious administrator with arbitrary
filesystem write access can destroy any local database; that threat requires
backup and incident recovery, not a consensus claim.

This design authorizes no package, launcher, schema, protocol, or runtime code.
