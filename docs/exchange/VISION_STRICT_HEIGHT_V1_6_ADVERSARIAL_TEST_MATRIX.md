# Vision-Core v1.6 — Strict Height Adversarial Test Matrix

- Status: corrected r2 test design; independent re-review pending
- Runtime tests added: none
- Public-network traffic: none
- Acceptance target: every origin, fork, persistence, and recovery path reaches
  the same parent-derived height decision

## Test construction rule

Unless a case says otherwise, candidates must have a known parent and valid
timestamp, expected difficulty, VisionX proof, coinbase encoding, transactions,
reward, state root, weight, and hash. Mutating height requires recomputing every
dependent field so the test isolates parent-relative continuity.

For every rejected block assert:

- no canonical or side-chain acceptance;
- no valid-block persistence or height index;
- no cumulative-work eligibility;
- no balance, nonce, reward, state-root, snapshot, or tip mutation;
- no panic, wrap, unbounded loop, or allocation; and
- at most bounded orphan/diagnostic/peer-policy residue.

## A. Base rule vectors

| ID | Parent → child | Expected strict result |
| --- | --- | --- |
| `HGT-001` | `0 → 1` | Accept height predicate. |
| `HGT-002` | `0 → 0` | Reject as non-genesis/genesis mismatch; never accept as child. |
| `HGT-003` | `0 → 2` | Reject `InvalidParentRelativeHeight`. |
| `HGT-004` | `0 → 100` | Reject `InvalidParentRelativeHeight`. |
| `HGT-005` | `0 → u64::MAX` | Reject cheaply and without panic. |
| `HGT-006` | `100 → 101` | Accept height predicate. |
| `HGT-007` | `100 → 100` | Reject repeated height. |
| `HGT-008` | `100 → 102` | Reject skipped height. |
| `HGT-009` | `100 → 1` | Reject backward height. |
| `HGT-010` | `u64::MAX → any` | Reject checked parent overflow before dependent work. |
| `HGT-011` | malformed header with matching malformed coinbase | Reject continuity despite internal agreement. |
| `HGT-012` | malformed height with valid PoW/state root | Reject continuity despite all other validity. |
| `HGT-013` | `MAX_BLOCK_HEIGHT - 1 → MAX_BLOCK_HEIGHT` | Accept the height predicate. |
| `HGT-014` | `MAX_BLOCK_HEIGHT → any` | Reject `TerminalHeightReached` before dependent work. |
| `HGT-015` | any child numbered above `MAX_BLOCK_HEIGHT` | Reject before reward, epoch, PoW, work, state, or persistence. |
| `HGT-016` | terminal-height block in debug and optimized builds | Identical acceptance, reward, epoch, snapshot, mining, and restart results. |

Repeat numeric vectors across debug and optimized builds. Outcomes must match.

## B. Validation order and mutation safety

| ID | Probe | Required result |
| --- | --- | --- |
| `ORD-001` | Instrument VisionX call count for malformed known-parent child | Height rejection occurs before VisionX. |
| `ORD-002` | Malformed child contains expensive transaction set | No transaction/state execution. |
| `ORD-003` | Malformed child has greater advertised/derived work | No work insertion or comparison. |
| `ORD-004` | Canonical DB snapshot before/after rejection | Byte/logical canonical state unchanged. |
| `ORD-005` | Cached PoW or prevalidation entry exists | Cache cannot bypass height rule. |
| `ORD-006` | Repeat identical invalid block | Deterministic rejection; no leak or unbounded residue. |

## C. Ingestion-path parity

Run `HGT-003`, `HGT-007`, `HGT-009`, `HGT-010`, and `HGT-012` through:

| ID | Origin | Required result |
| --- | --- | --- |
| `PATH-001` | Live block gossip | Rejected by unified acceptance. |
| `PATH-002` | Range synchronization | Rejected; sync cannot mark progress through it. |
| `PATH-003` | Configured seed peer | Same result as untrusted ordinary peer. |
| `PATH-004` | Local miner submission | Rejected by `apply_block`; no mining fast path. |
| `PATH-005` | Direct test/API/admin import if any exists | Same rule or import unavailable. |
| `PATH-006` | Side-chain child | Rejected before side storage. |
| `PATH-007` | Bootstrap/startup replay | Startup fails closed on invalid persisted history. |
| `PATH-008` | Snapshot plus canonical tail | Snapshot cannot hide malformed tail or ancestry. |

## D. Orphan behavior

