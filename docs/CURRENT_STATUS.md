# Current Status

## Status Date

2026-08-21, America/New_York.

This file distinguishes the immutable v1.0.4 release tag from the current
authoritative `main` development baseline. They must not be conflated.

## Authoritative Release

- Release: Vision-Core Consensus v1.0.4
- Tag: `vision-core-consensus-v1.0.4`
- Commit: `b874d73cbdf60657334b62c867ed7f18b80a186b`
- Tree: `d650bb3419db56cce9e1d789611763e5cb4cbc26`
- Authoritative public branch: `origin/main`

The only source delta from v1.0.3 to v1.0.4 is a deterministic correction to P2P watchdog recovery test infrastructure. It does not change runtime consensus, networking behavior, proof of work, VisionX, mining, persistence, API behavior, or protocol compatibility.

Historical tags remain immutable. `vision-core-consensus-v1.0.3` and `vision-core-alpha-rc2` continue to identify `6a065df8206b50874029a27ee2b54dffae5e3cdd`. The prior public main state is preserved at `archive/main-pre-v103-032a0f2`.

## Current Development Line

- Active compatibility branch: `dev/wallet-core-compatibility-v104`
- Vision Desktop compatibility base and current fetched `origin/main`:
  `b7e06e119e3e2db289a044827b3b731aa0e6668d`
- Compatibility-base tree: `662eb6caf2460562c18b8d6da0886aa3e335fbe3`
- Wallet compatibility implementation commit:
  `95308079618cd62990a39a601662bda13753e7ce`
- Wallet compatibility review-correction commit:
  `743c2771d453d6f14de4148310c2824e4b80cc0e`
- Promotion status: local and unpushed pending independent review and remote CI.

Configuration Hardening review uses short-lived per-tranche branches. Tranche
4B was reviewed through pull request #7 and promoted to `main` by normal
fast-forward. A separate documentation-only closeout commit then advanced
`main` to `c9fad4626eabb352b3f54f6a82536f5a3c7f4067` without changing source,
tests, Cargo, dependencies, or CI. The later documentation synchronization
commit `52e1aae53c6a135718f76ada48d1524d3e33a6f5`, P2P configuration hardening
commit `9a2099273127d6c8135bada8b8bab47c9190c25e`, and service startup
sequencing commit `da72260dcb9cb66971c433e05a6633a4800dfe4d` were subsequently promoted
through independent review and CI cycles. Readiness policy and design,
internet-soak characterization, block dissemination, peer discovery, session
ownership, and mining recovery were then promoted through the same isolated
review process. The documentation-only validation-report commit
`a15509ddbd8aefcc748f6774016f74f8424d5445` records the successful local
three-node rehearsal without changing runtime code. The long-lived local and
remote integration branches are synchronized with the current `main` tip.

## Current Validation Baseline

The latest published numeric release-suite baseline in the P2P internet-soak
characterization records 564 passed, 0 failed, and 1 ignored. The later
session-ownership commit `3e2b3bd8bee1df2f2d109b8bddef5ae6b1c35fc9`,
mining-recovery commit `8686bbd44689538e53020e4a3d547d57f73949be`,
and documentation report commit `a15509ddbd8aefcc748f6774016f74f8424d5445`
each passed the blocking pull-request and post-promotion release-suite jobs.
Those CI summaries did not publish a replacement numeric test count, so this
document does not infer one.

The completed three-node validation at `8686bbd` additionally records:

- three independently persisted mining nodes formed a direct mesh;
- all three miners contributed blocks and converged;
- B and C retained direct operation after seed node A stopped;
- a controlled fork resolved by cumulative work;
- all three nodes resumed mining and reconverged after persistence restart;
- fatal errors, panics, and unexpected process exits: 0;
- final cleanup found no remaining node processes or occupied node ports.

The exact results and evidence boundaries are recorded in
[THREE_NODE_MINING_RELAY_RECOVERY_VALIDATION_REPORT.md](THREE_NODE_MINING_RELAY_RECOVERY_VALIDATION_REPORT.md).

The earlier Tranche 4B persistence-sensitive evidence remains relevant to the
unchanged storage boundary: 11 focused data-directory tests, 9 storage tests,
14 bootstrap/restart tests with 1 ignored, 16 reorganization tests, 17
snapshot tests, and 10 state-root tests passed at the Tranche 4B candidate.
Those historical counts are not presented as a rerun at the current tip.

