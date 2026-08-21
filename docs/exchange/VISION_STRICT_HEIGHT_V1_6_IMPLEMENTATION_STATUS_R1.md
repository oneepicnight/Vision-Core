# Vision-Core v1.6 — Authorized Implementation Status R1

- Status: **PARTIAL LOCAL CANDIDATE; NO-GO**
- Date: `2026-08-21`
- Baseline commit: `65978a013ea96d4deaa186fd8f1cceba1adb08d0`
- Governing r5 commit: `412a4f17e2eb6de23505e1bc16c66f986066ea34`
- Governing r5 tree: `b4981205be247e3e8e5c7d918b69693b623bcec7`
- Local branch: `codex/vision-core-strict-height-v1-6-implementation`
- Last source commit before this status record:
  `26ebdb255b81f162e3380d18299d621d0e7c7590`
- Last source tree before this status record:
  `6388ae1be937360d3b4e8c5ee3e0219e785b0391`

## Authority

The owner explicitly authorized implementation plan boundaries 1–13 and
16–18 against the baseline above. Plan boundaries 14–15, covering migration,
remain unauthorized. The authorization expressly excludes merge, release,
deployment, and downstream work.

This record does not expand that authority. It records the safe local boundary
reached before implementation would require byte-level contracts not frozen by
the accepted r5 design.

## Local commits

| Commit | Purpose |
| --- | --- |
| `cbe66b879e12e6253e38b920c1d75d9e31d90970` | Enforce strict parent-relative height in block acceptance, reorganization replay, mining construction, and the protocol-5 identity. |
| `2c047cdf870618b449f6b0217027209afc7eebbc` | Add canonical JSON, domain-separated SHA-256, stable Ed25519 key-ID, detached-signature, strict-identity, and incident-state primitives. |
| `acfb8ba5a75913f76078a9eefc8a21c8d309840f` | Reconstruct persisted canonical ancestry from `meta:tip_hash` parent links with checked height/work validation. |
| `dc9a6d1f7e2789ba6d72f79288b5bd77a2d58bea` | Add independent vectors and focused Windows/Ubuntu CI coverage. |
| `626301f5cb41ac197a51e2629d1632846f2616bb` | Reject above-maximum candidates before unresolved-parent orphan storage. |
| `26ebdb255b81f162e3380d18299d621d0e7c7590` | Defer comparison of tip-height/index metadata until after authenticated ancestry reconstruction. |

No commit was merged, pushed, tagged, released, or deployed.

## Implemented behavior

- Protocol `5`, consensus diagnostic version `4`, ruleset
  `vision-mainnet-consensus-v4-strict-height-v1`, database magic
  `VISION-STRICT-CHAIN`, schema `2`, migration protocol
  `vision-strict-migration-v1`, and maximum height `269107199` are represented
  as exact constants.
- Every known-parent non-genesis candidate reaches a checked
  `parent_height + 1` gate immediately after parent resolution and before
  timestamp, difficulty, PoW, state, cumulative-work, index, or persistence
  work.
- A candidate above the terminal maximum is rejected before orphan storage,
  even when its parent is unresolved.
- Reorganization replay validates parent hashes and strict heights, detects
  cycles, and uses checked cumulative-work arithmetic.
- Mining candidate construction uses the same checked height helper and stops
  at the terminal tip.
- Legacy restart recovery now walks from the stored tip hash through block
  parent links to exact genesis; asserted tip height and height indexes are
  comparison-only metadata.
- Canonical control/signature and incident-state primitives are implemented as
  isolated, tested code. They are deliberately not connected to startup or
  services.

## Stop condition: exact contracts still required

The accepted design fixes the high-level schema, artifacts, states, identities,
and security properties, but it does not freeze enough byte-level detail for a
runtime writer/parser or platform adapter. The approved implementation plan
requires a separately reviewed appendix before a schema-2 writer is created.
The following exact contracts remain required:

1. Schema-2 key namespaces and raw key bytes, value encodings/versioning,
   required-key and allowlist rules, sentinel key/value, tip identity,
   cumulative-work representation, state/snapshot indexes, and internal epoch
   markers.
