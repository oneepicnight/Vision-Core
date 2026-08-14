# Vision Exchange v1 Engineering Specification

- Status: Draft v0.3; v1.2 native-VIS refinement; non-authoritative
- Scope: protocol model, signed artifacts, observation, recovery, and adapter
  boundaries
- First proof pair: VIS/BTC
- Implementation authority: none

## 1. Purpose and safety boundary

This specification translates the Vision Exchange product thesis into
reviewable engineering contracts. It does not change Vision-Core consensus,
serialization, state, persistence, economics, P2P protocol, or HTTP APIs. It
does not expose Vision Desktop wallet authority.

The exchange is an application and protocol consumer. Vision-Core remains the
authority for VIS state, Bitcoin nodes remain the authority for BTC state, and
an order book or indexer is never an ownership or settlement authority.

The v1.2 native consensus candidate and exact review vectors are specified in
[Vision Native Swap Primitive v1.2](VISION_NATIVE_SWAP_PRIMITIVE_V1_2.md) and
[Vision Native Swap v1.2 Test Vectors](VISION_NATIVE_SWAP_V1_2_TEST_VECTORS.md).
The cross-chain deadline assumptions are isolated in
[VIS/BTC Timeout Algebra v1.2](VIS_BTC_TIMEOUT_ALGEBRA_V1_2.md). These documents
do not authorize implementation. In particular, `VIS-HEIGHT-01`, fee
accounting, activation/migration, and cross-chain atomicity remain open gates.

### Required properties

1. **Non-custodial:** no Vision-operated component has unilateral spend
   authority over either principal.
2. **Honest funding state:** no order may be described as funded until the
   exact seller commitment is verified from canonical chain evidence. In the
   reserved-buyer BTC profile, `OPEN` is a signed advertisement and the buyer
   cannot commit VIS until the order reaches `FUNDED`.
3. **Authorization separation:** the seller signs the order; the buyer signs a
   reservation and the counter-asset commitment. Neither action implies the
   other.
4. **Offline tolerance:** after both assets are committed, fixed settlement or
   refund artifacts can be relayed without either UI holding a live session.
5. **Deterministic recovery:** every commitment has a bounded recovery branch
   whose destination and earliest execution point are fixed before commitment.
6. **Transparent fee:** protocol fee asset, amount, recipient policy, and
   successful-settlement condition are signed and displayed before either
   party commits.
7. **No false finality:** chain confidence is evidence, not irreversibility.

### Non-goals for v1 design

- fiat payments, chargebacks, or custodial balances;
- partial fills or one order funding multiple fills;
- leverage, margin, lending, or pooled liquidity;
- cross-chain light-client consensus inside Vision-Core;
- hidden or operator-adjustable fees;
- order matching as a consensus function; or
- production activation before independent cryptographic review.

Each v1 order is single-fill and single-use.

## 2. Components and trust boundaries

| Component | May do | Must not do |
| --- | --- | --- |
| Wallet custody backend | hold user keys, display exact intent through trusted confirmation, sign approved artifacts | expose secrets to React, auto-sign, retry with changed terms |
| Order builder | canonically encode terms and obtain explicit seller/buyer signatures | claim an order is funded |
| Discovery/index service | distribute signed artifacts and suppress known cancelled/expired entries | rewrite terms, decide ownership, be the only state source |
| Settlement observer | query independently configured full nodes, reduce canonical evidence into state | trust explorer summaries as proof |
| Settlement adapter | derive expected commitments, validate evidence, create unsigned plans, decode events | hold keys, sign, silently broadcast, redefine chain finality |
| Broadcaster/relayer | submit immutable signed artifacts and retry the identical bytes idempotently | choose destinations, amounts, fees, secrets, or replacement terms |
| Vision-Core / Bitcoin node | validate and expose their own canonical chain state | trust the exchange database |

A hosted discovery or relayer service may improve availability, but all signed
artifacts and chain evidence must remain portable to an independent client.

