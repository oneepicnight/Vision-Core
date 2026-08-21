# Vision-Core v1.6 — Implementation Authority Plan V1

- Record status: **FROZEN AUTHORITY TRANSCRIPTION**
- Planning task turn: `01a025fb-55f4-7dc2-b257-38d8a6614333`
- Planning response item: `item-385`
- Authorization task turn: `01a02610-d769-7dd2-92f9-c369712355d0`
- Authorization item: `item-389`
- Implementation baseline: `65978a013ea96d4deaa186fd8f1cceba1adb08d0`
- Governing r5 design commit: `412a4f17e2eb6de23505e1bc16c66f986066ea34`
- Governing r5 design tree: `b4981205be247e3e8e5c7d918b69693b623bcec7`

## Purpose and provenance

This file preserves the numbered implementation plan that defined the owner's
authorized boundaries. The boundary titles and owner authorization below are
transcribed verbatim from the completed task record identified above. This
record does not broaden that authority and does not claim that every authorized
boundary was implemented.

The read-only planning phase verified that the implementation branch should
start from `65978a0`, retaining the r5 approval and acceptance records, while
the immutable design authority remains `412a4f17...`.

## Frozen implementation outcome

The implementation plan requires:

- `PROTOCOL_VERSION = 5`
- `CONSENSUS_VERSION = 4`
- ruleset `vision-mainnet-consensus-v4-strict-height-v1`
- `MAX_BLOCK_HEIGHT = 269_107_199`
- database schema `2`
- database magic `VISION-STRICT-CHAIN`
- migration protocol `vision-strict-migration-v1`
- strict configuration through `VISION_STRICT_DATA_DIR`
- unchanged genesis
- every non-genesis block exactly `parent.height + 1`, using checked arithmetic
- terminal-height rejection at and beyond the maximum
- protocol-4 peer rejection before block exchange
- no automatic legacy database import or downgrade
- no change to header encoding, hashing, VisionX, difficulty, economics,
  rewards, transaction semantics, or cumulative-work fork choice

The primary height gate belongs in `apply_block` immediately after parent
resolution and before timestamp, difficulty, VisionX, transaction/state work,
or fork-choice eligibility.

## Exact numbered commit boundaries

The following list is verbatim from the approved plan:

1. `test: characterize legacy non-relative height behavior`
2. `build: establish internal library and dedicated tool boundaries`
3. `build: add reviewed direct cryptographic and platform dependencies`
4. `consensus: add pure strict parent-relative height rule and vectors`
5. `consensus: enforce strict height ordering in block acceptance`
6. `consensus: add reorg orphan and sync defense-in-depth checks`
7. `mining: use checked child height and stop at terminal height`
8. `protocol: partition strict epoch at protocol version 5`
9. `strict: add canonical control bytes signatures and identity validation`
10. `strict: validate strict root before any database open`
11. `strict-windows: add evidence capacity identity and durability adapter`
12. `strict-linux: add evidence capacity identity and durability adapter`
13. `storage: add schema-2 quarantine reader and semantic preflight`
14. `migration: add offline staged schema-2 rebuild tool`
15. `storage: add COMPLETE ACTIVE activation and restore handling`
16. `operations: add strict readiness incident state and admin controls`
17. `test: complete adversarial cross-platform qualification`
18. `docs: record implemented behavior and qualification evidence`

The plan states verbatim:

> Commits 14–15 must receive specific migration authorization before work
> begins. Release version changes, tagging, publication, and deployment are not
> part of this sequence.

## Exact owner authorization

The owner authorization is transcribed verbatim:

> I explicitly authorize implementation commits 1–13 and 16–18 from the
> approved Vision-Core v1.6 plan, based on
> 65978a013ea96d4deaa186fd8f1cceba1adb08d0 and governed by r5 commit
> 412a4f17e2eb6de23505e1bc16c66f986066ea34. Migration commits 14–15 remain
> unauthorized. Do not merge, release, deploy, or begin downstream work.

## Approved planning decisions

The plan recommended the following six choices, which the owner approved with
the plan:

1. Use an internal, non-public `src/lib.rs` shared by `vision-core`,
   `vision-core-strict-migrate`, and `vision-core-strict-admin`; it is not a
   stable third-party API.
