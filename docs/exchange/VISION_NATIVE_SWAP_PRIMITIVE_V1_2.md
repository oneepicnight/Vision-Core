# Vision Exchange v1.2 - Native VIS Settlement Primitive Specification

- Status: Draft v0.1; documentation and vector design only
- Date: 2026-08-14, America/New_York
- Proposed module: `swap`
- Proposed methods: `lock`, `claim`, `refund`
- Consensus implementation authority: none
- Production recommendation: **NO-GO**

## 1. Purpose and boundary

This specification defines what Vision consensus would need to know about one
conditional VIS commitment. It does not authorize a source change, transaction
submission route, wallet command, protocol version, activation height,
persistence migration, fee schedule, or public-network test.

The intended primitive has exactly two financial outcomes:

1. before the refund boundary, knowledge of the exact secret causes the full
   principal to be credited to the fixed beneficiary; or
2. at or after the refund boundary, the full principal is returned to the
   original owner.

A transaction submitter may relay either outcome but cannot select or redirect
the principal destination. Vision Desktop, an exchange server, a miner, and a
relayer receive no third path and no custody key.

This is consensus-sensitive across transaction validation, deterministic
execution, state-root inputs, block construction and acceptance, reorganization,
snapshots, restart, persistence compatibility, P2P compatibility, and upgrade
activation. The only authorized work in v1.2 is specification, vectors, models,
and adversarial review.

## 2. Repository-supported baseline

At commit `5eff8135af098ddb7d77bc3fcb1f3d006088c01f`:

- `Tx` is a bincode-serialized envelope containing sender nonce, Ed25519
  public key, module, method, argument bytes, tip, fee limit, and signature;
- signatures cover the bincode envelope with `sig` cleared;
- `canonical_tx_id` is BLAKE3 of that unsigned envelope;
- only `cash::transfer` is accepted for non-coinbase execution;
- temporary execution and the state root contain balances and nonces only;
- mempool replacement is same-sender/same-nonce with a strictly higher tip;
- blocks execute transactions sequentially against temporary state, then
  compare the computed state root;
- reorganization reconstructs balances and nonces by replay;
- snapshots persist balances and nonces; and
- chain selection admits a strictly higher-work valid branch at any depth.

The proposal keeps the outer `Tx` shape and signature rule unchanged. It adds
fixed binary argument encodings and a consensus-committed active-lock map.
That still changes transaction validity, state, roots, snapshots, replay, and
compatibility and therefore requires a coordinated consensus upgrade.

### Height-continuity precondition

The source audit did not find an explicit check in `chain::accept::apply_block`
that a non-genesis block number equals its parent number plus one. The current
path checks parent identity, timestamp, difficulty, proof, coinbase-encoded
height, transactions, and state root, but a parent-height continuity assertion
was not visible.

**BLOCKER VIS-HEIGHT-01:** independent consensus characterization must prove
that arbitrary header heights are rejected before any height-based lock can be
implemented. If the check is genuinely absent, it is a pre-existing
consensus-security issue requiring a separate fix, regression, authorization,
and release process. v1.2 does not modify it or assume it away.

## 3. Goals

The primitive must provide:

- owner-authorized removal of an exact VIS amount from liquid balance;
- a beneficiary and refund owner fixed when the lock is created;
- a 32-byte SHA-256 condition interoperable with the Bitcoin HTLC;
- one unique consensus lock identifier;
- mutually exclusive height-based claim and refund windows;
- permissionless submission with fixed destinations;
- no protocol or operator key;
- replay and duplicate-spend rejection;
- deterministic temporary-state execution with no partial mutation;
- state-root, snapshot, restart, and reorg reconstruction;
- independent wallet recovery from signed artifacts and canonical blocks; and
- explicit upgrade, migration, and downgrade boundaries.

## 4. Non-goals

v1.2 does not define:

- protocol revenue or an exchange fee;
- partial claims, partial refunds, top-ups, extensions, cancellation, or
  beneficiary changes;
- fiat settlement, custody, arbitration, oracle outcomes, or administrator
  recovery;
- Bitcoin light-client verification inside Vision;
- Desktop background-agent authority;
- a production numeric timeout or confirmation policy;
- smart-contract bytecode or a general scripting engine; or
- implementation or activation.

Each lock is single-use, indivisible, and denominated only in raw VIS units.

## 5. Roles and authority