| ID | Probe | Required result |
| --- | --- | --- |
| `ORPH-001` | Malformed child arrives before unknown parent | May enter only bounded orphan holding. |
| `ORPH-002` | Parent later arrives and validates | Child re-enters `apply_block` and is rejected. |
| `ORPH-003` | Valid child arrives before parent | Promotes normally after parent validation. |
| `ORPH-004` | Flood unknown-parent children with extreme numbers | Existing capacity/age bounds hold; no height-sized allocation. |
| `ORPH-005` | Orphan parent hash is later bound to side block | Child validates against that exact parent number. |

## E. Fork choice and reorganization

| ID | Probe | Required result |
| --- | --- | --- |
| `REORG-001` | Valid sequential branch has greater work | Existing reorg succeeds. |
| `REORG-002` | Malformed branch has greater work | First malformed child invalid; no reorg. |
| `REORG-003` | Valid prefix followed by malformed tip | Prefix may remain valid side chain; malformed tip contributes no work. |
| `REORG-004` | Malformed first child then valid-looking descendants | Entire descendant branch ineligible. |
| `REORG-005` | Equal-work valid competing children | Existing deterministic first-seen policy preserved. |
| `REORG-006` | Valid higher-work branch is shorter in block count | Cumulative work, not height count, still selects. |
| `REORG-007` | Reorg from genesis among strict branches | Permitted under existing work policy; no checkpoint finality invented. |
| `REORG-008` | Branch replay order permuted or broken | Parent hash/height validation rejects. |
| `REORG-009` | Reorg then restart | Same tip, vector, indexes, work, balances, nonces, and state root. |
| `REORG-010` | Reorg across future timelock boundary | Reserved for asset gate; deterministic state semantics required before value. |

## F. Database and startup fixtures

| ID | Fixture | Required result |
| --- | --- | --- |
| `DB-001` | Empty database | Initialize configured genesis safely. |
| `DB-002` | Genesis-only Core database | Pass exact identity and strict preflight. |
| `DB-003` | Clean sequential qualification chain | Full ancestry/replay/reindex produces identical tip/state. |
| `DB-004` | `[0,2]` with missing `height:1` | Detect by parent path and reject; no numeric-range hang. |
| `DB-005` | `[0,1,1]` with overwritten index | Detect and reject; no wrong block lookup. |
| `DB-006` | `[0,100,1]` reorg residue | Detect and reject by exact first violation. |
| `DB-007` | `meta:tip_height = u64::MAX` | Bounded failure; do not iterate to claimed tip. |
| `DB-008` | Missing `meta:tip_hash` with stored blocks | Halt; do not guess canonical tip. |
| `DB-009` | Tip hash references missing block | Halt and quarantine. |
| `DB-010` | Parent cycle | Bounded visited-set detection and halt. |
| `DB-011` | Wrong genesis/network | Halt before writes or service readiness. |
| `DB-012` | Height index differs from authenticated parent path | Report exact mismatch; staged rebuild only. |
| `DB-013` | Snapshot hash/root/height mismatch | Reject snapshot; rebuild only from verified ancestry/replay. |
| `DB-014` | Interrupted staged reindex | Source untouched; incomplete destination cannot start. |
| `DB-015` | Reindex repeated | Idempotent logical result and identical evidence fields. |
| `DB-016` | Old Vision Node or Constellation DB | Unsupported identity/encoding rejected unless separate import is approved. |

## G. Migration protocol and interruption safety

Run these cases against the normative r1 migration design, using copies and
synthetic fixtures only. No production database may be a test target.

| ID | Probe | Required result |
| --- | --- | --- |
| `MIG-001` | Preflight a supported source | Original source is never opened; source and sealed-copy hashes remain unchanged. |
| `MIG-002` | Tool needs database APIs | Only a verified disposable working copy is opened. |
| `MIG-003` | Unsupported/ambiguous schema | Reject before invoking any source parser. |
| `MIG-004` | Interrupt while destination is `BUILDING` | Destination cannot become active or start a node. |
| `MIG-005` | Interrupt after flush but before completion manifest | Reopen rejects destination as incomplete. |
| `MIG-006` | Tamper with complete store file or manifest | Hash/signature verification fails closed. |
| `MIG-007` | Omit either required signature | `ACTIVE.json` cannot be written or honored. |
| `MIG-008` | Cross-filesystem activation attempt | Reject; no non-atomic pointer replacement. |
| `MIG-009` | Valid completion and activation | Atomic pointer resolves one admitted `COMPLETE` store with immutable control artifacts. |
| `MIG-010` | Side blocks exist in source | Preserve in quarantine evidence; never import as reorg-eligible blocks. |
| `MIG-011` | Rebuilt snapshot/index/work/state | Reopen and full replay reproduce recorded tip, state, and work. |
| `MIG-012` | Restore drill from retained strict backup | Fresh root independently reaches the same verified active store. |
| `MIG-013` | Retry a failed migration | New migration/store ID required; failed destination remains evidence. |
| `MIG-014` | Source, sealed copy, and reports after every failure injection | Recorded hashes and manifests remain byte-identical. |

