# 0013: Native VIS Swap Primitive Specification

- Status: Proposed
- Scope: Vision Exchange v1.2 documentation and consensus-design gate

## Context

The reserved-buyer Bitcoin research profile needs the buyer's VIS to be
cryptographically committed after the seller funds a buyer-bound BTC HTLC.
Current Vision consensus has only account balances, nonces, and
`cash::transfer`; it has no native conditional lock, claim, or refund state.
Desktop must not simulate consensus custody or remain online as a settlement
dependency.

The source audit also found that an explicit non-genesis
`header.number == parent.number + 1` assertion was not visible in block
acceptance. Height-based spending cannot be proposed for implementation until
that behavior is independently characterized and, if absent, separately fixed
through the consensus release process.

## Proposed decision

1. Continue the native VIS primitive as a documentation and adversarial-review
   project only.
2. Specify `swap::lock`, `swap::claim`, and `swap::refund` as consensus methods
   with fixed binary argument encodings and an active-lock map committed by a
   versioned state root.
3. Bind each lock to the current chain domain, owner key and nonce, order
   context, fixed beneficiary, exact principal, SHA-256 hashlock, and absolute
   Vision refund height.
4. Permit any submitter to trigger claim or refund and pay its own ordinary
   chain fee, while consensus sends the full principal only to the recorded
   beneficiary or owner.
5. Define claim as valid only for `h_created < h < T_vis` and refund as valid
   only for `h >= T_vis`.
6. Give no Vision-controlled key, coordinator, relayer, wallet, or operator
   custody, redirection authority, settlement veto, or principal fee claim.
7. Keep protocol revenue outside this primitive. Exact ordinary fee constants
   and accounting remain unresolved.
8. Mark `VIS-HEIGHT-01` as an implementation blocker and require a separate
   consensus characterization before relying on height.
9. Treat activation height, protocol compatibility, database migration,
   snapshot schema, governance, downgrade, and rollback as owner decisions.
10. Keep consensus code, wallet exposure, public-network testing, protocol
    fees, and value movement **NO-GO**.

## Consequences

- VIS commitment becomes an explicit candidate consensus object instead of a
  Desktop convention.
- The principal has only two destinations, with mutually exclusive height
  windows and permissionless liveness.
- Active locks must participate in block execution, state roots, snapshots,
  restart, reorg replay, and resource accounting.
- A coordinated hard fork would be required; this record does not accept or
  schedule one.
- A public preimage remains known after an orphaned claim, so cross-chain reorg
  asymmetry survives the native primitive.
- VIS/BTC deadlines can be risk-budgeted, but ordinary proof-of-work HTLCs do
  not prove atomicity for every possible pair of histories.
- Candidate vectors now make byte-level disagreement visible before code.

## Evidence

- [Native VIS Swap Primitive v1.2](../exchange/VISION_NATIVE_SWAP_PRIMITIVE_V1_2.md)
- [Native VIS v1.2 Test Vectors](../exchange/VISION_NATIVE_SWAP_V1_2_TEST_VECTORS.md)
- [VIS/BTC Timeout Algebra v1.2](../exchange/VIS_BTC_TIMEOUT_ALGEBRA_V1_2.md)
- [Bitcoin Reserved-Buyer HTLC Research Profile](0012_bitcoin_reserved_htlc_research_profile.md)
- [Vision Exchange v1 Implementation Gate](0011_vision_exchange_v1_implementation_gate.md)