## 3. Signed artifact model

The protocol uses three separately authorized artifacts:

1. `OrderBodyV1` and `SellerOrderSignatureV1`;
2. `BuyerReservationV1` and `BuyerReservationSignatureV1`; and
3. chain-native commitment transactions plus observation evidence.

Discovery metadata, UI labels, exchange rates, fiat estimates, and mutable
confirmation counts are not part of the signed order identity.

### 3.1 Canonical encoding

Before implementation, the project must publish byte-for-byte golden vectors
for every artifact. The proposed encoding profile is:

- deterministic CBOR under RFC 8949 deterministic-encoding rules;
- unsigned integer map keys in strictly increasing encoded order;
- amounts encoded as exactly 16-byte unsigned big-endian byte strings;
- chain heights and time values encoded as unsigned 64-bit integers;
- hashes, nonces, and public keys encoded as fixed-length byte strings;
- asset and adapter identifiers selected from versioned enums, not free text;
- no floats, negative numbers, indefinite lengths, duplicate keys, Unicode
  identifiers, implicit defaults, or unknown mandatory fields; and
- decoder re-encoding must equal the received bytes before signature
  verification succeeds.

The seller signs these exact bytes:

```text
"Vision Exchange Seller Order v1\0" || canonical_cbor(OrderBodyV1)
```

`order_id` is lower-case hexadecimal BLAKE3 of the same domain-separated
bytes. The seller signature is Ed25519 using a dedicated exchange-order key or
an explicitly approved Vision wallet key. A separate domain is mandatory for
buyer reservations. A generic message signature must never be accepted as a
Vision transaction signature.

The encoding profile and choice of order key are proposals, not approved
wallet contracts. Independent implementations must reproduce the golden
vectors before either becomes authoritative.

### 3.2 `OrderBodyV1`

| Field | Contract |
| --- | --- |
| `schema` | exact enum `vision_exchange_order_v1` |
| `settlement_profile` | exact versioned profile; v1.1 research selects `btc_taproot_htlc_reserved_v1` |
| `order_nonce` | 32 random bytes; never reused by the seller key |
| `vision_network` | exact Vision chain/network/genesis identity tuple |
| `bitcoin_network` | exact Bitcoin network identifier |
| `sell_asset`, `sell_amount` | BTC and exact satoshis for the first proof |
| `buy_asset`, `buy_amount` | VIS and exact raw units for the first proof |
| `seller_order_pubkey` | 32-byte Ed25519 verification key |
| `seller_vis_recipient` | exact 32-byte Vision account identifier |
| `seller_btc_refund_key` | exact 32-byte x-only Bitcoin key |
| `hash_algorithm`, `hashlock` | `sha256` and 32-byte digest |
| `btc_adapter`, `vis_adapter` | exact versioned adapter identifiers |
| `btc_refund_height` | absolute Bitcoin height; no wall-clock substitute |
| `vis_refund_height_rule` | exact derivation rule and required safety margin |
| `open_until` | Bitcoin height after which no new reservation is valid |
| `reservation_window` | bounded duration expressed in both chain-height policies |
| `confidence_policy` | signed minimum canonical evidence for funding/commit/claim |
| `protocol_fee` | asset, exact raw amount or exact rational rule, recipient-policy version, charge event |
| `miner_fee_policy` | separate maximums and bump rules for each chain |
| `terms_hash` | hash of versioned human-readable risk and fee disclosure |

The order must not include a mutable market price, mutable fee quote, or an
operator URL as authority. `sell_amount`, `buy_amount`, and fee amounts are
smallest-unit integers.

### 3.3 `BuyerReservationV1`

| Field | Contract |
| --- | --- |
| `order_id` | exact referenced seller order |
| `reservation_nonce` | 32 random bytes |
| `buyer_order_pubkey` | dedicated reservation verification key |
| `buyer_btc_claim_key` | 32-byte x-only Bitcoin claim key |
| `buyer_vis_refund_address` | exact Vision account receiving a refund |
| `observed_btc_tip` / `observed_vis_tip` | block hash and height used for review |
| `reservation_expires` | exact bounded expiry under the signed policy |
| `fee_acceptance_hash` | exact accepted fee/risk disclosure |