For the VIS/BTC sell flow:

| Role | Meaning | Authority |
| --- | --- | --- |
| Owner | Bob, who commits VIS | signs `swap::lock`; receives the fixed refund |
| Beneficiary | Alice, the BTC seller | receives the fixed claim payout |
| Secret owner | Alice | generates unique `S`; reveals it only after dual commitment |
| Submitter | Alice or any relayer | signs and pays the chain fee for claim/refund submission |
| Vision service | discovery or relay only | no principal key, secret, destination, or veto authority |

Claim and refund submission are permissionless triggers. Authorization to move
the principal comes from the already committed lock rule:

- a valid preimage before the boundary authorizes credit only to the recorded
  beneficiary; and
- reaching the refund boundary authorizes credit only to the recorded owner.

The submitter signature authorizes only its own nonce and chain fee. It never
authorizes a principal destination.

## 6. Consensus state

The proposed execution state adds:

```text
active_swap_locks: BTreeMap<LockId32, SwapLockV1>
```

`SwapLockV1` contains:

| Field | Width | Rule |
| --- | ---: | --- |
| `version` | 1 byte | exactly `0x01` |
| `swap_context` | 32 bytes | opaque order/reservation binding; not a consensus ID |
| `owner` | 32 bytes | decoded Ed25519 sender key of the lock transaction |
| `beneficiary` | 32 bytes | fixed claim destination |
| `amount` | 16 bytes | unsigned little-endian raw VIS; greater than zero |
| `hash_algorithm` | 1 byte | exactly `0x01` for SHA-256 |
| `hashlock` | 32 bytes | `SHA256(S)` for exactly 32 secret bytes |
| `refund_height` | 8 bytes | unsigned little-endian absolute Vision height |
| `created_height` | 8 bytes | containing canonical block height |

Only active principal commitments remain in this map. A successful claim or
refund removes the record and credits the fixed destination in the same
temporary-state transition.

No terminal tombstone is needed for replay protection because `lock_id`
commits the owner and the owner nonce. Re-executing the original lock after its
terminal spend fails the ordinary stale-nonce rule. A reorganization that
rolls back the lock also rolls back that nonce; re-admission is then correct.
Canonical block history remains the terminal receipt.

## 7. Chain binding and identifiers

### 7.1 Chain domain

Swap arguments carry the existing 32-byte P2P chain identity:

```text
chain_domain =
  BLAKE3(ASCII_lowercase_hex(GENESIS_HASH) || ASCII(NETWORK_ID))
```

For the current mainnet constants this uses the 64 ASCII bytes of
`d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13`
followed immediately by the seven ASCII bytes of `mainnet`. Consensus rejects
swap arguments whose chain domain differs from the local locked identity.

### 7.2 Lock identifier

```text
lock_id =
  BLAKE3(
    ASCII(`Vision Swap Lock ID v1`) || 0x00 ||
    chain_domain[32] ||
    owner_pubkey[32] ||
    owner_nonce_le[8] ||
    canonical_lock_args_v1[154]
  )
```

The lock identifier deliberately excludes signature, `tip`, and
`fee_limit`. A same-intent fee replacement therefore retains the same
`lock_id`. A replacement that changes the lock arguments produces a different
identifier and remains provisional until mined.

`swap_context` binds the exchange order and reservation at the adapter layer.
It is visible, may be repeated by a malicious user, and is not used as the
consensus primary key. The full `lock_id` is the only spend reference.

### 7.3 Hash condition

`hash_algorithm = 0x01` means:

```text
secret length = exactly 32 bytes
hashlock = SHA256(secret)
```

The hash itself is intentionally identical to Bitcoin `OP_SHA256` so one
secret can connect both chains. Domain separation is instead supplied by
unique random secret generation, the chain-bound lock identifier, transaction
method names, and signed order/reservation domains. Wallets must never reuse a
secret across locks. Future hash algorithms require a new recognized version;
unknown values fail closed.

## 8. Exact argument encodings

All integers are unsigned little-endian. All public keys and hashes are raw
bytes, not hex text. Decoders require the exact length, reject trailing bytes,
and never accept alternate or normalized encodings.

### 8.1 `swap::lock` - 154 bytes

| Offset | Length | Field |
| ---: | ---: | --- |
| 0 | 1 | version `0x01` |
| 1 | 32 | chain domain |
| 33 | 32 | swap context |
| 65 | 32 | beneficiary Ed25519 key |
| 97 | 16 | amount |
| 113 | 1 | hash algorithm `0x01` |
| 114 | 32 | hashlock |
| 146 | 8 | refund height |