The sole ignored test is `node::bootstrap::tests::bootstrap_recovery_worker`.

These totals describe the recorded developer-line validation. They are not copied forward as proof for a later commit; any changed candidate requires fresh validation.

The local Vision Desktop wallet compatibility candidate records 580 passed,
0 failed, and 1 ignored in the full locked release suite, plus 21 settings,
4 startup, 7 API-state, 6 read-only API, 22 transaction, 43 VisionX, and 1
focused watchdog test. The candidate declares wallet API schema version `3`
independently of the Core package version and makes `VISION_HTTP_PORT` strict
and loopback-only. Promotion and CI remain pending; these results do not
describe `origin/main` until the candidate is reviewed and promoted.

## Warning Baseline

- Tranche 2 baseline: 58 normal-target warnings and 34 test-target warnings.
- Current P2P hardening baseline: 57 normal-target warnings and 29 test-target warnings.
- Formatting baseline: clean.
- Clippy: intentionally non-blocking while classified debt remains.

The three-warning reduction in the test target occurred during the approved
Tranche 3A/3B cleanup. Those tranches removed genuinely unused
test-infrastructure and in-memory state-model code and restored the omitted
single-block cumulative-work test to the discovered test inventory. The normal
binary warning count remained 58 because the removed findings were specific to
test or test-expanded compilation. This is a measured baseline transition, not
an unexplained recount or authorization for further warning removal.

The later reduction from 31 to 30 test-target warnings was first recorded by
the Configuration Hardening characterization baseline. Its deterministic
settings/runtime tests made one previously dead test-expanded path reachable;
no lint suppression or production-code removal produced that reduction.

The later P2P hardening work reduced the baseline from 58/30 to 57/29 by
activating the previously unused outbound-peer target. No lint suppression was
added, and the transition is recorded in
[P2P_INTERNET_SOAK_CHARACTERIZATION.md](P2P_INTERNET_SOAK_CHARACTERIZATION.md).

Warnings have been classified. The totals are not blanket authorization to delete code or suppress diagnostics.

## Completed Engineering Tranches

### Developer Foundation

- developer-facing README and engineering documentation;
- architecture, API, configuration, contribution, security, and consensus policy;
- exact Rust 1.97.1 toolchain declaration;
- package and runtime identity aligned with v1.0.4;
- corrupted source-documentation encoding repaired;
- baseline build and release-test CI.

### Formatting and Warning Baseline

- isolated repository-wide Rust formatting;
- removal of unambiguous unused imports and test mutability;
- updated temporary-directory handling;
- trivial test-only Clippy cleanup;
- documented compiler and Clippy baseline;
- blocking formatting check.

### Dead Code Classification

- 48 ledger entries classified by ownership and risk;
- historical compatibility and consensus-sensitive items protected;
- public, planned, and uncertain items frozen;
- ChainState mempool fields referred to a separate persistence/state-model audit.

### Dead Code Cleanup

- obsolete bootstrap test helper removed;
- unused `NodeHarness::api_addr` removed;
- `#[test]` restored on `cumulative_work_single_block`;
- four unread, non-persisted ChainState mempool fields removed in one isolated commit;
- focused, release, VisionX, persistence, restart, reorganization, snapshot, and state-root validation completed.

### Configuration Hardening

- current configuration and runtime-thread behavior characterized before
  behavior changes;
- source-neutral typed settings translation seam introduced without changing
  configuration behavior;
- invalid `TOKIO_WORKER_THREADS` values now fail before Tokio runtime
  construction with an actionable structured error;
- missing runtime-thread configuration retains logical-CPU selection;
- positive integer runtime-thread configuration remains accepted;
- Tranche 3 commit `cbaf619b5420ee90c4b8dedb208699566cf0e182`
  passed pull-request CI and post-promotion `main` CI before the short-lived
  review branch was retired.
- Tranche 4A commit `8089c046bc7193ac1863b81e7502c0808769b7a3`
  characterized existing `VISION_DATA_DIR` behavior and established the
  approved persistence-sensitive policy without changing runtime behavior;
