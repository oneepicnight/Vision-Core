# Vision Exchange v1.2 - VIS/BTC Timeout Algebra

- Status: Draft risk model; no production constants
- Pair: reserved-buyer BTC HTLC and native VIS swap lock
- Runtime implementation authority: none
- Cross-chain atomicity result: **UNPROVEN**

## 1. Purpose

This document composes the Bitcoin research profile
`btc_taproot_htlc_reserved_v1` with the proposed native VIS primitive. It
defines the ordering that must hold, the variables that reviewers must measure,
and the limits of any proof using two independent proof-of-work chains.

The intended path is:

```text
Alice advertises BTC
Bob reserves with BTC claim key
Alice funds buyer-bound BTC HTLC with H = SHA256(S)
Bob verifies BTC funding evidence
Bob locks VIS to Alice with the same H
Alice verifies VIS lock evidence
Alice claims VIS and reveals S
Bob or a relayer claims BTC with S
```

If Alice never reveals:

```text
Bob refunds VIS at T_vis
Alice refunds BTC later at T_btc
```

## 2. Safety ordering

The VIS refund must become available before the BTC refund with enough
real-world margin for:

1. Alice to reveal at the latest permitted VIS claim height;
2. Bob to observe the secret even if that VIS transaction is later orphaned;
3. a fixed BTC claim to enter relay;
4. Bitcoin fee sponsorship or replacement;
5. Bitcoin inclusion and the selected confidence depth; and
6. bounded observation and network delay.

The conceptual ordering is:

```text
latest safe VIS reveal
  < earliest operational VIS refund
  < latest safe BTC claim inclusion
  < earliest operational BTC refund
```

The first two boundaries are adjacent in Vision consensus:
`claim` is valid through `T_vis - 1` and refund is valid starting at
`T_vis`. The safety gap to Bitcoin must therefore be carried by the later BTC
deadline and the operational rule that Alice must not wait until the last VIS
claim block.

## 3. Variables

Heights:

| Symbol | Meaning |
| --- | --- |
| `b_f` | Bitcoin height containing the seller HTLC funding output |
| `b_obs` | Bitcoin tip observed when Bob authorizes the VIS lock |
| `b_now` | Bitcoin tip observed immediately before Alice reveals |
| `L_btc` | height-type Bitcoin CLTV operand and refund transaction `nLockTime` |
| `T_btc` | first Bitcoin block height in which that refund is consensus-final |
| `v_admit` | earliest Vision height at which Bob's signed lock can be mined |
| `v_l` | Vision height containing Bob's VIS lock |
| `v_obs` | Vision tip observed when Alice authorizes reveal |
| `T_vis` | absolute Vision refund height |

Evidence depths:

| Symbol | Meaning |
| --- | --- |
| `C_b_fund` | required BTC funding confirmations before VIS lock |
| `C_v_lock` | required VIS lock confirmations before Alice reveal |
| `C_v_claim` | displayed VIS claim confidence |
| `C_b_claim` | displayed BTC claim confidence |
| `R_b`, `R_v` | explicit BTC and VIS reorg risk budgets |

Delay budgets:

| Symbol | Meaning |
| --- | --- |
| `D_observe` | cross-chain observation and secret extraction delay |
| `D_relay_b` | BTC claim relay delay |
| `D_fee_b` | BTC fee sponsorship/rebroadcast delay |
| `D_operator` | wallet or local-agent reaction allowance |
| `D_cross_chain_margin` | explicit allowance for calibration and operational error |

Policy parameters `p_b` and `p_v` select the stated quantile confidence for
Bitcoin and Vision. They are never implied consensus probabilities.

For a height-type CLTV refund with `nLockTime = L_btc`, CLTV permits equality
but Bitcoin's transaction-finality comparison is strict. The candidate model
therefore uses `T_btc = L_btc + 1` as the first includable refund block. This
off-by-one rule must be frozen against the selected Bitcoin Core version in
script and transaction vectors; adapters must not treat the script operand and
first refund block as the same quantity.

Block-production risk functions:

- `Q_b_low(n, p)`: lower `p`-quantile elapsed time for Bitcoin to produce
  `n` blocks; this models unusually fast BTC progress;
- `Q_b_high(n, p)`: upper `p`-quantile elapsed time for Bitcoin to produce
  `n` blocks; this models slow claim confirmation; and
- `Q_v_high(n, p)`: upper `p`-quantile elapsed time for Vision to produce
  `n` blocks; this models slow progress to the VIS reveal boundary.

These are measured risk-policy inputs, not consensus constants or guarantees.

## 4. Derived windows

At Bob's VIS-lock authorization, set `v_admit` to the next candidate Vision
height. Because an eventual `v_l >= v_admit` leaves no more Vision time than
this estimate, it is conservative for the slow-Vision side of the inequality:

```text
N_b_available = T_btc - b_obs
N_v_window    = T_vis - v_admit
```

Let `M_v_reveal` be the number of Vision blocks reserved between the seller's
operational reveal cutoff and `T_vis`. Alice's software refuses to reveal at
or after:

```text
V_reveal_stop = T_vis - M_v_reveal
```

The latest operational reveal is intentionally earlier than the last
consensus-valid reveal. This is a wallet/adapter safety policy, not a different
consensus boundary.

The Bitcoin claim budget is:

```text
B_claim_budget =
    D_observe
  + D_relay_b
  + D_fee_b
  + Q_b_high(C_b_claim + R_b, p_b)
```

The conservative time to reach the Vision reveal cutoff is:

```text
V_to_reveal_stop =
  Q_v_high(N_v_window - M_v_reveal, p_v)
```

## 5. Lock-time admission inequality

Before Bob signs the VIS lock, the adapter requires:

```text
Q_b_low(N_b_available, p_b)
  >
    D_operator
  + V_to_reveal_stop
  + B_claim_budget
  + D_cross_chain_margin
```

Interpretation:

- the left side is a conservative estimate of how soon Bitcoin might reach its
  refund height;
- the right side is a conservative estimate of how late Vision might reach the
  seller reveal cutoff plus the time Bob needs to claim BTC; and
- `D_cross_chain_margin` absorbs calibration error and operational variance.

If the inequality fails, Bob must not lock VIS. Alice must instead replace or
refund the BTC HTLC and create a new order with a later Bitcoin deadline.

The BTC funding evidence must also have at least `C_b_fund + R_b` canonical
depth. Once the VIS lock is mined, its actual `v_l` replaces `v_admit` in all
later calculations; a delayed inclusion can only shorten the Vision window.

## 6. Reveal-time inequality

Immediately before Alice releases `S`, the adapter re-observes both chains and
requires:

```text
v_obs < V_reveal_stop

Q_b_low(T_btc - b_now, p_b)
  >
    B_claim_budget
  + D_cross_chain_margin
```

It also requires:

- the exact BTC funding outpoint remains canonical and unspent;
- its confidence remains at least `C_b_fund + R_b`;
- the exact VIS lock remains canonical and active;
- its confidence remains at least `C_v_lock + R_v`;
- lock amount, beneficiary, hashlock, owner, and `T_vis` still match;
- no canonical or pending VIS refund exists; and
- the Bitcoin claim artifact and fee-sponsorship path are locally complete.

Failure causes no reveal. The protocol proceeds toward refunds.

## 7. Why heights alone do not prove ordering

`T_btc > T_vis` is dimensionally meaningless because the heights belong to
different chains. Multiplying by target block intervals gives an estimate, not
a consensus guarantee.

Neither proof-of-work chain gives a deterministic lower or upper wall-clock
bound for producing a chosen number of blocks:

- Bitcoin can progress unusually quickly or stall;
- Vision can progress unusually quickly or stall;
- hash rate and difficulty can change;
- Vision block timestamps are monotonic but may be up to the configured future
  allowance and are not a safe cross-chain clock; and
- censorship and reorganization can consume an otherwise adequate window.

Therefore the inequalities express a selected probability and operational risk
budget. They cannot prove atomicity for all possible histories. A production
claim must state the selected quantiles, observation source, calibration
window, and residual probability of timeout inversion.

## 8. Secret-reveal asymmetry

Alice cannot wait for `C_v_claim` confirmations before Bob learns `S`.
The preimage is visible when the claim enters a public mempool or block. Bob can
then use it on Bitcoin even if the VIS claim is later censored, replaced,
orphaned, or removed by a higher-work reorganization.

Consequently:

- `C_b_fund` and `C_v_lock` reduce pre-reveal commitment risk;
- `C_v_claim` measures displayed confidence after reveal but cannot gate
  Bob's knowledge;
- a VIS-lock reorg after reveal can leave Bob able to claim BTC while Alice's
  VIS payout disappears; and
- confirmation policy reduces this risk but no ordinary HTLC construction
  removes it.

This is the central reason cross-chain atomicity remains **UNPROVEN**.

## 9. Protocol transition obligations

| Exchange transition | Required evidence | Refusal or recovery |
| --- | --- | --- |
| `OPEN -> BUYER_COMMITTING` | signed order, live reservation, Bob's BTC claim key | reservation expires without principal movement |
| `BUYER_COMMITTING -> COMMITTED` (BTC leg) | canonical buyer-bound BTC HTLC, exact script/outpoint/value, `C_b_fund`, viable fee/refund artifacts | Alice refunds BTC at `T_btc` |
| `COMMITTED` (VIS leg) | lock admission inequality, exact active VIS lock to Alice, same `H`, `C_v_lock` | Bob refunds VIS at `T_vis`; Alice later refunds BTC |
| `COMMITTED -> SETTLING` | reveal-time inequality and both canonical commitments | withhold `S`; use both refund paths |
| `SETTLING -> SETTLED` | canonical VIS claim reveals `S`; fixed BTC claim confirms | reconcile reorgs; rebroadcast while each spend remains valid |
| `COMMITTED -> REFUNDING` | reveal cutoff passed or safety check failed | never reveal; refund VIS, then BTC |