The reservation authorizes only the exact order and cannot change its amount,
hashlock, fee, recipient, or deadlines.

### 3.4 Funding and commitment evidence

Evidence objects are unsigned observations tied to signed artifacts:

- chain and adapter version;
- transaction identifier and output/record identifier;
- exact raw transaction or canonical chain record;
- block hash and height, or explicit mempool status;
- observed canonical tip hash and height;
- computed confirmation count;
- expected-versus-observed commitment descriptor hash;
- unspent/active status; and
- observation timestamp as diagnostic metadata only.

Evidence is always reproducible from a full node. Cached evidence never
survives a reorganization without revalidation.

## 4. State machine

State is a deterministic projection of immutable signed artifacts and current
canonical chain observations. A database row is not authoritative. With
probabilistic finality, even `SETTLED` may regress after a deep reorganization;
the event journal records the correction rather than rewriting history.

| State | Entry evidence | Normal next states |
| --- | --- | --- |
| `DRAFT` | local unsigned terms only | `OPEN`, `FUNDING`, `CANCELLED` |
| `FUNDING` | valid order and reservation; exact seller commitment absent, mempool-only, or below threshold | `FUNDED`, `OPEN`, `CANCELLED`, `EXPIRED` |
| `FUNDED` | exact buyer-bound seller commitment is canonical, unspent, correctly bound, and above funding threshold | `BUYER_COMMITTING`, `REFUNDING`, `EXPIRED` |
| `OPEN` | valid signed advertisement accepting a reservation; profile-specific funding evidence may be absent | `FUNDING`, `CANCELLED`, `EXPIRED` |
| `BUYER_COMMITTING` | seller commitment is `FUNDED`; exact counter-commitment is absent, pending, or below threshold | `COMMITTED`, `FUNDED`, `REFUNDING`, `EXPIRED` |
| `COMMITTED` | both exact commitments are canonical and deadline margins remain safe | `SETTLING`, `REFUNDING` |
| `SETTLING` | a valid claim/reveal is observed on either chain but settlement confidence is incomplete | `SETTLED`, `COMMITTED`, `REFUNDING` |
| `SETTLED` | both fixed settlement payouts meet the signed confidence policy | `SETTLING` or `COMMITTED` after reorg |
| `EXPIRED` | take/commit deadline elapsed without safe dual commitment | `REFUNDING`, `REFUNDED` |
| `CANCELLED` | cancellation is safe under the rules below | `REFUNDING`, `REFUNDED` |
| `REFUNDING` | at least one refund is eligible, submitted, or below confidence | `REFUNDED`, `COMMITTED` after reorg |
| `REFUNDED` | every committed principal returned to its fixed refund destination at required confidence | `REFUNDING` after reorg |

Illegal transitions fail closed and emit a diagnostic. A reorg transition must
identify the orphaned evidence and the earliest state whose predicates remain
true.

### Reservation timeout

A discovery-server reservation is advisory only. In
`btc_taproot_htlc_reserved_v1`, its purpose is to give the seller one buyer's
BTC claim key and VIS refund identity before BTC funding. The seller commitment
must bind the reservation identity, and only that buyer may proceed.

Financial safety also requires an authoritative single-use commitment keyed by
`order_id`; otherwise two buyers can attempt to commit against one order. For
the proposed VIS adapter, the first valid `lock(order_id, ...)` would consume
the unique order slot. Any competing lock must fail without debiting funds.

If a reservation expires before BTC funding, `OPEN` may resume after the seller
rejects the stale reservation and no funding transaction exists. If the buyer
has not reached the required VIS commitment evidence after BTC funding, the
order cannot return to `OPEN`; the seller follows the fixed BTC refund path.
Any reuse requires a newly signed order and a new commitment.