- Tranche 4B commit `b23ca0c53706c095acb0dd48b5ab5593166ac8ab`
  validates the effective data directory before storage initialization,
  rejects explicitly invalid or unusable locations without fallback, reports
  the effective location, and preserves valid paths and the existing
  `chain.db` layout;
- Tranche 4B passed pull-request CI run `30588116415` and post-promotion
  `main` CI run `30590200588` before its short-lived review branch was retired.
- P2P configuration boundary hardening commit
  `9a2099273127d6c8135bada8b8bab47c9190c25e` preserves the permissive
  private-peer default when omitted, accepts only explicit `true` or `false`,
  distinguishes an explicitly empty seed list from an omitted one, rejects
  malformed non-empty seed input during configuration loading, and requires
  advertised host and port to be supplied together;
- service startup sequencing commit
  `da72260dcb9cb66971c433e05a6633a4800dfe4d` binds the P2P listener before
  detaching its task, treats P2P and API bind failures as startup failures, and
  emits `[NODE] All services started` only after both required listeners bind;
- seed reachability remains outside startup-readiness policy: dialing may fail
  after local startup without redefining chain or listener readiness.
- readiness and health-state policy is approved and documented without yet
  implementing the typed runtime model or HTTP surfaces;
- accepted blocks are relayed through bounded existing P2P messages and stale
  mining jobs are cancelled after peer tip advancement;
- handshake-time peer exchange and supervised dialing can form direct
  non-seed sessions;
- automatic P2P port mode derives a stable local port from the routed IP while
  leaving public-address discovery, firewall, and NAT traversal to operators;
- concurrent peer sessions retain independent ownership so closing one session
  does not tear down another live session for the same peer;
- miners resume after announced recovery once canonical convergence permits;
- the local three-node mining, relay, seed-independence, partition-recovery,
  and full persistence-restart rehearsal passed at `8686bbd`.

## Remaining Technical Debt

- invalid P2P ports and several non-P2P scalar settings can still silently fall
  back to defaults or disabled values; the wallet compatibility candidate
  makes `VISION_HTTP_PORT` strict and fail-closed;
- `VISION_CONFIG` is documented but not implemented;
- `VISION_MINING_THREADS` is parsed but not consumed;
- private-peer policy still defaults permissive when omitted, now as an
  explicit preserved policy rather than an invalid-value fallback;
- HTTP error envelopes and status semantics outside the versioned wallet
  boundary remain inconsistent;
- `/peers` remains a stub;
- no OpenAPI document exists, and APIs outside the Vision Desktop wallet
  boundary do not yet have a declared versioning policy;
- the Core router has no built-in authentication or TLS;
- peer persistence ownership is unresolved;
- transaction-gossip deduplication ownership is unresolved;
- mining statistics and threading interfaces remain unsettled;
- one bootstrap/recovery test remains ignored;
- compiler and Clippy warning debt remains classified but unresolved;
- node deployment, backup, recovery, upgrade, and monitoring runbooks are incomplete.

## Frozen Ledger Items

The remaining [DEAD_CODE_LEDGER.md](DEAD_CODE_LEDGER.md) entries are intentionally frozen. No removal is currently authorized for:

- dormant consensus or protocol features;
- historical VisionX or VPoW compatibility;
- public façades pending a Rust library API decision;
- near-term planned APIs;
- test support that characterizes security or consensus behavior;
- uncertain ownership items;
- persistence or state-model items without dedicated audit evidence;
- historical economics or compatibility constants.

Frozen means preserved pending a design or owner decision. It does not mean the item is permanently required or already approved for implementation.

## Unresolved Owner Decisions

This is the central register of unresolved owner decisions. Detailed context
remains in the linked policy or ledger.