### 8.2 `swap::claim` - 97 bytes

| Offset | Length | Field |
| ---: | ---: | --- |
| 0 | 1 | version `0x01` |
| 1 | 32 | chain domain |
| 33 | 32 | lock ID |
| 65 | 32 | secret |

The beneficiary is absent because consensus reads it from the active lock.

### 8.3 `swap::refund` - 65 bytes

| Offset | Length | Field |
| ---: | ---: | --- |
| 0 | 1 | version `0x01` |
| 1 | 32 | chain domain |
| 33 | 32 | lock ID |

The owner is absent because consensus reads it from the active lock.

## 9. Consensus state machine

The consensus object has three derived states:

| State | Predicate | Next state |
| --- | --- | --- |
| `ABSENT` | no active record for `lock_id` | `ACTIVE` only through its unique owner/nonce lock |
| `ACTIVE` | record exists and principal is excluded from liquid balances | `CLAIMED` or `REFUNDED` |
| `CLAIMED` | historical claim removed record and credited beneficiary | terminal in that canonical history |
| `REFUNDED` | historical refund removed record and credited owner | terminal in that canonical history |

`CLAIMED` and `REFUNDED` are historical projections, not retained active
state. Reorganization may return either projection to `ACTIVE` or `ABSENT`.

### Height semantics

Let `h` be the containing block height, `h_created` the creation height, and
`T_vis` the recorded refund height.

- lock is valid only when `T_vis >= h + 2`;
- claim is valid only when `h_created < h < T_vis`;
- refund is valid only when `h >= T_vis`.

Therefore:

- a lock cannot be claimed in its own block;
- claim one block before timeout, at `T_vis - 1`, is valid;
- claim exactly at `T_vis` is invalid;
- refund exactly at `T_vis` is valid; and
- claim and refund are never both valid at one block height.

The height is the validated containing header number, never API time, mempool
arrival time, transaction timestamp, or local wall clock. This rule depends on
resolution of **VIS-HEIGHT-01**.

## 10. Transaction execution

Every method first applies common envelope checks:

1. serialized transaction size;
2. recognized module and method;
3. non-empty, canonical lowercase-hex sender key;
4. valid Ed25519 signature over the existing unsigned envelope;
5. exact sender nonce;
6. fee authorization and sufficient liquid sender balance;
7. exact argument length, version, chain domain, and field validity; and
8. checked arithmetic on temporary state.

Rejection leaves balances, nonces, and active locks unchanged.

### 10.1 Lock

At block height `h`, `swap::lock`:

1. decodes the 154 bytes exactly;
2. requires nonzero amount; the fixed-width beneficiary may equal the owner;
3. requires hash algorithm `0x01`;
4. requires `refund_height >= h + 2` without overflow;
5. derives `lock_id` from owner, nonce, and canonical args;
6. requires that `lock_id` is absent;
7. requires owner liquid balance at least `amount + charged_fee`;
8. debits that total, advances the owner nonce, and inserts the active record;
9. does not credit a fee or principal recipient through the lock operation.

The transaction is the owner's authorization. An exchange order, reservation,
Desktop prompt, or discovery acknowledgement cannot create consensus state.

### 10.2 Claim

At block height `h`, `swap::claim`:

1. decodes chain domain, `lock_id`, and exact 32-byte secret;
2. requires the active record exists;
3. requires `created_height < h < refund_height`;
4. requires `SHA256(secret) == hashlock` using constant-time byte comparison;
5. charges the submitter fee and advances only the submitter nonce;
6. removes the active record and credits the full principal to the recorded
   beneficiary in one temporary-state transition.

The submitter cannot provide a beneficiary field. A correct secret with a
different desired beneficiary has no encoding and cannot redirect funds.

### 10.3 Refund

At block height `h`, `swap::refund`:

1. decodes chain domain and `lock_id`;
2. requires the active record exists;
3. requires `h >= refund_height`;
4. charges the submitter fee and advances only the submitter nonce;
5. removes the active record and credits the full principal to the recorded
   owner in one temporary-state transition.

The submitter need not be the owner. Permissionless triggering is safe because
the destination and amount cannot change.

## 11. Invariants