The adapter must persist every artifact needed for either terminal path before
it reports the corresponding commitment complete. UI availability is not a
settlement dependency after dual commitment; an independently restarted
wallet or watchtower-like agent may reconstruct and rebroadcast fixed artifacts.

## 10. Reorganization response matrix

| Event | Secret known? | Required response |
| --- | --- | --- |
| BTC funding reorg before VIS lock | no | refuse the VIS lock |
| BTC funding reorg after VIS lock but before reveal | no | withhold `S`; drive VIS refund |
| VIS lock reorg before reveal | no | withhold `S`; Alice later refunds BTC |
| VIS claim enters public relay then reorgs | yes | treat `S` as permanently public; rebroadcast VIS claim and assume Bob can claim BTC |
| BTC claim reorg before `T_btc` | yes | rebroadcast and fee-sponsor the fixed claim |
| BTC claim reorg at/after seller refund eligibility | yes | claim and refund may race; outcome follows Bitcoin consensus ordering |
| VIS refund reorg | no, absent other disclosure | rebroadcast when eligible; re-evaluate canonical lock state |

No user-facing state may move backwards from `SECRET_EXPOSED` to
`SECRET_PRIVATE`, even when the transaction that first exposed the secret is
no longer canonical.

## 11. Parameter-selection procedure

Before any simulation profile is accepted, reviewers must:

1. select explicit `p_b`, `p_v`, `R_b`, and `R_v` risk budgets;
2. derive block-production distributions from a declared observation window;
3. measure relay, observation, fee-bump, restart, and operator delays;
4. include a documented cross-chain calibration margin;
5. solve both admission inequalities for the proposed deadlines;
6. stress the result against faster Bitcoin and slower Vision histories;
7. repeat after material hash-rate, difficulty, relay, or fee-market change;
8. expose the residual failure probability rather than saying atomic; and
9. fail closed when measurements are stale, missing, or inconsistent.

Target block times alone are insufficient inputs. A deadline profile is an
adapter policy version and must be recorded with every order.

## 12. Illustrative arithmetic vector

The following values exercise the formulas only. They are **not production
recommendations** and make no empirical claim about either chain:

```text
b_obs = 900,000             T_btc = 900,144
v_l = 2,000,000             T_vis = 2,002,880
M_v_reveal = 240

Q_b_low(144, p_b) = 72,000 seconds
Q_v_high(2,640, p_v) = 52,800 seconds
B_claim_budget = 10,800 seconds
D_operator = 1,800 seconds
D_cross_chain_margin = 3,600 seconds
```

The admission right side is `69,000` seconds, so this synthetic vector passes
by `3,000` seconds. If the conservative Bitcoin lower bound drops to `68,999`
seconds, it fails closed. At reveal time, if `20,000` seconds remain to the
conservative Bitcoin refund boundary and the claim budget plus margin is
`14,400` seconds, reveal may proceed only while `v_obs < 2,002,640` and every
chain-evidence check also passes.

## 13. Deterministic recovery paths

Before secret disclosure, recovery is deterministic in authorization but not
in wall-clock completion:

- Bob can recover the entire VIS principal at or after `T_vis`;
- Alice can recover the BTC HTLC at or after `T_btc`; and
- neither path grants a Vision operator, coordinator, or relayer custody.

After disclosure, Bob has the BTC claim secret and Alice has submitted the VIS
claim. Both spends remain subject to inclusion, censorship, fees, and reorgs.
The construction gives each party a valid cryptographic path; it cannot promise
that independent proof-of-work histories will always select the economically
fair pair of outcomes.

## 14. Unresolved proof obligations

The following remain mandatory before production code:

- independently validate the Bitcoin script, sighash, refund, and fee-bump
  artifacts from the v1.1 research profile;
- resolve the Vision height-continuity prerequisite identified in the native
  primitive specification;
- specify empirical quantile estimation and stale-data rules;
- prove bounded censorship and reorg assumptions are stated, not hidden;
- model adversarial secret propagation across mempools and orphaned blocks;
- demonstrate restart recovery with both UIs absent;
- test deadline inversion under accelerated Bitcoin and stalled Vision; and
- obtain independent consensus, Bitcoin, cryptographic, and economic review.

## 15. v1.2 conclusion

| Question | Result |
| --- | --- |
| Can deadlines be expressed coherently? | **YES** |
| Can adapters fail closed before secret reveal? | **YES, as a design** |
| Is recovery authorization non-custodial? | **YES** |
| Do target block intervals prove safety? | **NO** |
| Does an ordinary HTLC remove post-reveal reorg asymmetry? | **NO** |
| Is cross-chain atomicity proven for all histories? | **NO** |
| Are production constants selected? | **NO** |
| Production implementation | **NO-GO** |

The algebra is useful because it makes assumptions measurable and refusal
conditions explicit. It does not upgrade a probabilistic cross-chain protocol
into deterministic atomic settlement.