| ID | Owner Decision Required | Controlling context |
| --- | --- | --- |
| OD-01 | Select an authoritative repository license and effective scope. | [LICENSE_DECISION_REQUIRED.md](LICENSE_DECISION_REQUIRED.md) |
| OD-02 | Select and maintain an authoritative private security-reporting channel. | [SECURITY.md](../SECURITY.md) |
| OD-03 | Decide whether Vision-Core exposes a supported third-party Rust library API. | [DEAD_CODE_LEDGER.md](DEAD_CODE_LEDGER.md) |
| OD-04 | Select GitHub Action pinning, dependency-update cadence, and supply-chain review policy. | [ROADMAP.md](ROADMAP.md) |
| OD-05 | Authorize any additional dead-code removal and resolve the ownership questions grouped in the frozen ledger. | [DEAD_CODE_LEDGER.md](DEAD_CODE_LEDGER.md) |
| OD-06 | Define consensus or protocol activation and upgrade governance before any redesign. | [CONSENSUS_BOUNDARIES.md](CONSENSUS_BOUNDARIES.md) |
| OD-07 | Define genesis modification, new-network, coexistence, and migration policy. | [CONSENSUS_BOUNDARIES.md](CONSENSUS_BOUNDARIES.md) |
| OD-08 | Define database schema versioning, migration, downgrade, and rollback policy. | [CONSENSUS_BOUNDARIES.md](CONSENSUS_BOUNDARIES.md) |
| OD-09 | Resolve configuration-file precedence and operator migration details within Configuration Hardening. | [CONFIGURATION.md](CONFIGURATION.md) |
| OD-10 | Choose the recovery method for a failed candidate after authoritative-branch promotion. | [RELEASE_PROCESS.md](RELEASE_PROCESS.md) |
| OD-11 | Define emergency chain and database incident-recovery authority and procedures. | [ENGINEERING_PLAYBOOK.md](ENGINEERING_PLAYBOOK.md) |
| OD-12 | Approve the exact scope and compatibility classification of the planned Vision-Core v1.1.0 milestone. | [ROADMAP.md](ROADMAP.md) |

## Current Consensus Design Review: Strict Height v1.6-r2 / r5 Correction

The original review reproduced `[0,2]`, `[0,1,1]`, greater-work reorganization
to `[0,100,1]`, index-resolution panic, and debug extreme-height arithmetic
panic, then returned **REVISE AND RE-REVIEW** with three blocking HIGH findings.

R1 closed database migration and mechanical downgrade at design level. Its
independent re-review reran the original model at 15/15 and an extended model
at 30 pass/1 fail. The remaining failure was substantive: the exhaustive graph
allowed halt/recovery only from `ACTIVE`, contradicting the mandatory
partial-launch halt rehearsal. R1 therefore also received **REVISE AND
RE-REVIEW**.

V1.6-r2 adds legal, origin-bound halt, evidence, abort, correction, return, and
resume paths from `STAGED`, `PARTIAL_LAUNCH`, and `ACTIVE`. It also resolves the
pre-open/post-open database-check ordering and the directive-channel threshold,
and prescribes raw Git/export hashing to avoid checkout-EOL ambiguity. The
independent r2 re-review approved the exact design at `06445a8` for post-review
owner acceptance with 64/64 independent model vectors passing and no open
Critical or High finding. The signed census
has advanced through read-only local inventory and owner classification: 4,110 Core-style database
directories, 45 legacy database files, and 248 binaries were enumerated and
hashed without opening a database; no strict store or active node listener was
found. The owner identifies themself as the sole software custodian and states
that every known chain was development, test, qualification, or soak material,
none represented real user value, and the wallet never had send capability.
The one offline USB legacy copy remains unmounted and unhashed. Independent
census review reproduced 39/39 checks and accepted that limitation as explicit
and non-blocking. Owner/operator and repository-owner signatures verify. A
fresh independent reviewer reproduced 32/32 final-signature checks and the
39/39 census checks, supplied a valid reviewer signature, and recommended
closure. Owner-controlled import verification passed, so `SH16-005` is
**CLOSED — COMPLETE THRESHOLD; NOT WAIVED**. The owner then accepted the exact
r2 design for design governance. That acceptance does not authorize
implementation.

The owner subsequently authorized an r3 correction candidate for the remaining
MEDIUM/LOW findings. Independent review of commit `8dcea05`, tree `9eb9c49`,
returned **REVISE AND RE-REVIEW** with two MEDIUM findings and one LOW finding:
the authority chain still named r2 documents as normative, capacity accounting
omitted evidence/filesystem overhead and post-copy measurements, and the final
rename lacked a containing-directory durability barrier. `SH16-R2-014` and
`015` closed; `016` was locally corrected but remained blocked by the authority
split.