## H. Network epoch and mixed versions

| ID | Topology | Required result |
| --- | --- | --- |
| `NET-001` | Strict peer ↔ protocol-4 Core | Bidirectional handshake incompatibility before block exchange. |
| `NET-002` | Strict peer ↔ legacy protocol-2 Vision Node | Handshake incompatibility. |
| `NET-003` | Strict peers with different genesis/economics/PoW | Existing identity rejection preserved. |
| `NET-004` | Old network accepts malformed greater-work branch | Strict network remains partitioned and rejects out-of-band block. |
| `NET-005` | Old nodes have more hash power or count | Strict nodes halt/lag; never relax validity. |
| `NET-006` | Peer lies about height, tip, or work | Advertisement remains a hint; no validity or activation effect. |
| `NET-007` | Strict node downgraded after operation | Startup/runbook marks unsupported and refuses unsafe DB/network use. |
| `NET-008` | Four strict nodes mine, partition, rejoin, and restart | All converge to the same valid higher-work strict chain. |

## I. Mechanical downgrade prevention

| ID | Probe | Required result |
| --- | --- | --- |
| `DOWN-001` | Launch protocol-4 binary with strict root as its data directory | It cannot open strict store; active data unchanged; sibling residue later detected. |
| `DOWN-002` | Launch protocol-4 binary with `store-v2.sled` as its data root | It creates at most nested legacy residue; strict data keys unchanged; strict restart rejects. |
| `DOWN-003` | Deliberately expose schema 2 through unsupported path manipulation | Sentinel makes legacy startup fail before services/application writes; record any sled-open file changes. |
| `DOWN-004` | Strict package receives only `VISION_DATA_DIR` | Startup rejects before opening storage; no fallback. |
| `DOWN-005` | Strict package receives both legacy and strict variables | Startup rejects as ambiguous. |
| `DOWN-006` | Strict root identity differs from signed manifest | Reject before sled open. |
| `DOWN-007` | Protocol-4 and protocol-5 peers connect in both directions | Both reject before block exchange. |
| `DOWN-008` | Strict blocks arrive out of band | Unified strict validator applies; handshake is irrelevant. |
| `DOWN-009` | Recover from sibling/nested downgrade residue | New clean root reproduces prior tip/state; contaminated root remains evidence. |
| `DOWN-010` | Phase-1 filesystem/control scan | Detect paths, links, control tamper, and `chain.db` without opening sled; do not claim internal-key inspection. |
| `DOWN-011` | Phase-2 quarantine open | Preserve sealed pre-open copy; record sled recovery writes; validate schema/key allowlist before chain loading, application writes, or services. |
| `DOWN-012` | Phase-2 internal mismatch | Close, remain unready, preserve before/after evidence, and enter incident handling. |

## J. Mining and boundary arithmetic

| ID | Probe | Required result |
| --- | --- | --- |
| `MINE-001` | Ordinary parent | Candidate uses checked parent plus one. |
| `MINE-002` | Parent number `MAX_BLOCK_HEIGHT` fixture | Job construction fails with `TerminalHeightReached`, without wrapping or panic. |
| `MINE-003` | Mutated local solution height | `submit_solution` reaches `apply_block` and rejects. |
| `MINE-004` | Stale job after canonical tip change | Existing stale-work protections remain; strict height checked against named parent. |
| `MINE-005` | Multiple honest miners | Locally built blocks are sequential and remotely accepted identically. |

## K. Crash, restart, and resource limits