Before any state resumes accepting reservations, the reducer verifies that:

- the seller commitment remains unspent and correctly bound;
- no canonical buyer commitment exists;
- no cancellation/refund spend is pending or canonical; and
- all claim/refund safety margins still pass.

## 5. Invariants

1. An order is described as `FUNDED` only while one exact seller commitment is
   canonical, unspent, sufficiently confirmed, and spendable only by reviewed
   claim or refund paths. `OPEN` in the reserved-buyer profile is never labeled
   funded inventory.
2. A commitment descriptor binds network, order, asset, amount, hashlock,
   claim destination, refund destination, and deadline.
3. A discovery or relayer key can never redirect principal or fees.
4. A seller signature authorizes only the signed order; a buyer signature
   authorizes only the signed reservation and chain-native commitment.
5. No principal is debited by parsing, observation, reservation, or retry.
6. At most one buyer commitment may be canonical for an `order_id`.
7. Claim and refund are mutually exclusive for each committed principal.
8. The short refund deadline is on the buyer/VIS side; the seller/BTC refund
   deadline is later by a reviewed cross-chain safety margin.
9. Revealing the preimage must be sufficient for the buyer's fixed BTC claim
   but insufficient to redirect either payout.
10. Refund artifacts fix the original owner and cannot charge a protocol fee.
11. Protocol fee is charged only by a successful claim path; chain mining fees
    remain separately disclosed.
12. Replaying any signed artifact on another chain, network, adapter version,
    order, or reservation fails.
13. Re-broadcast of identical bytes is idempotent; changing nonce, fee, input,
    output, or signature creates a new artifact requiring authorization.
14. Mempool presence never satisfies a funded or committed predicate.
15. No confirmation count is called irreversible or final.
16. Reorg processing can roll a derived state backward without losing the
    signed artifacts needed to reconstruct it.
17. Crash recovery requires no secret from the UI after dual commitment; only
    encrypted wallet custody or already signed fixed artifacts may be needed.
18. Logs, telemetry, support packages, and discovery payloads exclude
    preimages before reveal, private keys, unsigned seed material, and raw
    signed spending envelopes unless explicitly stored in encrypted custody.
19. Invalid or ambiguous observation fails to a less-advanced state and never
    advances settlement.
20. Every adapter action is bounded in size, time, retries, and chain range.

## 6. Funded-order verification

The BTC adapter must independently:

1. parse the exact raw transaction under the selected Bitcoin network;
2. locate the exact outpoint and value;
3. reconstruct the expected Taproot output from signed terms;
4. require byte equality of the expected and observed `scriptPubKey`;
5. verify that no key-path bypass exists in the approved descriptor;
6. verify canonical inclusion and the signed minimum confirmations;
7. verify the outpoint is unspent against the same canonical view;
8. reject mempool-only, conflicted, replaced, unknown, nonstandard, underpaid,
   expired, or deadline-unsafe commitments; and
9. retain raw proof material sufficient for independent reproduction.

The strong seller-offline-before-buyer profile cannot pass step 3 because the
eventual buyer claim key is unknown when the BTC output is funded. This is a
blocking cryptographic gap, not an adapter TODO. The reserved-buyer research
profile performs step 3 only after a signed reservation supplies the claim key;
the preceding `OPEN` advertisement is not funded.

The VIS adapter must similarly verify a canonical, active, unique
`order_id`-indexed lock with exact amount, hashlock, fixed seller claim
destination, fixed buyer refund destination, fee rule, and refund height.
Vision-Core has no such state today.

## 7. Cancellation and expiration

- `DRAFT` cancellation is local deletion.
- `OPEN` cancellation publishes a signed cancellation. It is financially
  complete only when no buyer-bound funding exists and no accepted reservation
  remains actionable.
- `FUNDING` cancellation abandons or safely conflicts only an unconfirmed
  funding intent. It must never race a confirmed buyer commitment.