The r4 correction object is commit
`bb54376cbe8846666ba6689e88816a85cfe03ee7`, tree
`38bc9386d85bf169bfb64f8b6a2c069057c25fe8`. Its raw-input manifest passes
29/29; the preserved r2 model passes 64/64, r3 owner model 50/50, unchanged r3
independent model 54/54 on the corrected text, and expanded r4 owner model
75/75. Independent r4 review closed capacity and durability but returned
**REVISE AND RE-REVIEW** because the exchange index still exposed the
byte-preserved r2 rollout as the generic current plan. That index and the old
rollout were omitted from the r4 manifest/model.

The r5 correction object is commit
`412a4f17e2eb6de23505e1bc16c66f986066ea34`, tree
`b4981205be247e3e8e5c7d918b69693b623bcec7`. It changes only navigation and
review coverage: current index navigation selects the normative r3 rollout;
every indexed r2 rollout, downgrade, and incident link is labeled
historical/non-governing; and the 47-input manifest/model includes both the
index and preserved historical rollout. Fresh independent review returned
**APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE**, with a 27/27 fresh
authority model and every retained model passing. `SH16-R4-020` is closed and
no Critical, High, Medium, or Low finding remains open in r5 scope. On
`2026-08-21`, the owner accepted the exact r5 commit/tree for design governance
only. The accepted r2 object and rejected r3/r4 review evidence remain
unchanged. Neither the independent approval nor owner acceptance itself
authorizes implementation or a downstream action. On `2026-08-21`, the owner
separately authorized implementation-plan boundaries 1–13 and 16–18 against
baseline `65978a013ea96d4deaa186fd8f1cceba1adb08d0`. Migration boundaries
14–15, merge, release, deployment, and downstream work remain unauthorized.

A partial local implementation candidate now contains the primary consensus
gate, defensive reorganization/mining/restart checks, protocol identity,
canonical signature primitives, incident-state primitives, and independent
vectors. Strict startup and schema-2 persistence are deliberately unwired: the
accepted design does not freeze the exact schema-2 key/value contract,
control-object fields/signature envelopes, or reviewed Windows/Linux filesystem
adapter profiles required to implement them without making a new design
choice. The local candidate still follows the legacy data-directory startup
path and is not runnable or promotable as strict Core.

Independent implementation review returned one HIGH and two MEDIUM findings.
The HIGH startup-recovery finding is corrected at source commit `524b5b6`:
asymmetric tip metadata and orphaned legacy chain evidence now fail closed.
The numbered 1–18 implementation plan, verbatim owner authorization, exact
commit-to-boundary/stop map, and a 2/2 raw SHA-256 authority manifest are bound
at `b934f56`.

The original physical host was disqualified from consensus qualification after
temporary uncommitted diagnostics caught three changed bits in an immutable
cached VisionX dataset and the Windows System log disclosed 38 WHEA corrected
memory machine-check events. Those diagnostics were removed and no VisionX
code changed. Fresh independent R2 re-review then reproduced the exact
candidate at commit `493afb34591736ab22c49941db6a40a4777f8af8`, tree
`5430aedfa43f8ebb2898a765f0517c27e6d175a0`, on separate physical hardware.
The complete serial release suite passed 609 with 0 failed and 1 ignored, all
focused tests passed, both raw-Git manifests reproduced, and `SH16-IR1-001`
through `003` closed with no new open finding. On `2026-08-21`, the owner
accepted that exact R2 correction checkpoint. The acceptance does not claim a
complete v1.6 implementation or authorize another implementation, migration,
merge, tag, release, deployment, or downstream action.

Implementation acceptance, migration, release-Core merge, deployment, VIS
timelocks, and Vision Exchange production remain **NO-GO**. The passing
independent r2/r5 reviews remain design evidence, not implementation approval.