1. Liquid VIS plus active locked principal changes only by existing issuance
   and the separately charged transaction fee.
2. One lock principal is credited at most once in a canonical history.
3. Claim and refund are mutually exclusive at every height.
4. Neither submitter, miner, relayer, Desktop, nor Vision service can redirect
   principal.
5. Claim always credits the recorded beneficiary in full.
6. Refund always credits the recorded owner in full.
7. Lock creation is authorized by the owner's existing Ed25519 signature and
   exact nonce.
8. Claim authority is the exact secret plus the precommitted destination.
9. Refund authority is the consensus height plus the precommitted destination.
10. A replayed terminal spend fails because the active record is absent.
11. A claim for one lock cannot spend another lock even when secrets collide.
12. Unknown versions, algorithms, lengths, or chain domains fail closed.
13. Transaction-order failure never partially mutates committed state.
14. Replaying the same canonical history produces identical locks, balances,
    nonces, and state root.
15. No operator-controlled key or recovery branch exists.

## 12. Fee interaction

Protocol economics are intentionally absent:

- v1.2 defines no Vision Exchange fee;
- the locked principal is never reduced by lock, claim, or refund submission
  fees;
- lock fees are paid from the owner's liquid balance;
- claim and refund fees are paid from the submitter's liquid balance; and
- `tip` and `fee_limit` authorize only the ordinary chain fee.

This lets an independent relayer pay to deliver a fixed payout without gaining
authority over it. It also prevents a relayer from draining principal through a
large tip.

The current Core execution deducts `CASH_TRANSFER_BASE_FEE + tip` but does not
currently distribute that charged fee through `apply_coinbase_reward`.
Therefore the exact base fees, miner/burn accounting, and minimum fee limits
for swap methods are **Owner Decision Required** and block implementation.
The settled specification requirement is only that fee arithmetic is separate,
checked, deterministic, and never taken from principal.

## 13. Mempool policy

Mempool state is advisory and re-evaluated after every canonical tip change.
Let `h_next = canonical_tip_height + 1`.

- lock admission applies ordinary signature, nonce, balance, and exact-args
  checks, and requires `refund_height >= h_next + 2`;
- claim admission requires the lock visible in canonical state and
  `created_height < h_next < refund_height`;
- refund admission requires the lock visible and `h_next >= refund_height`;
- future refunds are rejected as not yet eligible rather than parked;
- claims that age to `h_next >= refund_height` are evicted;
- only one pending claim-or-refund spend per `lock_id` is retained;
- a higher-tip valid spend may replace a lower-tip pending spend for that
  `lock_id`, even when the submitters differ;
- same-sender/same-nonce replacement remains separately enforced; and
- all entries are revalidated after reorg, confirmation, or nonce change.

Consensus does not rely on the single-pending-spend policy. A malicious miner
can include arbitrary candidates, and block validation must independently
enforce the active-lock transition.

## 14. Block ordering and conflict rules

Transactions execute sequentially against temporary state.

- lock then claim in the same block: claim invalid because
  `created_height == h`;
- two locks with identical derived `lock_id`: impossible for two valid
  owner/nonces; the second otherwise finds an existing record;
- two claims: the first removes the lock and the second makes the entire block
  invalid;
- two refunds: same result;
- claim then refund or refund then claim: the first valid spend removes the
  record; however only claim is height-valid below `T_vis` and only refund is
  height-valid at or above `T_vis`;
- wrong-secret claim before a valid claim: wrong-secret transaction makes the
  block invalid rather than consuming the lock; and
- an unrelated transaction ordering cannot change beneficiary, owner,
  hashlock, amount, or boundary.

A miner may censor transactions or choose among valid fee-paying relayers. It
cannot use ordering to make claim and refund simultaneously valid or redirect
principal.

## 15. Reorganization behavior

The active-lock map participates in the same temporary-state replay as balances
and nonces.

| Orphaned event | Canonical result after replay |
| --- | --- |
| lock | principal returns to liquid owner balance and owner nonce rewinds |
| claim | beneficiary credit and submitter fee/nonce rewind; lock becomes active |
| refund | owner refund credit and submitter fee/nonce rewind; lock becomes active |
| blocks crossing timeout | eligibility is recomputed from new canonical height |

Displaced lock/claim/refund transactions may be re-admitted only after full
state-aware validation against the new tip. A reorg may make a formerly valid
claim too late or a refund too early.