2. Exact canonical fields, types, signature placement/exclusion rules, and
   registered launch keys for `STRICT_ROOT.json`, `STORE_COMPLETE.json`,
   `ACTIVE.json`, the launch manifest, and incident directives.
3. Reviewed Windows/NTFS and Linux/ext4 adapter identifiers and exact
   primitives for final path/file identity, no-follow traversal, allocation
   accounting, free-space measurement, atomic no-replace/replace rename, file
   flush, and containing-directory durability.

Inventing any of those details in runtime code would create a new persistence,
signature, or platform contract outside the accepted design. Accordingly, the
candidate does not implement the strict-root parser, schema-2 reader/writer,
startup evidence copy, platform durability layer, service/readiness gates, or
signed incident integration.

Because strict startup is not wired, this local binary still follows the
legacy `VISION_DATA_DIR/chain.db` startup path. It must not be run as a strict
node, promoted, or used to open an operator database. Validation opened only
temporary test databases.

## Explicitly excluded

- Migration plan boundaries 14–15, including source acquisition, database
  migration, quarantine, activation, and restore tooling.
- Any private key or signing-device secret.
- Merge, push, tag, release, deployment, Desktop, timelock, Exchange, or other
  downstream work.

## Validation evidence

Toolchain:

- `rustc 1.97.1 (8bab26f4f 2026-07-14)`
- `cargo 1.97.1 (c980f4866 2026-06-30)`
- `git version 2.55.0.windows.2`
- PowerShell `7.6.4`

Completed checks before this record:

- `cargo test --locked -- --test-threads=1` at `dc9a6d1`: 602 passed, 0
  failed, 1 ignored.
- `cargo test --release --locked strict_height -- --test-threads=1` after the
  terminal-orphan correction: 10 passed, 0 failed.
- `cargo test --release --locked above_maximum_unknown_parent_is_rejected_not_stored_as_orphan -- --test-threads=1`:
  1 passed, 0 failed.
- `cargo test --release --locked chain::storage::tests -- --test-threads=1` at
  `26ebdb2`: 11 passed, 0 failed.
- Final `cargo test --locked -- --test-threads=1` at `26ebdb2`: 603 passed, 3
  failed, 1 ignored. The failures were
  `live_sync_from_peer_catches_up_small_gap_after_restart_recovery`,
  `live_sync_tolerates_control_traffic_before_requested_block`, and
  `restart_persistence_restores_chain_state_and_catches_up`.
- Each of those three failed tests passed when immediately reproduced alone
  with the same locked debug profile and one test thread. The first two failed
  during test-chain block setup; the third reported an intermittent VisionX
  PoW-hash mismatch. No strict-height rejection was reported. This remains an
  unresolved validation limitation and prevents implementation approval.
- `cargo fmt --all -- --check`: passed.
- `cargo check --all-targets --locked`: passed at `26ebdb2`.

The test target reports 33 warnings. The all-target check reports 79 warnings,
including existing unused-code warnings and additional unused strict-control
primitives that are intentionally unwired at this safe boundary. No warning was
silenced or used as authority to remove code.

On Windows, repository-wide `git diff --check` encounters existing tracked
evidence paths longer than the default Git path limit. Scoped changed-file
checks with `core.longpaths=true` pass.

## Required next review and owner decision

1. Independently review the six source commits and reproduce the focused and
   full tests without opening any non-temporary database.
2. Confirm primary-gate ordering, orphan behavior, reorganization defense,
   mining terminal behavior, protocol identity, ancestry reconstruction, and
   canonical/signature vectors.
3. Return findings against this exact commit/tree; do not approve deployment or
   migration.
4. Prepare and independently review the three exact contract appendices above.
5. Obtain owner acceptance of those exact appendices and a new bounded
   implementation authorization before wiring startup, schema-2 persistence,
   platform adapters, or service gates.

Until those steps complete, Core implementation acceptance and all downstream
actions remain **NO-GO**.