See [ADR 0016](DECISIONS/0016_strict_parent_relative_height.md) and the
[r2 independent review closeout](exchange/VISION_STRICT_HEIGHT_V1_6_R2_REVIEW_CLOSEOUT.md).
The exact r2 owner disposition is in the
[post-review owner acceptance](exchange/VISION_STRICT_HEIGHT_V1_6_R2_POST_REVIEW_OWNER_ACCEPTANCE.md),
the r3 rejection is recorded in the
[r3 independent disposition](exchange/VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_REVIEW_DISPOSITION.md),
the r4 rejection is recorded in the
[r4 independent disposition](exchange/VISION_STRICT_HEIGHT_V1_6_R4_INDEPENDENT_REVIEW_DISPOSITION.md),
and the indexed-authority correction is in the
[r5 review response](exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R5.md)
and [r5 independent package](exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R5.md).
The exact independent approval is recorded in the
[r5 independent disposition](exchange/VISION_STRICT_HEIGHT_V1_6_R5_INDEPENDENT_REVIEW_DISPOSITION.md).
The binding owner disposition is recorded in the
[r5 post-review owner acceptance](exchange/VISION_STRICT_HEIGHT_V1_6_R5_POST_REVIEW_OWNER_ACCEPTANCE.md).
The bounded authorization, local commits, validation, stop condition, and next
review requirements are recorded in the
[implementation status R2](exchange/VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_STATUS_R2.md).
The binding correction-checkpoint disposition is recorded in the
[implementation R2 post-review owner acceptance](exchange/VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_R2_POST_REVIEW_OWNER_ACCEPTANCE.md).
The census evidence, owner testimony, completed signature threshold, and
remaining downstream boundaries are recorded in the
[census execution status](exchange/VISION_STRICT_HEIGHT_V1_6_CENSUS_EXECUTION_STATUS.md)
and [signature-gate closeout](exchange/VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md).

## Current Work: Distributed-Network Validation

Configuration Hardening through service startup sequencing is promoted. The
active integration line is `dev/p2p-session-stability-v104`, synchronized with
`main`. Vision-Core has moved from configuration-boundary work into targeted
distributed-network validation. This status does not classify Vision-Core as
generally production-ready or Internet-soak validated.

The readiness and health-state policy is approved in
[ADR-0009](DECISIONS/0009_readiness_health_state_policy.md) and formalized in
[READINESS_HEALTH_MODEL_DESIGN.md](READINESS_HEALTH_MODEL_DESIGN.md). It defines
role-aware liveness, readiness, degradation, versioned operational surfaces,
and diagnostic retention/redaction. It authorizes design only; no typed
readiness model, readiness route, setting, or runtime behavior has been
implemented by that approval.

The next operational milestone is the documented four-computer, 48-hour
Internet soak: two physical laptops and two virtual machines, with all four
nodes mining and one node serving only as the initial seed. The successful
local three-node rehearsal is a prerequisite, not WAN or endurance evidence.
The soak must independently validate NAT and firewall setup, direct non-seed
peer discovery, block contribution from every miner, convergence, restart
recovery, and bounded resource growth.

Remaining hardening scope includes:

- replacing silent parsing fallback with typed, actionable validation;
- reconciling the undocumented or unimplemented `VISION_CONFIG` behavior;
- resolving `VISION_MINING_THREADS`;
- validating miner identity and addresses at startup;
- retaining the now-explicit private-peer default while improving operator
  diagnostics;
- documenting accepted values and operator migration.

No later implementation tranche is authorized by this status record. New
runtime work requires explicit owner authorization. Each behavior change
requires its own isolated commit, applicable focused and full validation,
short-lived review branch, pull-request CI, promotion gate, and documentation
closeout.

## 2026-08-04 Internet Dry-Run Finding

The first real Internet connectivity audit connected an exact-tree Linux node
to the public seed successfully, but higher-work recovery remained at height 1.
The seed was at height 3055 and continued mining. Recovery repeatedly failed
with `unexpected block reply: AnnounceBlock`.

Exact-source characterization found that catch-up sent `GetBlock` and required
the very next message to be `Block`, even though the full-duplex session could
legitimately deliver a block announcement first. This made recovery depend on
network message arrival order.

The isolated branch `fix/p2p-sync-interleaved-announcement`, based on
`c141bb83cc307fedd6d73ee8fd86af6185799e5d`, contains a corrective candidate:

- `b3e8331` deterministically reproduces the failure;
- `0ba3c43` retains the outstanding block request while servicing supported
  asynchronous control traffic;
- `3890e19` covers announcement, ping, and height traffic before the requested
  block.

The candidate does not change protocol identity, message encoding, block
acceptance, cumulative-work fork choice, proof of work, VisionX, persistence,
state roots, APIs, or configuration. It is not promoted or released. It must
complete the P2P/synchronization, watchdog, multi-node, VisionX, and locked
release gates plus review and CI before any four-node clock begins. The
decision is recorded in
[ADR-0010](DECISIONS/0010_sync_control_message_interleaving.md).
