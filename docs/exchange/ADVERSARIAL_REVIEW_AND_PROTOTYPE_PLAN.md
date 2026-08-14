# Vision Exchange v1 Adversarial Review and Prototype Plan

- Status: planned validation; no prototype authorized to move value
- Pair: VIS/BTC
- Gate dependency: all production phases blocked; reserved-buyer work is
  research-only under the v1.1 feasibility decision

## 1. Review independence

At minimum, the design requires three reviews whose authors did not design the
mechanism:

1. a Bitcoin Script/Taproot reviewer;
2. an applied cryptographer familiar with atomic swaps, adaptor signatures,
   nonce safety, and cross-curve constructions; and
3. a Vision consensus/persistence reviewer.

The wallet/security reviewer must separately confirm custody, trusted
confirmation, secret handling, ambiguous submission, and UI language.

Reviewers receive exact artifact encodings, scripts, transaction bytes, state
transition rules, threat assumptions, test vectors, and failure cases. A prose
diagram alone is not review evidence. Findings are tracked by severity and a
gate cannot pass while a theft, permanent-lock, replay, double-commit, fee,
reorg, or recovery finding remains unresolved.

## 2. Formal and executable design review

Before chain code:

- model every required state and transition in TLA+, Quint, or an equivalent
  explicit-state tool;
- model two buyers, duplicate/out-of-order events, cancellation races,
  arbitrary crash points, both deadline orderings, and bounded reorgs;
- assert conservation of both principals and the protocol fee;
- assert at most one successful buyer per `order_id`;
- assert claim/refund mutual exclusion in every canonical history;
- assert no honest party loses principal when the counterparty stops before
  reveal and the chains eventually progress;
- assert protocol-fee payment occurs if and only if the successful VIS claim
  remains canonical; and
- produce counterexample traces for intentionally broken timeout and replay
  variants.

The model must not treat a discovery lock, wall clock, or confirmation count as
consensus.

## 3. Cryptographic and serialization vectors

Required vectors include:

- canonical order/reservation encodings and IDs;
- valid and invalid Ed25519 order signatures;
- cross-network, cross-schema, and cross-artifact replay rejection;
- Taproot internal key, leaf scripts, tapleaf hashes, Merkle root, output key,
  address, control blocks, claim witness, refund witness, txids, wtxids, and
  sighash bytes;
- preimage length and SHA-256 boundary cases;
- minimal/non-minimal script encodings and parser limits;
- VIS lock/claim/refund transaction bytes and state-root vectors if that
  consensus proposal is ever authorized; and
- fee, amount, height, nonce, overflow, and maximum-size boundaries.

Two independent implementations must reproduce every approved vector.

## 4. Adversarial matrix

| Scenario | Required safe result |
| --- | --- |
| Fake funded listing | never reaches `FUNDED` |
| Correct amount to wrong script/network | rejected |
| Seller spends/refunds while buyer reserves | buyer must not commit; race resolves from canonical evidence |
| Two buyers take one order | at most one VIS lock succeeds; loser is never debited |
| Discovery equivocation | signatures expose inconsistent terms; chain safety unchanged |
| Preimage leaks before buyer commitment | buyer cannot obtain seller BTC without the exact counter-commitment invariant; otherwise design fails |
| Relayer withholds | either party/another relayer can submit identical fixed artifact |
| Relayer alters payout | signature/script/consensus validation rejects it |
| BTC funding RBF/conflict/eviction | no `FUNDED` state until canonical threshold |
| BTC refund fee pinning or fee spike | reviewed fee-bump/recovery path remains relayable or gate fails |
| VIS same-nonce replacement | exact commitment lookup determines outcome; no silent re-sign |
| Ambiguous submit response | lookup exact signed envelope before retry |
| Reorg removes first commitment | reducer rolls back and forbids unsafe advancement |
| Reorg removes reveal after other-chain claim | documented loss analysis and risk policy; no false atomicity claim |
| Reorg after `SETTLED` | correction event and reconstructed state; no hidden history rewrite |
| Crash at every persistence/broadcast boundary | restart reconstructs one deterministic safe action |
| Corrupt local cache/journal | discard cache or fail closed; signed artifacts and chains remain authoritative |
| Wrong chain/node/eclipse | chain identity and independent-tip policy reject or degrade |
| Deadline boundary block | claim/refund outcome matches exact consensus semantics |
| Protocol-fee recipient substitution | signed terms and consensus reject it |
| Oversized/malformed artifact flood | bounded rejection without secret/log leakage |

