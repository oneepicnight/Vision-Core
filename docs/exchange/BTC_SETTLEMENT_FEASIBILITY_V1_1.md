# Vision Exchange v1.1 — Bitcoin Settlement Feasibility

- Status: Draft feasibility decision; documentation only
- Date: 2026-08-14, America/New_York
- Runtime implementation authority: none
- Production recommendation: **NO-GO**
- Research recommendation: **GO for the least-interactive deployed model**

## 1. Exact requirement

The strong target is:

1. a seller advertises BTC publicly;
2. Vision never takes custody;
3. the seller performs the minimum possible action after listing;
4. an unknown later buyer cannot steal the BTC;
5. the seller cannot take the buyer's VIS and avoid BTC delivery;
6. after commitment, either both payouts remain available or fixed refunds
   become available; and
7. no user interface must remain open merely to preserve a recovery right.

The strongest version additionally requires the seller to go completely
offline before any buyer exists and never return. No reviewed construction
using only deployed Bitcoin primitives satisfies that version.

The fallback product hypothesis is:

```text
seller lists
  -> unknown buyer reserves and supplies a BTC claim key
  -> seller creates one buyer-bound BTC commitment
  -> buyer commits VIS
  -> settlement reveal
  -> fixed claim or refund
```

This document tests whether the seller can disappear immediately after the
buyer-bound BTC commitment. The answer for ordinary HTLCs is **no**: successful
settlement still needs the hashlock secret to be revealed after both locks
exist. A seller can make that final reveal, or an always-online seller agent can
do it under previously approved authority. Giving the secret to a hosted
relayer before the buyer commits makes that relayer a trusted release actor.

## 2. Deployed Bitcoin baseline

The baseline is limited to mechanisms implemented and active in ordinary
Bitcoin consensus and standard relay policy:

- SegWit transaction identifiers and witness programs;
- absolute and relative timelocks under
  [BIP 65](https://github.com/bitcoin/bips/blob/master/bip-0065.mediawiki),
  [BIP 68](https://github.com/bitcoin/bips/blob/master/bip-0068.mediawiki),
  [BIP 112](https://github.com/bitcoin/bips/blob/master/bip-0112.mediawiki), and
  [BIP 113](https://github.com/bitcoin/bips/blob/master/bip-0113.mediawiki);
- Taproot, Schnorr, and Tapscript under
  [BIP 340](https://github.com/bitcoin/bips/blob/master/bip-0340.mediawiki),
  [BIP 341](https://github.com/bitcoin/bips/blob/master/bip-0341.mediawiki), and
  [BIP 342](https://github.com/bitcoin/bips/blob/master/bip-0342.mediawiki);
- the defined `SIGHASH_ALL`, `SIGHASH_SINGLE`, `SIGHASH_NONE`, and
  `SIGHASH_ANYONECANPAY` combinations; and
- currently implemented transaction-relay tools, including TRUC and Pay to
  Anchor policy where the deployment environment actually supports them.

Bitcoin Core's maintained
[BIP implementation list](https://github.com/bitcoin/bitcoin/blob/master/doc/bips.md)
records CLTV, CSV, SegWit, Taproot, Miniscript, TRUC, and Pay to Anchor support.

The following are not production assumptions:

- `SIGHASH_ANYPREVOUT` remains Draft in
  [BIP 118](https://github.com/bitcoin/bips/blob/master/bip-0118.mediawiki);
- `OP_CHECKTEMPLATEVERIFY` remains Draft in
  [BIP 119](https://github.com/bitcoin/bips/blob/master/bip-0119.mediawiki);
- generic covenant or transaction-introspection proposals are not active; and
- a research paper or experimental library is not a deployed consensus
  primitive.

## 3. Uniform evaluation questions

Every construction is evaluated against the same questions:

1. Can the seller go completely offline before a buyer exists?
2. Can an unknown buyer safely become the counterparty later?
3. Who can spend BTC at every state?
4. Which signatures and secrets must exist beforehand?
5. What happens if either participant disappears?
6. How can a refund be fee-bumped when its owner is offline?
7. What changes under a reorganization?
8. Does a Vision-controlled key gain custody, unilateral spend, or veto
   authority?

An answer of “a server promises to release or withhold correctly” is not a
cryptographic answer.

## 4. Candidate A — pre-funded buyer-bound Taproot HTLC

### Construction

The BTC output commits to two Tapscript leaves and an internal key with no known
discrete logarithm:

```text
claim:  OP_SIZE 32 OP_EQUALVERIFY
        OP_SHA256 <H> OP_EQUALVERIFY
        <P_buyer> OP_CHECKSIG

refund: <T_btc> OP_CHECKLOCKTIMEVERIFY OP_DROP
        <P_seller> OP_CHECKSIG
```

### Evaluation

- **Seller offline before buyer:** no. `P_buyer` must be committed when the
  Taproot output is created.
- **Unknown buyer later:** no. Taproot commits the script tree; it cannot add a
  new buyer key later.
- **Who spends:** buyer plus preimage before the deadline; seller signature
  after the deadline; nobody through a key path if the internal key is truly
  unspendable.
- **Pre-existing material:** seller refund key, buyer claim key, 32-byte secret
  `S`, `H = SHA256(S)`, exact refund height, scripts, and funding transaction.
- **Disappearance:** before reveal, both sides eventually refund their own
  assets; after reveal, a pre-signed buyer claim can be relayed.
- **Fee bump:** fixed-output pre-signed refund plus bounded fee sponsorship is
  possible as described in section 14.
- **Reorg:** funding/claim/refund evidence rolls back; a revealed preimage does
  not become secret again when its block is orphaned.
- **Vision key:** none.

### Result

Cryptographically credible only when the buyer is already known. It fails the
public unknown-buyer listing requirement.

## 5. Candidate B — bearer hashlock plus seller refund

### Construction

The claim branch requires only `S`; the refund branch returns to the seller
after `T_btc`. No buyer key is committed.

### Evaluation

- **Seller offline before buyer:** technically yes.
- **Unknown buyer later:** not safely. Whoever learns `S` is the BTC claimant.
- **Who spends:** any preimage holder before the refund race; seller after the
  deadline.
- **Pre-existing material:** seller knows `S`, so the seller can claim the BTC
  after receiving VIS. A release service that knows `S` can redirect it too.
- **Disappearance:** a buyer who paid but never receives `S` cannot deliver;
  releasing `S` creates a bearer race.
- **Fee bump:** ordinary fixed-refund techniques do not repair the theft
  authority.
- **Reorg:** evidence rewinds and a leaked bearer secret remains public; the
  theft race is unchanged.
- **Vision key:** none is required, but any Vision secret holder becomes a
  trusted release and potential theft actor.

### Result

Rejected. It allows seller theft or third-party theft.

## 6. Candidate C — witness-supplied buyer key

### Construction

The claim witness supplies both a public key and a valid signature, but the
funded output does not commit to that key because the buyer was unknown.

### Evaluation

- **Seller offline before buyer:** technically yes.
- **Unknown buyer later:** not safely; the output does not distinguish that
  buyer from any other actor.
- **Who spends:** any actor who supplies its own key/signature and learns `S`;
  the seller through the fixed refund branch after the deadline.
- **Pre-existing material:** the seller key, `S`, its hash, and refund path;
  there is no pre-existing commitment to the eventual buyer key.
- **Disappearance:** no disappearance rule repairs the unrestricted claimant.
  If `S` is withheld, refund remains possible; if revealed, claim is a race.
- **Fee bump:** fixed refund techniques can raise fees but cannot bind the
  intended claimant.
- **Reorg:** observations rewind and a leaked `S` remains known; the claimant
  race persists.
- **Vision key:** none is necessary, but adding a Vision signer merely moves
  claimant-selection authority to Vision.

Hashing or signing the witness-supplied key does not help unless the funded
script already commits the expected hash or signer.

### Result

Rejected. It changes “unknown buyer” into “unrestricted claimant.”

## 7. Candidate D — pre-signed sighash template

### Construction variants

- `SIGHASH_ALL` fixes every output, so an unknown buyer cannot later choose a
  destination.
- `SIGHASH_SINGLE` fixes the corresponding output and has the same unknown
  destination problem.
- `SIGHASH_NONE` leaves outputs unconstrained, so whoever receives the seller
  signature can redirect all value.
- adding `SIGHASH_ANYONECANPAY` changes which inputs are committed; it does not
  safely bind a future unknown output.

Requiring a second signature under a witness-supplied key does not help: the
holder can generate that second key. Giving the pre-signature to a Vision
service only moves output-selection authority to that service.

### Evaluation

- **Seller offline before buyer:** technically yes if the seller distributes a
  pre-signature.
- **Unknown buyer later:** no safe sighash combination lets that buyer choose a
  destination while preventing every other holder from redirecting it.
- **Who spends:** under `ALL` or `SINGLE`, only the preselected output can be
  paid; under `NONE`, a signature holder selects the outputs; refund remains
  seller-bound after its deadline.
- **Pre-existing material:** seller signature, exact input data, selected
  sighash mode, refund key and deadline; a safe unknown buyer destination is
  necessarily absent.
- **Disappearance:** constrained signatures cannot pay the later buyer, while
  unconstrained signatures let a holder steal; timeout can only return BTC.
- **Fee bump:** `ALL|ANYONECANPAY` is suitable for fixed-output sponsorship,
  not counterparty assignment.
- **Reorg:** pre-signature authority is unchanged; chain evidence rewinds and
  any revealed secret remains public.
- **Vision key:** a Vision service holding or completing an unconstrained
  signature gains redirection or veto authority.

### Result

Rejected for counterparty assignment. `SIGHASH_ALL|ANYONECANPAY` remains useful
for fixed-output fee sponsorship, not unknown-buyer binding.

## 8. Candidate E — seller staging UTXO, then buyer-bound HTLC

### Construction

Before any buyer exists, the seller may identify a normal seller-controlled
UTXO as available inventory and prove control of its key. That UTXO is not
cryptographically committed to the exchange and must never be called funded.

After reservation provides `P_buyer`, the seller creates and broadcasts the
buyer-bound HTLC from Candidate A. The buyer commits VIS only after the exact
HTLC outpoint is canonical at the required evidence threshold.

### Evaluation

- **Seller offline before buyer:** yes while the listing waits, but the seller
  must return to create the buyer-bound commitment.
- **Unknown buyer later:** yes, after the seller validates and commits that
  buyer's key.
- **Who spends:** before funding the seller alone controls the staging UTXO;
  after funding the buyer plus `S` can claim, or the seller can refund after
  `T_btc`.
- **Pre-existing material:** signed order, seller staging/refund key, `S` and
  `H`; buyer supplies `P_buyer` and Vision refund identity at reservation.
- **Disappearance:** if the seller disappears after funding, no successful
  settlement occurs unless a previously authorized seller agent reveals `S`;
  otherwise both sides refund. If the buyer disappears before VIS lock, the
  seller refunds BTC. After dual commitment, a seller reveal permits a
  pre-signed buyer claim to be relayed; without reveal both refund.
- **Fee bump:** section 14 applies.
- **Reorg:** section 15 applies.
- **Vision key:** none.

### Result

This is the least-interactive, plainly deployed Bitcoin commitment model. It
requires one seller funding interaction after reservation and one later
seller reveal for successful settlement. A single human approval can authorize
a local seller agent to perform both stages, but the agent must remain online;
the seller device cannot disappear immediately after funding.

## 9. Candidate F — two-of-two cooperative output with pre-signed refunds

### Construction

After the buyer is known, seller and buyer jointly fund or control a two-of-two
output and exchange timelocked refund signatures before funding becomes
irreversible. A cooperative settlement needs both signatures.

### Evaluation

- **Seller offline before buyer:** not for setup; the buyer key is part of the
  output.
- **Unknown buyer later:** yes only through interactive setup.
- **Who spends:** both parties cooperatively; each follows the exact pre-signed
  recovery transaction after its conditions.
- **Pre-existing material:** both keys, funding transaction, complete fixed
  refunds, and settlement signatures.
- **Disappearance:** refund can recover if it was correctly pre-signed; a
  missing party can block successful settlement until timeout.
- **Fee bump:** signature flags, anchors, or fee ladders must be designed before
  funding.
- **Reorg:** the same funding and secret-leak hazards apply.
- **Vision key:** none unless Vision is added as a co-signer.

### Result

It provides recoverability but not cross-chain atomic settlement on its own and
is more interactive than the HTLC candidate.

## 10. Candidate G — adaptor-signature or scriptless swap

The basic adaptor-swap protocol requires both parties to fund multisignature
outputs, exchange adaptor signatures, and have one party complete a signature
after both commitments. The published
[Blockstream Research construction](https://github.com/BlockstreamResearch/scriptless-scripts/blob/master/md/atomic-swap.md)
also states that its simple shared-discrete-log construction does not work when
the two chains use different curves.

Bitcoin Taproot uses secp256k1 Schnorr. Current Vision transaction authority is
Ed25519. Cross-curve atomic-swap protocols exist in research, including work on
Bitcoin/edward25519 systems, but they require substantially different proofs,
encrypted signatures, nonce handling, extraction rules, and implementations.
They are not obtained by applying ordinary Taproot adaptor signatures to a
Vision Ed25519 transaction.

### Evaluation

- **Seller offline before buyer:** no; setup needs the buyer and interactive
  signatures.
- **Unknown buyer later:** only after interactive setup.
- **Who spends:** depends on both multisignature/adaptor transcripts and
  completed signatures; refunds must be pre-negotiated.
- **Pre-existing material:** both parties' keys, funding transactions, adaptor
  points/signatures, nonce-safe transcripts, extraction rules, and complete
  refunds.
- **Disappearance:** safe recovery is possible in a fully proved protocol, but
  success still follows an explicit signature-completion sequence.
- **Fee bump:** every pre-signed transaction needs an approved sponsorship,
  anchor, or bounded replacement construction before funding.
- **Reorg:** extraction must treat a completed signature observed in a mempool
  or orphaned block as permanently public.
- **Vision key:** none in principle.

### Result

Not selected for v1.1. Same-curve constructions do not match Vision's current
signature group, and no cross-curve construction has been independently
selected, specified, implemented twice, or audited for Vision.

## 11. Candidate H — DLC or oracle-attested settlement

DLCs use a two-party funding output, pre-signed contract execution
transactions, a timelocked refund, and oracle attestations. The
[DLC transaction specification](https://github.com/discreetlogcontracts/dlcspecs/blob/master/Transactions.md)
requires both offerer and accepter funding keys and negotiated outputs.

- The buyer must be known during contract negotiation.
- An oracle does not normally spend the funding output itself, but its
  attestation selects or enables the outcome and adds availability/integrity
  trust.
- A DLC has no native fact corresponding to “this exact VIS lock is canonical”
  unless an oracle or new cross-chain verification mechanism attests it.
- A Vision-operated oracle would gain settlement-outcome authority even if it
  lacked a unilateral Bitcoin signature.

### Uniform evaluation

- **Seller offline before buyer:** no; the accepter and its funding key are
  required during contract negotiation.
- **Unknown buyer later:** only by returning for an interactive DLC setup.
- **Who spends:** the negotiated two-party funding keys authorize presigned
  CET/refund paths; an oracle attestation selects or enables the outcome.
- **Pre-existing material:** both funding keys and inputs, CET and refund
  signatures, contract descriptors, oracle announcement, and timeout.
- **Disappearance:** a complete presigned refund recovers after timeout; an
  unavailable party or oracle can prevent successful settlement until then.
- **Fee bump:** CET/refund fee and sponsorship policy must be fixed during
  negotiation; ordinary DLC setup does not solve an offline unknown buyer.
- **Reorg:** CET/refund observations rewind, while a published oracle
  attestation remains known even if its enabling chain event is orphaned.
- **Vision key:** a Vision-operated oracle need not sign BTC directly, but it
  gains settlement-outcome and liveness authority.

### Result

Rejected for the first-generation trust model. It does not solve unknown-buyer
pre-funding and replaces cross-chain proof with oracle authority.

## 12. Candidate I — Lightning, submarine swap, or hosted HTLC routing

Lightning proves that deployed Bitcoin supports sophisticated HTLC recovery and
fee management. Its
[transaction specification](https://github.com/lightning/bolts/blob/master/03-transactions.md)
uses pre-negotiated counterparty keys, commitment updates, timeout/success
transactions, anchors, and online monitoring.

It does not make an arbitrary on-chain seller UTXO safely assignable to an
unknown later buyer without interaction. A seller or service must maintain
channel liquidity, exchange messages, monitor state, and preserve current
commitments. A swap service may remain non-custodial in a narrow design, but it
becomes a live liquidity and routing dependency rather than the requested
public on-chain funded order.

### Evaluation

- **Seller offline before buyer:** no; a seller node or swap service must be
  reachable to negotiate current channel/on-chain state.
- **Unknown buyer later:** yes through a later interactive routed swap, not
  through a fixed public seller UTXO.
- **Who spends:** channel peers and HTLC success/timeout branches under the
  current commitment transaction; a swap's on-chain legs use their specified
  keys and hashlock.
- **Pre-existing material:** funded channels or on-chain liquidity, current
  commitment signatures, revocation/HTLC keys, payment hash, and live routing
  messages.
- **Disappearance:** timeout recovery exists if monitoring and relay remain
  available; stale-state and channel-close rules are separate operational
  obligations.
- **Fee bump:** anchors, package relay, and commitment/HTLC fee rules apply, but
  depend on the exact channel format and relay environment.
- **Reorg:** channel funding, close, and HTLC evidence can rewind; disclosed
  preimages and revoked-state knowledge do not.
- **Vision key:** none is inherently required, but a Vision-hosted swap service
  would become a live liquidity/liveness dependency and must not be described
  as the strong public-order profile.

### Result

Useful later as a separate adapter profile, not proof of the strong v1.1
requirement.

## 13. Candidate J — Vision co-signer, federation, or secret service

### Evaluation

- **Seller offline before buyer:** yes only by delegating buyer selection or
  secret release to the service.
- **Unknown buyer later:** the service can select one, but its behavior is a
  trust assumption rather than a Bitcoin-enforced assignment.
- **Who spends:** a Vision key that signs alone spends unilaterally; a required
  co-signer can veto; a federation spends at its threshold; a bearer-secret
  service enables whoever obtains `S`.
- **Pre-existing material:** service or federation keys/policies, seller
  delegation, recovery transactions, and possibly `S`.
- **Disappearance:** service disappearance can delay settlement until refund;
  threshold loss or collusion can strand or steal funds depending on policy.
- **Fee bump:** the online service can re-sign only within its delegated power;
  offline recovery still requires fixed sponsorship or fee ladders.
- **Reorg:** service decisions and leaked secrets cannot be undone when chain
  evidence rewinds, creating the same cross-chain hazard plus trust risk.
- **Vision key:** yes. Unilateral keys have custody; required co-signers have
  veto and often counterparty-selection authority; federations add collusion
  assumptions.

### Result

Rejected. No Vision-controlled key or secret service is required by the
selected model.

## 14. BTC refund and claim fee bumping

Fee strategy is part of safety, not an implementation detail.

### Funding transaction

The seller is online while constructing the buyer-bound funding transaction and
can choose a current feerate or opt into RBF. The buyer treats every mempool
version as provisional. If funding is replaced, its txid/outpoint and every
dependent claim/refund artifact change. The seller must not disappear until
the final funding outpoint is confirmed and matching recovery artifacts exist.

### Offline fixed-output refund

The preferred research candidate is a pre-signed Taproot refund using
`SIGHASH_ALL|SIGHASH_ANYONECANPAY`:

- `ALL` commits every refund output, so a sponsor cannot redirect seller funds;
- `ANYONECANPAY` permits an external sponsor to append one or more confirmed
  inputs;
- the sponsor adds no output, so the entire added input value raises the fee;
- the seller input's outpoint, amount, script, sequence, transaction version,
  locktime, and fixed outputs remain signed under BIP 341; and
- no sponsor receives custody or can make the refund valid before CLTV.

This is intentionally fee-inefficient because the sponsor input is donated
entirely to fees. Exact vectors and policy tests are required before approval.

Fallbacks requiring separate review are:

1. a bounded ladder of `SIGHASH_ALL` refund variants with identical seller
   destination and increasing fees; a malicious relayer can choose the highest
   shared fee, so the maximum is a griefing bound;
2. a fixed seller output plus a seller-owned CPFP child, which does not help
   while the seller key is offline; and
3. version-3/TRUC plus a Pay to Anchor output and one-parent/one-child package
   relay. Bitcoin Core implements TRUC and P2A policy, but relay policy is not a
   Bitcoin consensus guarantee and heterogeneous peers/miners must be tested.

The buyer claim can use the same fixed-output sponsorship pattern. Bob may sign
the claim transaction before knowing `S`: the Tapscript signature commits the
transaction and tapleaf, while the preimage is supplied later as a witness
element. After `S` appears, any relayer can assemble and submit the fixed
claim without changing Bob's destination.

### Deadline race

After `T_btc`, a valid buyer claim and seller refund can race if `S` is known.
The protocol therefore requires reveal and buyer-claim broadcast well before
the refund height, with a separately measured fee and reorg safety margin.

## 15. Reorganization analysis

1. **Funding reorg before VIS lock:** roll `FUNDED` back to `FUNDING`; Bob does
   not commit VIS.
2. **Funding reorg after VIS lock:** Bob's VIS remains committed while the BTC
   guarantee is temporarily absent. Confirmation thresholds and timeout margin
   reduce but cannot eliminate this cross-chain risk.
3. **Reveal transaction orphaned:** treat `S` as permanently public. An orphaned
   block, mempool relay, log, or replacement cannot make information secret
   again.
4. **VIS lock reorg after reveal:** Bob may possess both `S` and a valid BTC
   claim while Alice's VIS receipt disappears. This is the most important
   residual atomicity failure and requires conservative evidence policy.
5. **BTC claim/refund reorg:** return to `SETTLING` or `REFUNDING`, retain all
   signed bytes, fee-sponsor again if necessary, and resolve the canonical
   spend race.
6. **Deep reorg after `SETTLED`:** emit a correction event; never describe
   confirmation depth as deterministic finality.

The order reducer rewinds chain evidence. The secret-state reducer is
monotonic: `UNKNOWN -> KNOWN` never reverses.

## 16. Exact least-interactive deployed profile

The selected research target is `btc_taproot_htlc_reserved_v1`:

1. **OPEN:** Alice publishes a signed order. It is an advertisement, not a
   funded order, and the UI must say so. A staging UTXO proof is optional
   availability evidence, never a commitment.
2. **RESERVATION / FUNDING:** Bob signs a reservation containing `P_buyer` and
   Vision refund identity. Alice returns once, verifies it, builds the exact
   buyer-bound HTLC, prepares refund artifacts, and broadcasts funding.
3. **FUNDED:** the exact HTLC outpoint is canonical at the required evidence
   threshold and remains deadline-safe.
4. **BUYER_COMMITTING:** Bob signs and broadcasts the exact VIS native lock.
5. **COMMITTED:** both locks meet their evidence thresholds.
6. **SETTLING:** Alice claims VIS by revealing `S`. Alice can now disappear.
   Bob or any relayer combines `S` with Bob's fixed pre-signed BTC claim.
7. **NO REVEAL:** Bob refunds VIS at the earlier deadline; Alice refunds BTC at
   the later deadline.

This profile has two seller protocol actions after listing:

- fund BTC after reservation; and
- reveal `S` after Bob's VIS lock is committed.

One explicit human approval may authorize a local seller agent to execute both,
but the seller's agent must remain online through dual commitment. Calling that
“seller completely offline” would be inaccurate.

## 17. Future one-interaction profiles

The stronger UX remains a legitimate adapter-evolution target, not a v1.1
claim. Candidate research directions are:

- an independently proved cross-curve adaptor protocol for secp256k1 and
  Ed25519;
- a Vision-native Bitcoin header/SPV verification gate that prevents a
  preauthorized VIS claim from executing until the exact BTC commitment has
  sufficient work;
- a future deployed Bitcoin covenant/introspection primitive that safely binds
  a later counterparty; or
- a separately disclosed trust profile using threshold release/oracles, which
  would not be labeled true trustless P2P.

Native VIS `lock -> claim -> refund` state makes the Vision half cleaner, but by
itself it does not make a secret conditionally appear after Bitcoin funding.

## 18. Decision

| Workstream | Decision |
| --- | --- |
| Vision Exchange concept | **GO** |
| Signed-order/state/adapter architecture | **GO** |
| Strong BTC seller-offline-before-buyer settlement | **NO-GO** |
| `btc_taproot_htlc_reserved_v1` research and vectors | **GO** |
| Current BTC production settlement | **NO-GO** |
| Vision native exchange primitive design | **GO for specification; NO-GO for implementation** |
| Runtime, wallet exposure, public-network value | **NO-GO** |

The next proof target is the exact reserved-buyer Taproot HTLC, including
byte-level scripts, sighashes, fixed claim/refund transactions, fee
sponsorship, timeout algebra, reorg traces, and the unavoidable second seller
reveal. If a future review eliminates that reveal without adding custody or
trusted release, it must do so with a complete cryptographic protocol rather
than a service promise.