2. Initially support only explicitly qualified Windows/NTFS and Linux/ext4
   adapters; every other filesystem or unrecognized adapter fails closed.
3. Freeze and separately review every schema-2 key namespace, key encoding,
   value encoding, required identity key, sentinel, and allowlist before
   storage implementation.
4. Implement only the strict-height launch/readiness and incident gate required
   by r5, not the entire generic readiness design.
5. Add direct locked dependencies only where required for SHA-256, raw Ed25519
   verification, filesystem identity/allocation queries, and durable
   rename/directory barriers, with dependency and license review isolated.
6. Defer operator and incident public-key registrations, evidence-device
   identities, capacity budgets, four-node cohort, channels, paths, and launch
   window to a later signed launch manifest; never hardcode private or
   launch-specific secrets.

## Planned file scope

| Area | Expected files |
| --- | --- |
| Constants and configuration | `src/config/constants.rs`, `src/config/settings.rs`, `src/config/mod.rs` |
| Strict height rule | New `src/chain/strict_height.rs`; `src/chain/mod.rs` |
| Primary validation | `src/chain/accept.rs` |
| Defense in depth | `src/chain/reorg.rs`, `src/chain/orphan.rs`, `src/p2p/sync.rs` |
| Checked mining height | `src/miner/job.rs`, `src/miner/manager.rs` |
| Protocol partition | `src/p2p/protocol.rs`; audit `connection.rs` and `messages.rs` |
| Strict startup and identity | `src/node/bootstrap.rs`, `src/chain/state.rs`, `src/main.rs`; new `src/strict/identity.rs`, `root.rs`, `control_json.rs` |
| Schema-2 storage | New `src/strict/schema2.rs`, `preflight.rs`; limited integration in `chain/storage.rs`, `snapshots.rs`, and `state_root.rs` |
| Evidence and durability | New `src/strict/evidence.rs` and platform-specific modules |
| Offline migration | New `src/strict/migration.rs` and a dedicated offline executable, subject to separate authorization |
| Readiness and incident controls | `src/node/services.rs`, `readiness.rs`, `recovery.rs`; new `src/strict/launch.rs`, `directive.rs`, `incident.rs` |
| Fail-closed API gates | `src/api/state.rs`, `transactions.rs`, `alpha.rs`, `status.rs`, `routes.rs` |
| Tests | New top-level strict integration tests plus focused tests in touched modules |
| Cross-platform qualification | `.github/workflows/ci.yml` |
| Behavior documentation | `CURRENT_STATUS.md`, ADR 0016, configuration/operator/release documents only after corresponding behavior exists |

The plan classified `src/types/block.rs`, `src/pow/visionx.rs`,
`src/pow/historical_vpow.rs`, `src/pow/difficulty.rs`,
`src/api/read_only.rs`, `src/api/mining.rs`, and existing genesis,
serialization, economics, and reward code as audit-only unless a test exposed a
defect.

## Qualification and review boundaries

The plan requires the accepted 127 named scenarios, the compound `DOWN-011`
subcases, an independent rule implementation, debug and release
extreme-height vectors, rejection-residue checks, restart/reorg/snapshot/state
root/sync/four-node checks, bidirectional protocol partition, fault injection,
Windows and Linux runs with identical fixtures, clean-clone reproduction, and
exact tool/test/warning/hash/platform evidence.

Independent review is divided into four frozen checkpoints:

1. Consensus, mining, and protocol partition.
2. Strict root, canonical controls, platform adapters, and schema-2 reader.
3. Migration, activation, readiness, and incident controls.
4. Final integrated candidate.

Each checkpoint must bind to an exact commit and tree, reproduce ancestry and
raw hashes, use an independent oracle and fault model, confirm protected
behavior is unchanged, verify no source or sealed database was opened, verify
canonical signatures and malformed-input failures, and report all severity
levels. Acceptance requires zero open findings and subsequent owner acceptance.

## Continuing prohibitions

Boundaries 14–15 remain unauthorized. This authority does not permit merge,
push, tag, release, deployment, database migration, Desktop, wallet, timelock,
Exchange, or downstream actions. Passing validation never broadens the scope.