## 5. Two-wallet prototype phases

### Phase 0: safety harness only

Allowed now:

- Bitcoin Core regtest;
- an isolated Vision devnet using worthless test state;
- deterministic mock adapters and recorded raw transactions;
- no wallet command registration, production key, public network broadcast,
  protocol fee, or real asset.

The first harness should deliberately demonstrate that a BTC script funded
before Bob's key is known cannot later bind safely to Bob under the selected
deployed primitives. That failing test prevents the gap from being hidden by a
happy-path UI.

### Phase 1: known-buyer HTLC characterization

This phase is permitted only after script review and does not satisfy the
product thesis.

1. Bob generates a regtest claim key and gives the public key to Alice.
2. Alice and Bob agree on the exact order, hashlock, heights, amounts, and fee
   bounds.
3. Alice funds the reviewed known-buyer P2TR HTLC and pre-signs a fixed refund.
4. Observers verify raw script, amount, outpoint, canonical block, confidence,
   and deadline margin.
5. A mocked or isolated devnet VIS lock records Bob's counter-commitment.
6. Alice's claim reveals `S`; Bob's fixed claim spends the BTC output.
7. Both wallets delete cached derived state, restart, rescan, and reproduce the
   same `SETTLED` evidence.

Repeat the phase through both refund paths and every deadline boundary. No
result may be described as proof of seller-offline public listings.

### Phase 1.1: reserved-buyer HTLC feasibility target

This is the next authorized documentation, vector, and worthless-regtest
target. It is not a production prototype.

1. Alice publishes an `OPEN` signed advertisement that is explicitly not
   labeled funded.
2. Bob supplies a signed reservation with a fresh Bitcoin claim key.
3. Alice binds that exact reservation and key into the reviewed Taproot HTLC,
   prepares fixed refund artifacts, and funds it.
4. Only after the exact outpoint reaches the evidence threshold may Bob lock
   mocked or devnet VIS.
5. Alice must still reveal `S` after dual commitment. The test must fail if the
   implementation claims successful automatic settlement without Alice or an
   authorized seller agent making this second protocol action.
6. After reveal, stop both wallets. A fresh relayer reconstructs Bob's fixed
   BTC claim from portable artifacts and broadcasts it.
7. In the no-reveal branch, Bob's earlier VIS refund and Alice's later BTC
   refund remain reconstructable after both wallets and the discovery service
   disappear.
8. Exercise exact `SIGHASH_ALL|ANYONECANPAY` fee-sponsor vectors, bounded fee
   ladders, transaction replacement before confirmation, and heterogeneous
   relay policy before selecting a refund fee strategy.

The acceptance result is limited to proving the least-interactive deployed
model and measuring its two seller actions. It cannot pass the stronger Phase
2 gate.

### Phase 2: required seller-offline acceptance test

This phase remains blocked unless a future construction passes the strong
seller-offline-before-buyer gate.

1. Alice creates and funds a public BTC sell order before Bob exists.
2. The observer proves `FUNDED`, then Alice's wallet, UI, background process,
   and signing device all stop.
3. Bob appears later, verifies the order, signs the reservation, and commits
   exact VIS.
4. No Alice process signs, releases a secret, selects Bob, or communicates.
5. Permissionless relayers using only pre-authorized fixed artifacts complete
   settlement.
6. Bob alone can receive the BTC; no seller, relayer, discovery service, or
   competing buyer can redirect it.
7. Alice later restarts and reconstructs the VIS claim and fee from both
   chains.

If any step requires Alice to return, a coordinator to make a trusted release
decision, or a bearer secret that another actor can steal, Gate 1 fails.

### Phase 3: both parties disappear during settlement

This phase is blocked until all four gates pass.

Run two branches from the exact dual-commit snapshot:

**Settlement branch**

1. Both commitments meet thresholds and enter `COMMITTED`.
2. Alice and Bob stop all UI and wallet processes.
3. A permissionless relayer submits only immutable pre-authorized artifacts.
4. The reveal and both fixed payouts become canonical.
5. Stop relayers, restart both wallets from independent backups, delete all
   order-server/cache data, and reconstruct `SETTLED` from signed artifacts and
   the two chains.