- `FUNDED` cancellation is not complete merely because an indexer hides the
  order. The commitment must be recovered through its canonical refund spend.
- `BUYER_COMMITTING` and later states cannot be unilaterally cancelled. They
  settle or follow the pre-agreed refund paths.
- Expiration is derived from chain heights, not a service clock. During a
  reorg, eligibility is recomputed from the new canonical heights.

An off-chain cancel and an on-chain buyer take have no safe total order by
themselves. Until an authoritative single-use reservation exists, the protocol
must treat this race as unresolved and prohibit financial exposure.

## 8. Replay, double-spend, and race protection

- Domain separation covers artifact type, schema, both networks, both adapter
  versions, `order_id`, and `reservation_nonce`.
- BTC commitment identity is the exact outpoint, not address or transaction ID
  alone.
- VIS commitment identity is the exact consensus record key and creation
  transaction.
- One seller outpoint cannot fund more than one open order.
- One VIS `order_id` cannot accept more than one buyer lock.
- Observers track conflicts, replacements, descendant packages, canonical
  spends, and mempool eviction without calling any of them settlement.
- Compare-and-swap database writes may serialize local processing but never
  substitute for chain uniqueness.
- All state transitions are idempotent under duplicate events and converge
  after events arrive in different orders.

## 9. Chain reorganizations and confidence

Every observation stores `(chain_id, block_hash, block_height, tx_or_record,
canonical_tip_hash, canonical_tip_height)`. On a tip change, adapters find the
common ancestor, invalidate orphaned observations, replay canonical events, and
re-evaluate deadlines and state.

The signed confidence policy may define minimum confirmations and additional
work/deadline margins, but these are risk limits, not finality. Vision-Core
selects a strictly higher-work branch without a deterministic finality depth.
Bitcoin is also proof-of-work. Therefore:

- `SETTLED` and `REFUNDED` remain monitored states;
- UI language uses `observed`, `mined`, and confirmation counts;
- a deep reorg emits a high-severity correction and may re-enter
  `COMMITTED`, `SETTLING`, or `REFUNDING`; and
- fee release and accounting must tolerate correction records.

## 10. Fee semantics

The order separately discloses:

1. BTC miner fee budget for funding, claim, and refund;
2. VIS miner fee budget for lock, claim, and refund;
3. exchange protocol fee asset and exact amount/rule; and
4. whether the displayed principal is gross or net of the protocol fee.

The proposed v1 policy charges the protocol fee from the VIS lock only when
the VIS claim succeeds. A refund returns the entire locked VIS principal less
only unavoidable chain mining fees paid by the refund transaction sender. The
claim transition would distribute fixed net proceeds to the seller and the
fixed fee to a versioned protocol-fee recipient policy.

That mechanism is not implemented. It changes Vision state and economics and
requires owner authorization, governance for recipient changes, activation,
deterministic vectors, reorg/restart evidence, and full consensus review. A
hosted invoice is not a protocol fee and cannot be represented as enforced.

## 11. Crash and restart recovery

Each wallet stores, under its existing encrypted custody boundary:

- canonical signed order/reservation bytes and signatures;
- exact raw signed chain artifacts created by that wallet;
- expected descriptor/record hashes;
- claim preimage when owned by that wallet;
- refund and claim eligibility data; and
- last observed chain cursors as disposable caches.

On restart the reducer discards cached state, verifies signatures, queries both
chains from a safe ancestor, reconstructs all evidence, and re-derives state.
Broadcast uses content hashes and resubmits only identical signed bytes.
Ambiguous submission is resolved by exact transaction/record lookup before any
retry. No changed transaction is signed without a new trusted confirmation.

If all clients and relayers are offline, no blockchain transaction can be
broadcast. Recovery is still deterministic: deadlines do not transfer funds
by themselves, but a later participant can submit the fixed permissionless or
pre-signed refund and reconstruct the same result. Availability claims must
state this limitation.

## 12. Privacy