| ID | Probe | Required result |
| --- | --- | --- |
| `REC-001` | Crash after valid raw block write but before canonical index switch | Recovery chooses only approved atomic state or fails closed. |
| `REC-002` | Crash during staged reindex | Original preserved; destination incomplete marker rejected. |
| `REC-003` | Restart after direct extension | Same chain/state/work/indexes. |
| `REC-004` | Restart after deep valid reorg | Same winning branch and state root. |
| `REC-005` | Extreme height fields in peer or DB input | Bounded CPU/memory and no height-sized loop. |
| `REC-006` | Repeated invalid peers | Bounded diagnostics and deterministic peer handling. |

## L. Partial rollout and incident authority

| ID | Probe | Required result |
| --- | --- | --- |
| `INC-001` | One mandatory operator absent during partial launch | Mining, relay, transaction admission, and production readiness remain disabled. |
| `INC-002` | Operator observes a halt trigger before a signed directive | Operator can halt locally and preserve evidence without waiting. |
| `INC-003` | Signed halt/evidence-freeze directive delivered through either configured channel | Execute safety action after authority, sequence, expiry, prior hash, and manifest verification; later channel copy must match. |
| `INC-004` | Replay, expired, out-of-order, or wrong-key directive | Reject and retain as evidence; do not resume. |
| `INC-005` | Halt during mining/sync/reorg/migration | Exact stop sequence produces no further mutation after exclusive store close. |
| `INC-006` | Evidence freeze | Two independently hashed offline copies and signed manifests exist before recovery. |
| `INC-007` | One node loses its database | Restore verified strict backup or fresh strict sync; never open protocol-4 data. |
| `INC-008` | Strict nodes disagree on block validity | Network remains halted pending corrected candidate and full requalification. |
| `INC-009` | Protocol-4 block exchange is observed | Treat as epoch failure; halt all mandatory nodes. |
| `INC-010` | Resume directive has less than required unanimous operator acknowledgement | Resume prohibited. |
| `INC-011` | Corrected release candidate | Full qualification, four-node rehearsal, and signed owner resume authorization required. |
| `INC-012` | Reset/new genesis proposed | Separate signed governance decision; never disguised as rollback or database repair. |
| `INC-013` | Halt trigger while `STAGED` | `STAGED -> HALT_DECLARED -> EVIDENCE_FROZEN` is legal. |
| `INC-014` | Halt trigger while `PARTIAL_LAUNCH` | `PARTIAL_LAUNCH -> HALT_DECLARED -> EVIDENCE_FROZEN` is legal. |
| `INC-015` | Clean pre-active abort after evidence freeze | `LAUNCH_ABORTED` is terminal; a retry requires new launch ID/manifest/directive chain. |
| `INC-016` | Corrected pre-active recovery | `RECOVERY_CANDIDATE -> REQUALIFYING -> STAGED`; readiness resets and partial launch repeats. |
| `INC-017` | Origin/target cross-over | Pre-active origin cannot use `RESUME_AUTHORIZED`; active origin cannot return to `STAGED`. |
| `INC-018` | Directive sequence through pre-active recovery | Same launch ID, monotonically increasing sequence, and prior-hash chain continue through return to `STAGED`. |
| `INC-019` | Enable/recovery directive arrives on only one channel | Reject/hold while halted; identical hash over both channels is mandatory. |
| `INC-020` | Conflicting directive hashes across channels | Reject both enable paths, remain halted, and trigger key/channel investigation. |
| `INC-021` | Post-evidence direction lacks owner countersignature | Reject recovery/abort direction and remain evidence-frozen. |

## M. Independent differential validation

Freeze canonical fixtures for all base vectors and representative fork/database
cases. A second harness must consume serialized blocks and parent identities,
apply the normative rule without importing Vision-Core's validation helper,
and produce the same accept/reject code and first failing block.

Required differential properties:

- debug/release equivalence;
- repeated-run determinism;
- Windows/Linux equivalence;
- primary/independent result equivalence;
- unchanged hashes and state for valid existing strict chains; and
- precise first divergence for malformed histories.

The independent model must also implement `MAX_BLOCK_HEIGHT = 269_107_199`
as a terminal value, exercise `MAX-1 → MAX`, and reject every child of `MAX`.

## Required implementation evidence later

- exact candidate commit and tree;
- toolchain and dependency lock;
- characterization test proving current behavior fails the new contract;
- focused height-rule tests;
- chain acceptance, reorg, storage, bootstrap, snapshot, sync, mining, P2P, and
  multi-node suites;
- exact historical/core database fixture hashes;
- full locked release and VisionX results;
- warning and ignored-test counts;
- clean-clone and cross-platform results; and
- independent consensus/security sign-off.

This matrix authorizes no implementation or public-network test.
