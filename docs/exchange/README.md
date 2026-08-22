# Vision Exchange / Vision-Core Strict Height v1.6-r5 Design Track

- Status: exact r2 design and exact r5 correction owner-accepted for design
  governance; census gate closed without waiver; implementation unauthorized
- Date: 2026-08-21, America/New_York
- Strict-height revision branch: `design/vision-core-strict-height-v1-6-r2`
- Rejected r3 commit/tree: `8dcea05860902dbcf7dd8eed11ce8dbedc183e8e` /
  `9eb9c49c771ddd81d49f99b7eccf7ccb70bdfc10`
- Rejected r4 commit/tree: `bb54376cbe8846666ba6689e88816a85cfe03ee7` /
  `38bc9386d85bf169bfb64f8b6a2c069057c25fe8`
- Independently approved r5 commit/tree:
  `412a4f17e2eb6de23505e1bc16c66f986066ea34` /
  `b4981205be247e3e8e5c7d918b69693b623bcec7`
- Baseline: Vision-Core `origin/main` at
  `890c98a02c7147e166805fe52002d22d1fcd81f9`
- Vision Exchange concept: **GO**
- Exchange architecture research: **GO**
- Strong BTC seller-offline-before-buyer profile: **NO-GO**
- Reserved-buyer BTC research profile: **PROMISING, UNPROVEN**
- Native VIS settlement primitive specification: **GO for review**
- Cross-chain atomicity: **UNPROVEN**
- Production code and value movement: **NO-GO**
- Vision block-height characterization: **OUTCOME C**
- Located preserved-chain height compatibility: **PASS**
- Height activation design: **GO for owner and independent review**
- Height-dependent VIS implementation: **NO-GO**
- Authoritative lineage investigation: **RESOLVED — separate obsolete testnets**
- Strict parent-relative height design: **EXACT R5 CORRECTION INDEPENDENTLY APPROVED AND OWNER-ACCEPTED FOR DESIGN GOVERNANCE**
- R2 independent adversarial re-review: **PASS — APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**
- R3 correction re-review: **REVISE AND RE-REVIEW**
- R4 correction re-review: **REVISE AND RE-REVIEW**
- R5 correction re-review: **PASS — APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE**
- Post-review owner acceptance: **COMPLETE FOR EXACT R2 DESIGN AND EXACT R5 CORRECTION**
- Strict-height consensus implementation: **NO-GO**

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
- [Native VIS settlement primitive v1.2](VISION_NATIVE_SWAP_PRIMITIVE_V1_2.md)
- [Native VIS candidate vectors](VISION_NATIVE_SWAP_V1_2_TEST_VECTORS.md)
- [VIS/BTC timeout algebra v1.2](VIS_BTC_TIMEOUT_ALGEBRA_V1_2.md)
- [Consensus time/height characterization v1.3](VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md)
- [Core height compatibility and activation v1.4](VISION_HEIGHT_COMPATIBILITY_ACTIVATION_V1_4.md)
- [Height database migration and reindex v1.4](VISION_HEIGHT_MIGRATION_REINDEX_V1_4.md)
- [Height activation adversarial test plan v1.4](VISION_HEIGHT_V1_4_ADVERSARIAL_TEST_PLAN.md)
- [Authoritative lineage report v1.5](VISION_AUTHORITATIVE_LINEAGE_REPORT.md)
- [Early-chain comparison v1.5](VISION_EARLY_CHAIN_COMPARISON.md)
- [Lineage evidence manifest v1.5](VISION_LINEAGE_EVIDENCE_MANIFEST.md)
- [Strict-height consensus specification v1.6](VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
- [Strict-height adversarial matrix v1.6](VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
- [Current normative strict-height rollout and recovery plan v1.6-r3](VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md)
- [Historical/non-governing strict-height rollout and recovery plan v1.6-r2](VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md)
- [Strict-height database migration protocol v1.6-r1](VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md)
- [Historical/non-governing strict-height downgrade prevention v1.6-r2](VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R2.md)
- [Historical/non-governing strict-height incident response runbook v1.6-r2](VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R2.md)
- [Strict-height network/database census v1.6-r1](VISION_STRICT_HEIGHT_V1_6_NETWORK_CENSUS_ATTESTATION_R1.md)
- [Strict-height review response v1.6-r1](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R1.md)
- [Strict-height review response v1.6-r2](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R2.md)
- [Strict-height post-review owner acceptance v1.6-r2](VISION_STRICT_HEIGHT_V1_6_R2_POST_REVIEW_OWNER_ACCEPTANCE.md)
- [Strict-height review response v1.6-r3](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R3.md)
- [Strict-height r3 independent disposition](VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_REVIEW_DISPOSITION.md)
- [Strict-height review response v1.6-r4](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R4.md)
- [Strict-height r4 independent disposition](VISION_STRICT_HEIGHT_V1_6_R4_INDEPENDENT_REVIEW_DISPOSITION.md)
- [Strict-height review response v1.6-r5](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R5.md)
- [Strict-height r5 independent disposition](VISION_STRICT_HEIGHT_V1_6_R5_INDEPENDENT_REVIEW_DISPOSITION.md)
- [Strict-height post-review owner acceptance v1.6-r5](VISION_STRICT_HEIGHT_V1_6_R5_POST_REVIEW_OWNER_ACCEPTANCE.md)
- [Strict-height implementation authority plan v1](VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_AUTHORITY_PLAN_V1.md)
- [Strict-height implementation scope map r2](VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_SCOPE_MAP_R2.md)
- [Strict-height implementation status r2](VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_STATUS_R2.md)
- [Strict-height implementation r2 post-review owner acceptance](VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_R2_POST_REVIEW_OWNER_ACCEPTANCE.md)
- [Strict-height implementation r2 authority manifest](review/VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_R2_AUTHORITY_SHA256.txt)
- [Strict-height implementation r2 review-input manifest](review/VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_R2_REVIEW_INPUT_SHA256.txt)
- [Strict-height independent re-review package v1.6-r2](VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R2.md)
- [Strict-height independent re-review package v1.6-r3](VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R3.md)
- [Strict-height independent re-review package v1.6-r4](VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R4.md)
- [Strict-height independent re-review package v1.6-r5](VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R5.md)
- [Strict-height downgrade prevention v1.6-r3](VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md)
- [Strict-height incident response runbook v1.6-r3](VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md)
- [Strict-height independent review closeout v1.6-r2](VISION_STRICT_HEIGHT_V1_6_R2_REVIEW_CLOSEOUT.md)
- [Strict-height census execution status](VISION_STRICT_HEIGHT_V1_6_CENSUS_EXECUTION_STATUS.md)
- [Strict-height census owner/operator worksheet](VISION_STRICT_HEIGHT_V1_6_CENSUS_OWNER_WORKSHEET.md)
- [Strict-height owner/operator testimony](VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_TESTIMONY.md)
- [Strict-height census independent-review instructions](VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_REVIEW_INSTRUCTIONS.md)
- [Strict-height census owner-signing handoff](VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNING_HANDOFF.md)
- [Strict-height census signature-gate closeout](VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md)
- [Strict-height census independent-review report](review/VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_REVIEW_REPORT.md)
- [Strict-height census review findings](review/VISION_STRICT_HEIGHT_V1_6_CENSUS_REVIEW_FINDINGS.md)
- [Strict-height census verification evidence](review/VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_VERIFICATION_EVIDENCE.md)
- [Strict-height final signature review instructions](review/VISION_STRICT_HEIGHT_V1_6_FINAL_SIGNATURE_REVIEW_INSTRUCTIONS.md)
- [Strict-height final signature read-only verifier](review/VISION_STRICT_HEIGHT_V1_6_FINAL_SIGNATURES_INDEPENDENT_VERIFICATION.py)
- [Initial independent review report](review/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEW_REPORT.md)
- [R1 independent re-review report](review/VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_REREVIEW_REPORT.md)
- [R2 owner design-model evidence](review/VISION_STRICT_HEIGHT_V1_6_R2_OWNER_MODEL_EVIDENCE.md)
- [R2 owner design model](review/strict_height_r2_design_conformance_model.ps1)
- [R3 owner design-model evidence](review/VISION_STRICT_HEIGHT_V1_6_R3_OWNER_MODEL_EVIDENCE.md)
- [R3 owner design model](review/strict_height_r3_design_conformance_model.ps1)
- [R3 reviewed-input SHA-256 manifest](review/VISION_STRICT_HEIGHT_V1_6_R3_REVIEW_INPUT_SHA256.txt)
- [R3 independent re-review output](review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_REREVIEW_REPORT.md)
- [R3 independent findings](review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_REREVIEW_FINDINGS.md)
- [R4 owner design-model evidence](review/VISION_STRICT_HEIGHT_V1_6_R4_OWNER_MODEL_EVIDENCE.md)
- [R4 owner design model](review/strict_height_r4_design_conformance_model.ps1)
- [R4 reviewed-input SHA-256 manifest](review/VISION_STRICT_HEIGHT_V1_6_R4_REVIEW_INPUT_SHA256.txt)
- [R4 independent re-review output](review/r4-review-v1/VISION_STRICT_HEIGHT_V1_6_R4_INDEPENDENT_REREVIEW_REPORT.md)
- [R4 independent findings](review/r4-review-v1/VISION_STRICT_HEIGHT_V1_6_R4_REREVIEW_FINDINGS.md)
- [R5 owner design-model evidence](review/VISION_STRICT_HEIGHT_V1_6_R5_OWNER_MODEL_EVIDENCE.md)
- [R5 owner design model](review/strict_height_r5_design_conformance_model.ps1)
- [R5 reviewed-input SHA-256 manifest](review/VISION_STRICT_HEIGHT_V1_6_R5_REVIEW_INPUT_SHA256.txt)
- [R5 independent re-review output](review/r5-review-v1/VISION_STRICT_HEIGHT_V1_6_R5_INDEPENDENT_REREVIEW_REPORT.md)
- [R5 independent findings](review/r5-review-v1/VISION_STRICT_HEIGHT_V1_6_R5_REREVIEW_FINDINGS.md)
- [R5 fresh independent authority model](review/r5-review-v1/VISION_STRICT_HEIGHT_V1_6_R5_INDEPENDENT_MODEL.ps1)
- [R2 independent re-review report](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_REREVIEW_REPORT.md)
- [R2 independent findings](review/VISION_STRICT_HEIGHT_V1_6_R2_REREVIEW_FINDINGS.md)
- [R2 independent model evidence](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL_EVIDENCE.md)
- [R2 independent model](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1)
- [R2 reviewed-input SHA-256 manifest](review/VISION_STRICT_HEIGHT_V1_6_R2_REVIEW_INPUT_SHA256.txt)
- [Proposed engineering decision record](../DECISIONS/0011_vision_exchange_v1_implementation_gate.md)
- [Proposed reserved-buyer research decision](../DECISIONS/0012_bitcoin_reserved_htlc_research_profile.md)
- [Proposed native VIS primitive decision](../DECISIONS/0013_native_vis_swap_primitive_specification.md)
- [Proposed block-height characterization decision](../DECISIONS/0014_vision_block_height_characterization.md)
- [Proposed height compatibility and activation decision](../DECISIONS/0015_vision_height_compatibility_activation.md)
- [Revised strict parent-relative height design decision](../DECISIONS/0016_strict_parent_relative_height.md)

## v1.6-r2 strict-height re-review baseline

v1.5 resolved the apparent historical-lineage conflict. The preserved
37,015-block database is an obsolete pre-rebuild Vision Node testnet, while the
legacy block-9 checkpoint came from the separate synthetic Constellation v3
testnet. Neither is modern Vision-Core production history. Modern Core import
of the old testnet remains untested, but is not a strict-height blocker unless
the project separately chooses to support that import.

The v1.6 proposal therefore replaces v1.4's checkpoint-anchored activation
shape for modern Core. In a new incompatible validator/network epoch, every
non-genesis block is unconditionally required to equal its verified parent
number plus one using checked arithmetic. The rule is enforced in unified block
acceptance before PoW, state execution, work eligibility, or persistence, and
is repeated defensively during reorg and database preflight.

Because the proposal applies from the first child of modern Core genesis, it
does not trust a candidate number for activation and does not add checkpoint
finality. The first independent review reproduced the defect and returned
**REVISE AND RE-REVIEW** with three blocking HIGH findings. The r1 correction
closed migration and mechanical downgrade at design level, but its re-review
found one remaining HIGH: the exhaustive incident graph lacked legal halt and
recovery from `STAGED` and `PARTIAL_LAUNCH`. R2 adds those origin-bound paths,
clarifies one-channel safety versus two-channel enable authority, and separates
pre-open filesystem checks from post-open schema/key checks. Independent r2
review approved the exact design at
`06445a8` for post-review owner acceptance with 64/64 independent vectors and
zero open Critical or High findings. Read-only local discovery and sole-owner
testimony now classify every known database as non-value-bearing development,
test, qualification, or soak material. The frozen response and census now have
verified owner/operator and repository-owner signatures, while the offline USB
limitation remains exactly as independently accepted and all 39 evidence-review
checks remain passed. A fresh independent reviewer reproduced the final
signature checks at 32/32 and the census evidence at 39/39, added a valid
detached reviewer signature, and recommended closure. Owner-controlled import
verification passed, so `SH16-005` is closed without waiver. The owner accepted
the exact r2 design, then authorized an r3 correction candidate. Independent
r3 review closed `SH16-R2-014` and `015` but returned **REVISE AND RE-REVIEW**
for a split authority chain, incomplete evidence-capacity/post-copy accounting,
and missing final-rename/directory durability. The r4 object closed capacity
and durability, but independent review found that this index still exposed the
historical r2 rollout as generic/current authority. The r5 object points current
navigation to the normative r3 rollout, classifies every indexed r2 control as
historical/non-governing, and includes both this index and the byte-preserved
historical rollout in its manifest/model. Fresh independent r5 review approved
the exact commit/tree for post-review owner acceptance, closed `SH16-R4-020`,
and reported zero open severity findings. The owner then accepted that exact
r5 commit/tree for design governance only. Consensus code, migration, protocol
changes, height-dependent assets, and production Exchange remain **NO-GO**.

## v1.4 compatibility and activation result

A read-only scan of a copied preserved legacy database reconstructed 37,015
canonical blocks through parent hashes. The chain runs continuously from 0
through 37,014, and every child number equals its parent's number plus one. An
earlier 20,857-block database is an exact prefix. The located preserved history
therefore contains no observed block that a strict parent-height rule would
invalidate.

The preserved lineage does not match the height-9 bootstrap checkpoint baked
into tagged legacy v1.0.4 and the current legacy source snapshot. They share
genesis but diverge after it, so release provenance and authoritative-chain
selection remain explicit owner decisions.

The validator population is not uniform. Tagged legacy Vision Node releases
enforce sequential height during reorg but not ordinary direct extension; a
current untracked legacy source snapshot contains a strict rule; and rebuilt
Vision-Core releases omit the rule. Current rebuilt Core uses an exact protocol
4 handshake, while the legacy line uses protocol 2 and a different message
shape. This limits ordinary peering but does not activate a consensus rule.

The recommended review profile anchors activation to an exact approved
checkpoint hash. The first child and every descendant must derive height from
the verified parent, and no canonical reorg may cross the checkpoint. A new
protocol epoch isolates old validators, while a parent-hash-based preflight and
staged reindex protect existing databases. No exact checkpoint, protocol
number, rollout, schema, or implementation is authorized yet.

The compatibility investigation is **GO** and the checkpoint-anchored design is
**GO for review**. Consensus implementation, height-dependent VIS assets, and
production Exchange remain **NO-GO**.

## v1.3 consensus-height result

`VIS-HEIGHT-01` is now characterized as **Outcome C**. Current Core does not
require a non-genesis block number to equal its parent's number plus one.
Controlled valid-PoW probes on the release baseline and current `origin/main`
produced malformed canonical sequences through direct extension and reorg.

The result does not authorize a fix. Continuous height would tighten consensus
validity and requires separate history, compatibility, activation, downgrade,
rollback, and independent-review decisions. Native VIS settlement remains
reviewable documentation, while height-dependent implementation and production
Exchange remain **NO-GO**.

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

## v1.2 native VIS result

The candidate native primitive removes the Vision-side custody ambiguity. Bob
would sign one consensus lock that removes an exact VIS principal from liquid
balance. Before the refund height, the exact SHA-256 preimage can send the full
principal only to Alice; from the refund height onward, the full principal can
return only to Bob. Any participant or relayer may submit either trigger and
pay its own chain fee. No Vision-controlled key exists in the authorization
graph.

The proposal freezes fixed binary method arguments, chain-bound lock IDs,
exclusive claim/refund height windows, active-lock state, state-root v2,
snapshot and restart requirements, reorg reconstruction, wallet recovery, and
candidate vectors. It is a hard-fork design, not implementation authority.

Two gates prevent consensus work:

1. **VIS-HEIGHT-01:** v1.3 characterization proved Outcome C: non-genesis
   block height is not required to be continuous with its parent. A separate
   consensus compatibility and activation decision is now required.
2. Exact fee accounting, activation, protocol compatibility, migration,
   downgrade, and rollback policy remain unresolved owner decisions.

The combined VIS/BTC timeout algebra can make risk budgets and refusal
conditions explicit, but chain heights have no deterministic cross-chain time
ordering. Secret disclosure is permanent even when the VIS claim that exposed
it is reorganized away. Cross-chain atomicity therefore remains **UNPROVEN**,
and production remains **NO-GO**.

| v1.2 workstream | Decision |
| --- | --- |
| Exchange thesis and order network | **GO** |
| Unknown-buyer prefunded BTC | **NO-GO** |
| Reserved-buyer BTC profile | **GO for further research** |
| Native VIS primitive specification | **GO for independent review** |
| Candidate encodings and vectors | **GO for independent reproduction** |
| VIS height prerequisite | **BLOCKED** |
| Cross-chain atomicity | **UNPROVEN** |
| Consensus, wallet, or production implementation | **NO-GO** |
