# Vision Exchange v1.1 Design Track

- Status: feasibility research and threat-analysis only
- Date: 2026-08-14, America/New_York
- Branch: `design/vision-exchange-v1`
- Baseline: Vision-Core `origin/main` at
  `890c98a02c7147e166805fe52002d22d1fcd81f9`
- Vision Exchange concept: **GO**
- Exchange architecture research: **GO**
- Strong BTC seller-offline-before-buyer profile: **NO-GO**
- Current BTC production settlement: **NO-GO**
- Production code and value movement: **NO-GO**

This track begins the Vision Exchange v1 architecture without modifying or
activating Vision Desktop wallet authority and without adding a money-moving
path to Vision-Core.

## Product thesis

Vision Exchange is intended to be a true peer-to-peer, non-custodial exchange:

- the seller authorizes the advertised terms by signing a listing;
- the listed asset is cryptographically committed before a buyer is permitted
  to commit the counter-asset;
- the strong adapter target permits the seller to be offline when a buyer takes
  the listing, while the selected v1.1 BTC research profile honestly records
  that the seller must return after reservation;
- the buyer explicitly authorizes the purchase and commits the counter-asset;
- after both commitments exist, settlement or deterministic recovery does not
  depend on either user interface remaining open;
- Vision never receives spend authority over either principal; and
- a successful settlement pays a fully disclosed protocol fee.

The proposed first proof pair is VIS/BTC.

## Documents

- [Engineering specification](VISION_EXCHANGE_V1_ENGINEERING_SPEC.md)
- [Bitcoin settlement feasibility v1.1](BTC_SETTLEMENT_FEASIBILITY_V1_1.md)
- [VIS/BTC settlement analysis and four gates](VIS_BTC_SETTLEMENT_ANALYSIS.md)
- [Adversarial review and two-wallet prototype plan](ADVERSARIAL_REVIEW_AND_PROTOTYPE_PLAN.md)
- [Proposed engineering decision record](../DECISIONS/0011_vision_exchange_v1_implementation_gate.md)
- [Proposed reserved-buyer research decision](../DECISIONS/0012_bitcoin_reserved_htlc_research_profile.md)

## Repository isolation record

The exchange branch was created in the separate worktree
`C:\Vision\Vision-Exchange-v1-design` from freshly fetched Vision-Core
`origin/main`. No remote branch was created and nothing was pushed.

The existing worktrees were deliberately left unchanged by this track. The
initial audit and final verification distinguish concurrent release work:

- Vision-Core `C:\Vision\vision-core\vision-core` remained on
  `desktop-private-api-bind` at `6a065df8206b50874029a27ee2b54dffae5e3cdd`,
  with pre-existing modifications to `src/config/settings.rs` and `src/main.rs`
  and pre-existing untracked `data/`;
- Vision Desktop `C:\Vision\Vision-Desktop` was initially audited on
  `feat/frozen-core-artifact-admission` at
  `90a0d593c53ca321a4cd18b9ae909716f17f9eaf`. That separate release track
  independently advanced to
  `dbff0517780a584958577166be90c572be0c4c92` (`Admit frozen wallet-compatible
  Core artifact`). At the v1.1 final audit it contains concurrent release-track
  changes across Core admission documentation, configuration, and Rust files,
  plus untracked admission/core-job artifacts; the exchange track made no
  Desktop edit or Git operation; and
- the Desktop production wallet gates remained closed: no wallet command or
  permission is exposed, independent-review constants remain false, and frozen
  Core artifact admission remains the next release gate.

## v1.1 feasibility result

The current system does not satisfy two indispensable conditions:

1. Vision-Core supports account-based `cash::transfer`, but no consensus
   lock/claim/refund primitive that can cryptographically commit the buyer's
   VIS and recover it after a deadline.
2. A standard Bitcoin HTLC can safely bind a funded output to a *known* buyer,
   but a public listing funded before an unknown buyer exists cannot later bind
   that fixed output to the buyer while the seller remains offline. The v1.1
   candidate comparison finds no deployed construction that closes this gap
   without theft authority, a trusted key or oracle, or later seller action.

The least-interactive deployed research profile is:

```text
signed OPEN advertisement
  -> buyer reservation with BTC claim key
  -> seller funds buyer-bound BTC HTLC
  -> buyer locks VIS
  -> seller reveals after dual commitment
  -> fixed BTC claim, or deterministic refunds if no reveal
```

This requires two seller protocol actions after listing: funding after the
buyer is known and revealing the secret after both assets are committed. A
single explicit human approval could authorize a local seller agent to perform
both, but that agent must remain online through dual commitment. No
Vision-controlled key gains spend or release authority.

There is also no literally irreversible point on either proof-of-work chain.
The protocol can define evidence thresholds and economic deadlines, but
Vision-Core explicitly permits a strictly higher-work reorganization at any
depth. That policy must be reflected honestly in states and user language.

Design, model checking, vectors, read-only adapters, and regtest/devnet
simulation may continue. Production transaction construction, signing,
broadcast, Core consensus changes, wallet exposure, fee activation, and
mainnet/testnet value movement remain prohibited until the four gates in the
settlement analysis are independently approved.
