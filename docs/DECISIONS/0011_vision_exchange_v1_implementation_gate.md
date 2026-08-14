# 0011: Vision Exchange v1 Implementation Gate

- Status: Proposed
- Scope: VIS/BTC exchange design and implementation boundary

## Context

Vision intends to support non-custodial peer-to-peer exchange in which a seller
funds and authorizes a listing, may go offline before a buyer appears, and does
not return to approve settlement. After both principals are committed, fixed
settlement or recovery should not depend on either UI remaining online.

Current Vision consensus supports `cash::transfer` but no hash-locked
lock/claim/refund state. A conventional Bitcoin HTLC can bind to a known buyer,
but a Bitcoin output funded before an unknown buyer exists cannot later add the
buyer's claim key while the seller remains offline. Bearer hashlocks and
trusted secret/signature release do not meet the stated safety and trust model.

## Proposed decision

Keep Vision Exchange v1 in design, formal-model, vector, and isolated
regtest/devnet work until independent review approves all four exact gates:

1. seller BTC commitment for an unknown later buyer with offline seller;
2. buyer VIS consensus commitment;
3. precise economic commit/reveal point with honest reorg semantics; and
4. deterministic settlement/refund recovery including fee and restart policy.

Do not add production exchange transaction construction, signing, broadcast,
wallet exposure, protocol fees, or Vision consensus behavior while any gate is
unresolved.

## Consequences

- Current wallet release branches and activation gates remain independent.
- No claimed `OPEN` order may be backed only by an advertisement or indexer.
- A known-buyer HTLC prototype may characterize scripts but does not prove the
  seller-offline public-order requirement.
- Any Vision lock/claim/refund proposal is consensus-sensitive and needs a
  separate accepted decision, activation/compatibility design, vectors, and
  expanded validation.
- Confirmation thresholds are not described as deterministic finality.
- Relaxing the offline-seller requirement or accepting a trusted coordinator
  is a product/governance decision, not an implementation shortcut.

## Evidence

- [Vision Exchange v1 Engineering Specification](../exchange/VISION_EXCHANGE_V1_ENGINEERING_SPEC.md)
- [VIS/BTC Settlement Analysis](../exchange/VIS_BTC_SETTLEMENT_ANALYSIS.md)
- [Adversarial Review and Prototype Plan](../exchange/ADVERSARIAL_REVIEW_AND_PROTOTYPE_PLAN.md)
- [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
- [State-Root and Persistence Integrity](0006_state_root_and_persistence_integrity.md)
