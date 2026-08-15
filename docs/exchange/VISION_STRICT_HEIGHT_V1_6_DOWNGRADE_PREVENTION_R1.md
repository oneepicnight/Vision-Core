# Vision-Core v1.6-r1 — Mechanical Downgrade Prevention

- Status: corrected design for independent re-review; no implementation authority
- Closes: `SH16-002`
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

## Downgrade-attempt detection

Strict startup performs a manifest walk before opening sled. It fails with
`DowngradeResidueDetected` when it finds:

- `<strict-root>/chain.db`;
- any nested `chain.db` beneath a strict store;
- legacy tip/index keys outside the schema-2 sentinel contract;
- a changed immutable control artifact or unexpected top-level/control path not
  committed by the active-store control manifests;
- a symlink, junction, mount redirection, or other reparse point in the strict
  root or active-store path;
- a ruleset/schema/protocol mismatch; or
- evidence that a store was copied or renamed outside the activation protocol.

On detection it sets readiness false, does not mine, sync, relay, expose
mutating APIs, or open the active store, and directs the operator to the
incident runbook.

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
