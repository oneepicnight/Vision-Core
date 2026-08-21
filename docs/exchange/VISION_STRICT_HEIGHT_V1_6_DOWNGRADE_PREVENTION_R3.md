# Vision-Core v1.6-r3 — Mechanical Downgrade Prevention

- Status: third correction proposed for independent re-review; no implementation authority
- Closes: `SH16-002`
- Also addresses: `SH16-R1-010`
- Corrects: `SH16-R2-013`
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

### Phase 2: sealed pre-open evidence and post-open schema/key checks

After Phase 1 passes, startup must complete the signed evidence-copy contract
before sled open. `STRICT_LAUNCH_MANIFEST.json` freezes:

- evidence policy `vision-strict-startup-evidence-v1`;
- one existing canonical absolute `startup_evidence_root`;
- its final handle-based filesystem/volume identity;
- `minimum_free_bytes_before_copy`, `minimum_reserve_bytes_after_copy`,
  `maximum_retained_attempts`, and `maximum_retained_bytes`;
- the launch ID, node ID, active strict root, and active store ID to which the
  policy applies; and
- the retention period and the authority required for supersession or later
  destruction.

The evidence root must be owner-controlled and dedicated to this launch. Before
creating an attempt, startup resolves the final handle identity of every
existing path component and rejects a root path, filesystem root, home
directory, repository/workspace root, strict root, active store, staging/store
directory, or any path that is an ancestor, descendant, alias, hard-linked
identity, bind mount, symlink, junction, mount redirection, or reparse point of
one of those paths. The evidence root and active strict root must resolve to
distinct physical volume/device identities. Neither the source walk nor the
copy operation follows links or reparses; finding one fails before sled open.

With the node stopped and its exclusive storage lock held, startup enumerates
the complete active store by normalized relative path, size, and SHA-256. Let
`source_bytes` be the exact sum of manifest file sizes. The signed capacity
values are valid only when:

```text
minimum_free_bytes_before_copy >= source_bytes + minimum_reserve_bytes_after_copy
maximum_retained_attempts >= 1
maximum_retained_bytes >= source_bytes
```

Startup also requires actual free bytes to meet
`minimum_free_bytes_before_copy` and refuses a new attempt when its conservative
projected bytes/count would exceed either signed maximum. Integer arithmetic is
checked and overflow fails closed. Startup never deletes evidence to make a
capacity check pass.

Each copy uses a never-reused CSPRNG attempt ID and an exclusively created path:

```text
<startup-evidence-root>/<launch-id>/<node-id>/<attempt-id>/
  ATTEMPT_INCOMPLETE.json
  stopped-store-copy/
  SOURCE_MANIFEST.json
```

`ATTEMPT_INCOMPLETE.json` is canonical, durably flushed before the first copied
byte, and binds the attempt ID, launch/node/store identities, canonical source
and destination paths, both volume identities, capacity observations, source
manifest hash, tool/binary hashes, and start time. The only state progression
is `ABSENT -> INCOMPLETE -> COMPLETE`; an attempt ID is never retried or reused.

After copying, startup re-enumerates source and destination, requires exact
path/size/SHA-256 equality, confirms the source manifest did not change, writes
and flushes `ATTEMPT_COMPLETE.json.tmp`, and atomically renames it to
`ATTEMPT_COMPLETE.json`. Only that complete marker satisfies the gate. The
sealed stopped-store copy is made before sled open and is never opened.

Interruption or any mismatch leaves the attempt `INCOMPLETE`, halts startup
before sled open, and preserves the partial tree and original marker. A later
offline evidence process may append a signed interruption/disposition sidecar,
but may not convert that attempt to `COMPLETE`, reuse its ID, or delete it as
part of startup. A new startup uses a new attempt ID and rechecks the signed
capacity/count limits.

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
pre-open copy until a later signed stopped-node backup explicitly names its
attempt ID, source/store identity, and manifest hash as superseded. Incomplete,
failed, incident-related, and non-superseded attempts are never automatically
deleted. They remain through incident closure and for at least 90 days and two
independently qualified strict releases, whichever is longer. Destruction after
the retention period is a separate owner-authorized, logged offline operation.
If retained evidence reaches a signed count/byte ceiling, startup fails closed
until that separate operation records a valid supersession or expands capacity
through a newly owner-signed launch-manifest amendment.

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
| `DOWN-010` | Run Phase-1 filesystem/control scan | Detect paths, links, control tamper, and `chain.db` without opening sled or claiming internal-key inspection. |
| `DOWN-011` | Run Phase-2 evidence-copy and quarantine-open contract | Require safe distinct paths, signed capacity, a unique complete attempt, exact copy verification, recorded recovery writes, and schema/key validation before chain loading or services. |
| `DOWN-012` | Inject Phase-2 internal mismatch | Close, remain unready, preserve the complete pre-open copy plus post-open evidence, and enter incident handling. |

`DOWN-011` must include canonical-path alias, same-volume, nesting, symlink/
reparse, insufficient-capacity, signed-limit, interrupted-copy, reused-attempt,
missing-complete-marker, source-change, copy-mismatch, and retention-ceiling
subcases. Every failure must occur before sled open except the intentionally
post-open schema/key/recovery-write subcases.

Repeat `DOWN-001`, `DOWN-002`, `DOWN-006`, and `DOWN-009` with canonical-path
aliases, relative paths, case variants, symlinks, and Windows junction/reparse
fixtures. Every redirection fixture must fail before database open.

Tests must record application-level and byte/file-level changes caused by the
legacy process. The supported safety claim is that legacy path semantics cannot
reach the active strict sled tree. A malicious administrator with arbitrary
filesystem write access can destroy any local database; that threat requires
backup and incident recovery, not a consensus claim.

This design authorizes no package, launcher, schema, protocol, or runtime code.
