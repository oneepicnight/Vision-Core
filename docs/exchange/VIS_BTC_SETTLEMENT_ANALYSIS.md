# VIS/BTC Settlement Analysis

- Status: Draft cryptographic feasibility assessment
- Date: 2026-08-14
- Production recommendation: **NO-GO**

> v1.1 note: this document records the original strong-profile gate analysis.
> The subsequent comparison of deployed constructions and the reserved-buyer
> HTLC research profile are in
> [BTC Settlement Feasibility v1.1](BTC_SETTLEMENT_FEASIBILITY_V1_1.md). The
> strong seller-offline-before-buyer conclusion remains NO-GO.

## 1. Repository-supported facts

### Vision

At baseline `890c98a02c7147e166805fe52002d22d1fcd81f9`, Vision is an
account-based chain with Ed25519 account keys, per-sender nonces, exact `u128`
balances, and canonical `cash::transfer`. A transaction signs the complete
bincode envelope with `sig` cleared. Stateful execution validates nonce,
balance, transfer amount, and fee, then commits balances and nonces through the
state root. Reorganization reconstructs and re-executes that state.

There is no implemented consensus object or method for:

- hash-locked balance commitment;
- absolute or relative transaction expiry;
- unique exchange `order_id` state;
- permissionless claim by preimage;
- fixed-destination refund after height;
- conditional protocol-fee distribution; or
- Bitcoin header/proof verification.

Adding any of those changes transaction validity, state, state-root input,
persistence/restart, reorganization, serialization, and likely P2P/API
compatibility. Under [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md), that is
consensus-sensitive work requiring an activation and compatibility design plus
explicit owner approval before implementation.

### Bitcoin

