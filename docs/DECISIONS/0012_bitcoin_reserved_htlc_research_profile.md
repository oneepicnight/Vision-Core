# 0012: Bitcoin Reserved-Buyer HTLC Research Profile

- Status: Proposed
- Scope: Vision Exchange v1.1 Bitcoin feasibility and OPEN-to-COMMITTED model

## Context

The strong product target asks a BTC seller to fund a public listing, go
completely offline before an unknown buyer exists, and still guarantee that
only the eventual buyer can claim. Deployed Bitcoin scripts and sighash modes
cannot add an unknown buyer key to an already funded output. Bearer hashlocks,
witness-supplied keys, unconstrained pre-signatures, or Vision-controlled
release keys introduce theft, redirection, custody, or trusted outcome
authority. Two-party, DLC, adaptor, and Lightning constructions require a known
counterparty or additional interaction and assumptions.

## Proposed decision

1. Mark the strong seller-offline-before-buyer BTC profile **NO-GO**.
2. Keep the Vision Exchange concept and signed-order, reducer, recovery,
   privacy, threat-model, fee, and settlement-adapter architecture **GO** for
   research.
3. Select `btc_taproot_htlc_reserved_v1` as the next documentation, vector,
   model, and worthless-regtest target only.
4. In that profile, `OPEN` is a signed advertisement, not a funded order. A
   buyer reservation supplies the Bitcoin claim key; the seller then creates
   the exact buyer-bound Taproot HTLC. The buyer may commit VIS only after that
   outpoint is canonically verified as `FUNDED`.
5. Record two seller protocol actions after listing: buyer-bound BTC funding
   and, after dual commitment, the VIS claim that reveals the hashlock secret.
   One human approval may authorize a local seller agent to perform both, but
   the agent must remain available through dual commitment.
6. Do not give any Vision-operated key or secret service unilateral spending,
   redirection, release, or settlement-veto authority.
7. Keep production transaction construction, wallet exposure, public-network
   broadcast, protocol fees, and real-value movement **NO-GO**.

## Consequences

- The OPEN-to-COMMITTED transition is refined without discarding the order
  network or recovery architecture.
- The research UX is list, reserve, seller commitment, buyer commitment,
  seller reveal, then permissionless claim; no-reveal follows deterministic
  VIS-then-BTC refunds.
- A seller staging UTXO may demonstrate availability but is not a funded order
  and remains spendable by the seller.
- Pre-signed fixed-output claim/refund fee sponsorship, timeout algebra, and
  reorganization traces require byte-level vectors and independent review.
- A reorganization can roll back chain evidence but cannot make a disclosed
  secret unknown again; cross-chain atomicity retains residual reorg risk.
- Native Vision `lock -> claim -> refund` semantics remain a separate
  consensus specification project and gain no implementation authority here.
- Future deployed Bitcoin primitives or an independently defensible
  cross-curve protocol may introduce a stronger adapter without changing the
  exchange philosophy.

## Evidence

- [Bitcoin Settlement Feasibility v1.1](../exchange/BTC_SETTLEMENT_FEASIBILITY_V1_1.md)
- [Vision Exchange v1 Engineering Specification](../exchange/VISION_EXCHANGE_V1_ENGINEERING_SPEC.md)
- [VIS/BTC Settlement Analysis](../exchange/VIS_BTC_SETTLEMENT_ANALYSIS.md)
- [Adversarial Review and Prototype Plan](../exchange/ADVERSARIAL_REVIEW_AND_PROTOTYPE_PLAN.md)
- [Vision Exchange v1 Implementation Gate](0011_vision_exchange_v1_implementation_gate.md)