Secret knowledge is not reversible. If `S` appeared in a mempool, orphaned
block, log, or replaced transaction, observers treat it as public forever.
This difference between reversible chain state and monotonic information is a
cross-chain risk, not a reducer bug.

No confirmation count is deterministic finality. Wallet and exchange states
must retain correction history and may regress from settled or refunded
evidence.

## 16. State-root version 2

Post-activation state roots must commit active locks. The proposed canonical
vector is:

```text
magic                         6 bytes  ASCII VSTATE
state_root_version            4 bytes  little-endian 2
balances section              unchanged v1 encoding
nonces section                unchanged v1 encoding
active_lock_count             8 bytes  little-endian
active locks                  sorted by raw lock_id bytes
```

Each active-lock entry is exactly 194 bytes:

| Field | Bytes |
| --- | ---: |
| lock ID | 32 |
| record version | 1 |
| swap context | 32 |
| owner | 32 |
| beneficiary | 32 |
| amount little-endian | 16 |
| hash algorithm | 1 |
| hashlock | 32 |
| refund height little-endian | 8 |
| created height little-endian | 8 |

Zero balances and zero nonces retain current normalization behavior. Active
locks are never zero-value and are not normalized away.

Historical blocks before activation continue to use state-root version 1.
The first activated block computes version 2 over existing balances/nonces and
an initially empty active-lock map, then applies activated transactions in
block order. A vector must lock the exact activation transition.

## 17. Persistence, snapshots, and pruning

New snapshots require:

```text
snap:swap_locks:{height}
  -> bincode(BTreeMap<[u8; 32], SwapLockV1>)
```

Snapshot metadata must identify schema/state-root version. Restore verifies:

1. canonical block hash at the snapshot height;
2. supported snapshot schema;
3. canonical account-key encodings;
4. every lock field and derived lock ID;
5. no zero amount, unsupported hash algorithm, or impossible height relation;
6. recomputed versioned state root equals both stored metadata and the
   canonical block root.

A pre-activation snapshot may restore balances/nonces under version 1 and then
replay blocks across activation. A post-activation snapshot without active-lock
state is invalid. An old binary must fail closed on a post-activation database
rather than silently dropping locks.

Terminal locks are pruned from active consensus state immediately when claimed
or refunded. Replay protection remains supplied by the owner nonce and derived
lock ID. Blocks remain the durable terminal history. Optional wallet indexes
may be rebuilt and are not state-root inputs.

The repository currently has no general database schema migration or downgrade
framework. Exact key versioning, old-database fixtures, rollback procedure, and
operator migration are **Owner Decision Required**.

## 18. Wallet discovery and recovery

A restored wallet needs only standard key recovery plus its exchange backup:

- owner and beneficiary keys;
- signed order and reservation;
- lock arguments and expected lock ID;
- secret `S` when the wallet generated it;
- Bitcoin claim/refund artifacts; and
- last scanned heights as disposable acceleration data.

An independent full scan can:

1. find `swap::lock` transactions whose owner or beneficiary matches the
   wallet;
2. derive and verify each lock ID;
3. find canonical claim/refund transactions referencing those IDs;
4. query the current active-lock state;
5. reconstruct outcome and eligibility without the discovery server.

A read-only Core query or rebuildable index may improve performance, but neither
becomes ownership authority. Wallet disappearance after locking does not alter
claim/refund rights. A new computer can reconstruct state from chain history
and portable artifacts.

Secrets must remain encrypted under wallet custody until reveal. Logs,
telemetry, discovery payloads, crash reports, and support bundles exclude
unrevealed secrets and raw private keys.

## 19. Privacy

The primitive is not private. Public fields reveal:

- owner and beneficiary keys;
- exact amount;
- hashlock;
- creation and refund heights;
- swap context;
- claim secret after settlement; and
- timing links to the Bitcoin HTLC.

Wallets should rotate exchange keys, use a random per-swap context derived from
signed artifacts, never reuse secrets, avoid PII, and disclose cross-chain
linkability. Hiding these fields requires a different cryptographic protocol
and is outside v1.2.

## 20. Consensus upgrade strategy

The candidate requires a coordinated hard fork:

1. choose an explicit activation height per network;
2. before activation, reject all `swap::*` methods and compute state-root v1;
3. at activation, enable fixed v1 argument decoders and state-root v2;
4. bump consensus/protocol compatibility so old peers do not form a silently
   incompatible network;