**Recovery branch**

1. Both commitments meet thresholds; no reveal occurs.
2. Alice, Bob, discovery, and original relayer all stop.
3. Advance Vision beyond `T_vis_refund`; start a fresh relayer and submit the
   permissionless VIS refund.
4. Advance Bitcoin beyond `T_btc_refund`; submit Alice's fixed pre-signed BTC
   refund.
5. Restart both wallets with discovery unavailable and reconstruct
   `REFUNDED`.

Repeat with no relayer until after both deadlines to prove that funds remain
locked but recoverable, not autonomously transferred.

## 6. Reorganization campaign

For every phase, inject:

- a one-block reorg before each threshold;
- a reorg that removes the seller commitment;
- a reorg that removes the buyer commitment;
- a reorg that removes the first reveal;
- a reorg after one counter-chain payout;
- a reorg after the UI displayed `SETTLED` or `REFUNDED`; and
- Vision and Bitcoin reorg events delivered in both orders with duplicates.

The reducer must converge from chain truth, preserve correction history, and
never create a second payout. A scenario in which one chain irreversibly pays
while the other reorgs the enabling claim must be measured and documented as
residual cross-chain risk; confirmation thresholds cannot prove it impossible.

## 7. Crash/restart campaign

Terminate each component immediately before and after:

- seller signature persistence;
- funding transaction construction and broadcast;
- canonical funding observation;
- reservation persistence;
- buyer lock signing and ambiguous submission;
- each confirmation threshold;
- preimage observation;
- claim/refund construction and broadcast;
- local event-journal append; and
- state notification to the UI.

On every restart, rescan from a safe ancestor, verify artifact hashes and
signatures, perform exact transaction lookup, and choose at most one safe next
action. Never infer success from an absent error.

## 8. Promotion gates

Promotion requires, in order:

1. all four settlement gates marked PASS with exact mechanisms;
2. accepted decision records for Vision consensus scope, activation,
   persistence, fee governance, and finality language;
3. independent cryptographic and Bitcoin script approval;
4. formal-model invariants and intentional counterexamples;
5. golden vectors reproduced by two implementations;
6. read-only adapters passing malformed/reorg/resource tests;
7. worthless regtest/devnet prototype passing every offline, recovery, reorg,
   and crash scenario;
8. independent wallet security review and trusted-confirmation qualification;
9. full Vision consensus, persistence, restart, reorg, snapshot, state-root,
   VisionX, multi-node, release, clean-worktree, and CI gates for the exact
   candidate; and
10. a separate owner decision before any public network or real-value test.

Passing an earlier phase does not authorize the next one.

## 9. v1.2 native VIS review addendum

The native VIS specification adds a documentation-only phase before the
cross-chain prototype. It does not revive the rejected unknown-buyer BTC
profile. Reviewers must first reproduce the candidate vectors and execute a
model containing at least:

- lock, first valid claim, last valid claim, first valid refund;
- same-block lock/claim rejection;
- claim/refund boundary exclusion;
- every two-terminal-spend ordering in one block;
- wrong network, version, length, algorithm, secret, lock ID, and amount;
- insufficient principal, insufficient fee, arithmetic overflow, and stale
  nonce without partial mutation;
- same-intent and changed-intent fee replacement;
- reorg before and after each state transition;
- snapshot omission, corruption, restart, and old-binary downgrade;
- wallet restoration without order-network data;
- secret reuse across two locks;
- miner censorship through timeout;
- active-lock state spam and bounded resource behavior; and
- non-contiguous header-height candidates under **VIS-HEIGHT-01**.

The two-wallet simulation then uses the reserved-buyer flow: Alice may go
offline only after funding the Bob-bound BTC HTLC and later revealing after
dual commitment. Both UIs may disappear after the required fixed artifacts are
durably persisted, but a relayer or restarted wallet is still needed to submit
valid on-chain transactions. The prototype must never describe this as
autonomous chain execution.

Cross-chain scenarios must apply both admission inequalities from
`VIS_BTC_TIMEOUT_ALGEBRA_V1_2.md`, including accelerated Bitcoin, stalled
Vision, stale measurements, fee spikes, orphaned secret-reveal transactions,
and BTC claim/refund races. Any history in which Bob learns the secret while
Alice's VIS payout disappears is recorded as a counterexample, not hidden by a
larger nominal confirmation constant.