VIS/BTC atomic settlement is linkable by amount, timing, hashlock, preimage,
and claim/refund patterns. Discovery services can also observe IP addresses,
order interests, and public keys. v1 must not claim anonymity.

Minimum controls are rotating dedicated order keys, no PII in orders, no
preimage in discovery, encrypted transport, bounded retention, export/delete
controls for off-chain metadata, optional privacy-network transport, amount
dust/rounding rules that do not create hidden value, and explicit disclosure
that on-chain records are public and permanent.

## 13. Threat model

Adversaries include a malicious seller, buyer, discovery operator, relayer,
indexer, node endpoint, peer, miner, malware on either endpoint, and an actor
able to reorganize or censor either chain. Relevant attacks include:

- unfunded or wrong-script listings;
- concurrent buyers, cancellation/take races, and double commitments;
- preimage theft or premature disclosure;
- signature replay, parser ambiguity, and cross-network replay;
- BTC replacement, fee pinning, malleability mistakes, and refund fee failure;
- VIS nonce replacement and ambiguous submission;
- deep reorgs, eclipse views, stale tips, and deadline manipulation;
- relayer withholding, duplicated events, crash between persistence stages;
- protocol-fee omission or redirection;
- discovery spam, resource exhaustion, targeted correlation, and log leakage;
- compromised wallet or supply-chain dependencies; and
- coercion of an operator mistaken for settlement authority.

The protocol does not protect a fully compromised signing endpoint, majority
reorganization on either chain, permanent censorship, loss of all wallet
backups and signed recovery artifacts, or flaws in unaudited cryptographic
constructions. Those limits must remain visible.

## 14. Settlement-adapter interface

The initial interface is read-only and plan-producing. No implementation may
sign or broadcast.

| Operation | Required result |
| --- | --- |
| `capabilities()` | chain identity, adapter version, supported lock/claim/refund features, confidence vocabulary |
| `validate_terms(order, reservation?)` | typed acceptance or exact violated invariant |
| `derive_commitment(order, reservation)` | canonical expected script/record and descriptor hash |
| `build_funding_plan(...)` | unsigned chain-native intent, exact outputs/state effects, fee bounds, expiry |
| `observe_commitment(id, tip)` | reproducible canonical/mempool/conflict evidence |
| `build_claim_plan(...)` | unsigned or already-authorized fixed payout plan; required witnesses |
| `build_refund_plan(...)` | fixed original-owner payout and earliest valid height |
| `decode_event(raw, block)` | bounded typed event with canonical identifiers |
| `reorg(common_ancestor, new_tip)` | invalidated observations and replay cursor |
| `recover(signed_artifacts, chain_views)` | fully derived state and next safe actions |
| `explain(plan_or_evidence)` | exact human confirmation fields without secrets |

Interface rules:

- adapters are deterministic pure functions except explicit node queries;
- every returned plan is content-addressed and immutable;
- all parsers have strict size/depth limits and reject unknown mandatory data;
- node responses are tied to chain identity and a tip;
- secrets are opaque handles owned by custody, never adapter return values;
- broadcaster is a separate least-authority component; and
- a new adapter version cannot reinterpret an existing order.

## 15. Implementation gates

No production code may be exposed until the selected production profile has
independently approved answers to:

1. exact seller-asset commitment, including the buyer-binding interaction the
   selected profile actually requires;
2. exact buyer-VIS consensus commitment;
3. precise economic commit/reveal point and honest finality policy; and
4. deterministic claim/refund recovery, including fees, reorgs, and restart.

The v1.0 strong-profile assessment is in
[VIS_BTC_SETTLEMENT_ANALYSIS.md](VIS_BTC_SETTLEMENT_ANALYSIS.md). The competing
construction analysis and selected research profile are in
[BTC_SETTLEMENT_FEASIBILITY_V1_1.md](BTC_SETTLEMENT_FEASIBILITY_V1_1.md).
Current result: **the strong profile is NO-GO and no production profile has
four-gate approval**.