5. preserve all pre-activation block and transaction bytes;
6. allow pre-activation snapshots only with deterministic replay across the
   boundary;
7. require post-activation snapshots to contain active locks;
8. make downgrade over post-activation history fail visibly;
9. rehearse on a new isolated devnet and then testnet before any mainnet
   proposal; and
10. publish operator stop, upgrade, backup, restore, and rollback limitations.

The repository does not currently establish general activation governance,
schema migration, or downgrade policy. Activation height, signaling/governance,
protocol version, database schema version, and emergency rollback are all
**Owner Decision Required**. No implementation begins until those decisions
and an accepted superseding ADR exist.

## 21. Required adversarial answers

| Case | Unambiguous consensus answer |
| --- | --- |
| claim one block before timeout | valid when `h = T_vis - 1` and all other checks pass |
| claim exactly at timeout | invalid because claim requires `h < T_vis` |
| refund exactly at timeout | valid because refund requires `h >= T_vis` |
| claim and refund competing in mempool | policy retains only the currently height-eligible spend; consensus eligibility is disjoint |
| two claims | a block containing both is invalid because the second finds no active lock |
| wrong secret | reject without mutation |
| correct secret, wrong beneficiary | no beneficiary field exists; recorded beneficiary receives full principal |
| replayed claim on another lock | fails because claim commits one exact lock ID |
| same secret used by another lock | attacker may claim that other lock after disclosure; wallets must prohibit secret reuse |
| reorg after claim | beneficiary credit rewinds, lock restores, secret remains public |
| reorg after refund | owner credit rewinds and lock restores |
| wallet disappears after locking | rights remain; beneficiary/relayer can claim or any relayer can refund after timeout |
| wallet restored elsewhere | scan canonical blocks and active locks; verify portable artifacts |
| malicious miner changes ordering | cannot change fixed destinations or height predicates; an invalid conflict invalidates the block |
| miner censors claim through timeout | refund becomes valid; censorship remains a liveness risk |
| relayer submits claim | relayer pays its fee; beneficiary receives full principal |
| relayer submits refund | relayer pays its fee; owner receives full principal |
| duplicate lock transaction | stale/duplicate nonce or canonical transaction identity rejects it |
| fee replacement changes only tip | lock ID remains stable until one replacement is mined |
| fee replacement changes args | expected lock ID changes; observer treats it as a different provisional intent |
| unsupported version or algorithm | reject before state lookup or mutation |
| wrong Vision network | chain-domain mismatch rejects it |
| arithmetic overflow | reject before mutation |
| state-root omits active lock | block state-root mismatch |
| snapshot omits active lock | restore fails state-root verification |

## 22. Security review gates

Before implementation authorization:

1. independently confirm or resolve **VIS-HEIGHT-01**;
2. freeze byte-level argument, lock-ID, state-vector, and transition vectors;
3. model all state transitions and malicious block orderings;
4. prove conservation and mutual exclusion;
5. specify fee constants and accounting without protocol revenue;
6. specify activation, P2P compatibility, migration, and downgrade;
7. validate bounded state and resource behavior under lock spam;
8. review secret generation, storage, reveal, and log exclusion;
9. prove restart, snapshot, deep-reorg, and requeue behavior; and
10. complete independent consensus, cryptographic, wallet, and economic review.

Required eventual implementation evidence includes focused method tests, exact
vectors, full release validation, VisionX, persistence, restart, reorganization,
snapshot/state-root, historical compatibility, multi-node, clean-database,
old-database, and clean-clone gates.

## 23. v1.2 decision

| Workstream | Decision |
| --- | --- |
| Native VIS lock/claim/refund specification | **GO** |
| Fixed-destination permissionless trigger model | **GO for review** |
| Byte encoding and state-root v2 candidate | **GO for vectors** |
| Exact fee constants/accounting | **UNRESOLVED** |
| Height-continuity prerequisite | **BLOCKED pending independent characterization** |
| Activation and database migration | **OWNER DECISION REQUIRED** |
| Cross-chain timeout safety | **UNPROVEN** |
| Consensus or wallet implementation | **NO-GO** |
| Production exchange | **NO-GO** |

The primitive is architecturally plausible and preserves non-custody. That is
not yet proof that it can be activated safely or that VIS/BTC settlement is
atomic under independent proof-of-work reorganizations and timing variance.