The deployed Bitcoin baseline has the primitives needed for an HTLC *after the
buyer key is known*: Taproot/Tapscript, `OP_SHA256`, signature checks, and
absolute or relative timelocks. Relevant primary specifications are
[BIP 65](https://github.com/bitcoin/bips/blob/master/bip-0065.mediawiki),
[BIP 112](https://github.com/bitcoin/bips/blob/master/bip-0112.mediawiki),
[BIP 341](https://github.com/bitcoin/bips/blob/master/bip-0341.mediawiki), and
[BIP 342](https://github.com/bitcoin/bips/blob/master/bip-0342.mediawiki).
Bitcoin Core records those deployments in its
[BIP implementation status](https://github.com/bitcoin/bitcoin/blob/master/doc/bips.md).

Proposed mechanisms sometimes invoked to reduce interactivity are not an
approved baseline. `SIGHASH_ANYPREVOUT` remains Draft in
[BIP 118](https://github.com/bitcoin/bips/blob/master/bip-0118.mediawiki), and
`OP_CHECKTEMPLATEVERIFY` remains Draft in
[BIP 119](https://github.com/bitcoin/bips/blob/master/bip-0119.mediawiki).
Neither may be assumed available, and neither by itself supplies a safe
unknown-buyer transfer.

## 2. Exact known-buyer BTC mechanism

If Bob's 32-byte x-only claim public key is known before Alice funds, a
reviewable candidate is a P2TR output with an unspendable internal key and two
Tapscript leaves.

Claim leaf, schematic script:

```text
OP_SIZE 32 OP_EQUALVERIFY
OP_SHA256 <H> OP_EQUALVERIFY
<P_bob> OP_CHECKSIG
```

Refund leaf, schematic script:

```text
<T_btc> OP_CHECKLOCKTIMEVERIFY OP_DROP
<P_alice> OP_CHECKSIG
```

Where:

- `H = SHA256(S)` for a uniformly random 32-byte preimage `S`;
- `P_bob` is Bob's fixed BTC claim key;
- `P_alice` is Alice's fixed BTC refund key; and
- `T_btc` is an absolute block-height refund deadline.

The final bytecode, minimal pushes, leaf order, internal-key construction,
control blocks, sighash modes, address encoding, dust policy, transaction
weight, and golden vectors require Bitcoin-specialist review. The internal key
must have no known discrete logarithm; otherwise it creates an undisclosed key
path that bypasses claim/refund terms.

Alice funds the exact P2TR script, waits for the required canonical evidence,
and prepares a fixed refund transaction spending the refund leaf after
`T_btc`. That refund transaction must use an absolute `nLockTime` compatible
with `T_btc` and a non-final input sequence as required by CLTV semantics. Bob
prepares a fixed claim transaction paying only Bob and requiring `S` plus
Bob's signature. A relayer can broadcast an already signed fixed transaction
but cannot alter its outputs.

Refund fee-bumping is unresolved. A fixed pre-signed refund can become
uneconomic or non-relayable later. Any use of anchor outputs, CPFP packages,
multiple fee variants, unusual sighash flags, or third-party fee inputs needs
its own pinning and theft analysis.

This construction proves commitment only for a known buyer. It does not prove
the product thesis.

## 3. Why the seller-offline public listing is blocked

At listing time Alice must fund a fixed Bitcoin output. For a safe successful
spend, that output must restrict the BTC to Bob. But Bob and `P_bob` do not yet
exist.

The alternatives fail as follows:

1. **Hashlock without a buyer key.** Anyone learning `S` can redirect the BTC.
   Alice already knows `S`, so the seller can take both VIS and BTC. A relayer
   holding `S` can do the same.
2. **Any witness-supplied key.** If the script does not commit to the key, an
   attacker supplies its own key and valid signature after learning `S`.
3. **Seller pre-signature with `SIGHASH_NONE`.** Once released, the holder can
   choose outputs. Requiring a second arbitrary signer does not identify Bob;
   the holder can generate that key.
4. **Seller signature committing to outputs.** It safely fixes a destination,
   but Bob's destination is unknown at listing, so Alice must return online.
5. **Coordinator-held secret or signature.** Confidential release may improve
   user experience, but the coordinator becomes a trusted settlement actor
   able to misrelease, withhold, or sometimes redirect value. That is outside
   the stated true-P2P thesis.
6. **Pre-generated buyer key handed to Bob.** Alice knows the private key and
   can steal the claim. Secure transfer would require another trusted or novel
   cryptographic system.
7. **Current Bitcoin covenant/introspection.** The deployed baseline cannot
   later mutate a committed Taproot tree or constrain arbitrary outputs using
   a buyer identity learned after funding. Proposed opcodes are not an
   available production dependency.
8. **Scriptless adaptor swap.** Bitcoin Taproot uses secp256k1 Schnorr while
   Vision transaction authority is Ed25519. A cross-curve adaptor construction
   with verifiable secret linkage, offline preauthorization, extraction
   safety, nonce safety, refund behavior, and independent peer-reviewed
   implementation has not been selected or defended. Treating ordinary
   single-curve adaptor intuition as sufficient would be unsafe.

This is the central blocker: standard script can give Alice an offline refund
or bind a claim to a known Bob, but it cannot take a funded unknown-buyer offer
and later bind its principal to Bob without new interaction, trusted release,
or a separately defensible cryptographic primitive.

## 4. Proposed VIS-side mechanism, not authorized

If the Bitcoin gate were resolved, the corresponding Vision primitive would
need consensus state similar to:

```text
SwapLockV1 {
  order_id,
  buyer,
  seller_recipient,
  buyer_refund_recipient,
  gross_amount,
  protocol_fee_amount,
  protocol_fee_policy,
  hashlock,
  created_height,
  refund_height,
  status
}
```

Required state transitions:

- `exchange::lock`: signed by the buyer; atomically debit gross VIS plus normal
  transaction fee; create the unique `order_id`; fail without mutation if the
  identifier exists or any invariant fails.
- `exchange::claim`: permissionless submission of `S`; verify
  `SHA256(S) == hashlock`; atomically mark claimed; pay the fixed seller net
  amount and fixed protocol fee; never pay the caller.
- `exchange::refund`: permissionless after `refund_height`; atomically mark
  refunded; return the entire unclaimed principal to the fixed buyer refund
  address; no protocol fee.

Claim and refund must be mutually exclusive under block execution and reorg.
The record must participate in deterministic state-root encoding, snapshots,
restart reconstruction, branch execution, reorganization disconnect/reconnect,
and transaction lookup. Method/version activation, historical nodes, old
databases, serialization, fee recipient governance, miner fees, and denial of
service limits are unresolved owner decisions.

The desired ordering is:

```text
T_vis_refund < T_btc_refund
T_btc_refund - T_vis_refund >= worst-case reviewed cross-chain safety margin
```

Alice must reveal `S` by claiming VIS before the earlier VIS refund. Bob then
has the remaining margin to claim BTC before Alice's later BTC refund.

Permissionless submission fixes offline UI dependence only after a safe
preimage-release mechanism exists. Publishing `S` at listing would let Bob
take BTC without committing VIS. Giving `S` to a hosted service reintroduces a
trusted release decision.

## 5. Exact commit and settlement points

There is no literally irreversible point in the current design. Both chains
use proof-of-work, and Vision permits a strictly higher-work reorganization at
any depth.

The protocol can define two operational points:

1. **Dual-commit point:** both exact locks are canonical at their signed
   evidence thresholds, unspent/active, and all deadline safety margins still
   pass. This enters `COMMITTED`; it is not final.
2. **Reveal point:** `S` first appears in a valid canonical claim path. This
   starts `SETTLING` and makes the counter-chain claim possible. It is the
   economic point of no return if the reveal remains canonical, but it is not
   irreversible under a deep reorg.

No UI may label either point `Final`. Confirmation/work thresholds, eclipse
resistance, and deadline margins require measured chain data and an approved
risk policy rather than values guessed in this document.

## 6. Deterministic recovery path

For the known-buyer HTLC plus proposed VIS lock:

- before dual commitment, the party that committed follows its fixed refund
  path and the other party does not commit;
- after dual commitment but before reveal, Bob's VIS becomes refundable at
  `T_vis_refund`, then Alice's BTC becomes refundable at `T_btc_refund`;
- after a canonical VIS claim reveals `S`, Bob or a permissionless relayer
  broadcasts Bob's fixed signed BTC claim before `T_btc_refund`;
- after a canonical BTC claim reveals `S` first, a permissionless relayer can
  submit `exchange::claim(S)` on Vision before `T_vis_refund`; and
- after crash or absence, either wallet reconstructs state from the signed
  artifacts and both canonical chains, not from the discovery server.

Deadlines do not autonomously broadcast transactions. If every participant and
relayer is offline, funds remain locked until an authorized fixed artifact is
submitted. The refund right remains deterministic, but liveness depends on a
later broadcaster. That limitation is acceptable only if disclosed.

The recovery proof is incomplete because the seller-offline unknown-buyer
commitment and preimage-release mechanism are not solved.

## 7. Four implementation gates

| Gate | Required exact answer | Current answer | Result |
| --- | --- | --- | --- |
| Seller asset commitment | A funded BTC output that an unknown later buyer alone can claim after paying, while the seller remains offline, plus a fixed seller refund | Known-buyer Taproot HTLC is defensible; unknown-buyer binding is not | **FAIL / NO-GO** |
| Buyer asset commitment | Consensus-enforced VIS lock with unique order, hashlock, fixed claim/refund destinations, deadlines, and reorg-safe state | Vision has only `cash::transfer`; proposed `exchange::lock/claim/refund` is unimplemented and unauthorized | **FAIL / NO-GO** |
| Exact commit point | A point after which neither party can unilaterally recover while denying the other, with honest chain-finality semantics | Operational `COMMITTED` and reveal points can be defined, but neither is irreversible; thresholds/margins are undecided | **FAIL / NO-GO** |
| Deterministic recovery | Exact signed/permissionless claim and refund artifacts, deadline order, fee-bump strategy, reorg/restart proof | Skeleton exists for known-buyer HTLC; fee bump, offline reveal, unknown-buyer binding, and Vision state are unresolved | **FAIL / NO-GO** |

## 8. Recommendation and permissible next work

Do not implement or expose production exchange transaction construction,
signing, broadcast, wallet commands, protocol fees, or Vision consensus
changes.

Permissible next work is limited to:

1. obtain independent Bitcoin and applied-cryptography review of the
   unknown-buyer/offline-seller requirement;
2. decide whether to relax that requirement for a known-buyer prototype;
3. specify a proposed Vision consensus transition and activation plan on paper;
4. create golden vectors, a formal state model, and adversarial simulations;
5. implement read-only adapter parsers against Bitcoin regtest and isolated
   Vision devnet data only after review; and
6. rerun the four-gate review before any money-moving code exists.

If the seller-offline requirement remains non-negotiable and no independently
defensible construction emerges, VIS/BTC is a **NO-GO first production pair**.
