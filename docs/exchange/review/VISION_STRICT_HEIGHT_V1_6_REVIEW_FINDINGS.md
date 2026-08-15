# Vision-Core v1.6 Independent Review Findings

Review commit: `ddb5c8ebb32fe4f6e2e2ee544bf15c2c9985a377`  
Runtime source baseline: `890c98a02c7147e166805fe52002d22d1fcd81f9`  
Review branch: `review/vision-core-strict-height-v1-6`

## SH16-001 — Safe database preflight and migration are not yet specified

- **Severity:** HIGH
- **Affected document/source:** ADR 0016, `VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md` database contract, rollout phases 2-3, `src/chain/state.rs:81-105`, `src/chain/storage.rs:118-146`, `src/node/bootstrap.rs:241-368`
- **Exact claim or defect:** The design requires an offline read-only preflight, an untouched source, a separate destination, interruption safety, and reopen equivalence, but it leaves schema and migration markers to an owner decision and defines no concrete mechanism that makes a sled source read-only. Current Core opens sled normally, trusts `meta:tip_height`, and iterates numeric indexes before authenticating a tip-hash ancestry. The design also leaves destination completeness/activation, side-block disposition, backup verification/retention, report-signing identity, and source/destination cutover unspecified.
- **Evidence:** `ChainState::open`/`open_with_genesis` call `sled::open`; no read-only open or schema version is present. `load_canon_chain` loops `0..=meta:tip_height`. The proposed documents say exact schema and migration markers remain owner decisions. Sled opening and recovery may write internal files even if application code performs no inserts, so “read-only source” cannot be inferred from the current API.
- **Consequence:** A preflight could mutate forensic evidence, an interrupted or incomplete destination could be mistaken for startable state, operators could select the wrong source/destination, and index corruption could be confused with invalid ancestry. This fails the review prohibition on ambiguous or destructive database recovery.
- **Required correction:** Specify a complete migration protocol before implementation: stopped-node exclusive ownership; byte-for-byte verified forensic copy before any sled open; preflight against the copy or a proven read-only parser; schema/network/consensus epoch identifiers; canonical tip-hash ancestry algorithm with visited-set and block-key/hash authentication; side-block retention/quarantine rules; checked cumulative-work/state/snapshot replay; destination `building/complete/activated` state machine; durable flush/close/reopen verification; atomic or explicitly operator-mediated cutover; backup restore drill and retention; signed-report trust/key policy; and fail-closed behavior for every partial state.
- **Status:** BLOCKING

## SH16-002 — Unsafe downgrade is prohibited in prose but not mechanically prevented

- **Severity:** HIGH
- **Affected document/source:** ADR 0016 compatibility/downgrade, `VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md`, rollout rollback boundaries, `src/config/constants.rs:23-42`, `src/chain/state.rs:77-105`, `src/node/bootstrap.rs:376-420`
- **Exact claim or defect:** The design says an old broad validator must never run after strict operation, yet it selects neither an incompatible database namespace/layout nor a data-directory/package boundary that an old binary cannot accidentally open. A new metadata key alone is insufficient because the existing old binary ignores unknown keys. A sequential strict chain is also within the old validator's broader accepted set.
- **Evidence:** Current Core uses the same `chain.db`, genesis, network ID, and serialized block form. Startup has no schema/consensus-epoch rejection. Protocol version protects a live strict peer connection, but it does not stop an operator from launching protocol-4 Core against strict data and then joining the broad network.
- **Consequence:** A downgrade can accept and persist malformed descendants, overwrite indexes/tip metadata, or contaminate a strict database while appearing operational. Runbook wording alone does not meet the required unsafe-downgrade boundary.
- **Required correction:** Select a mechanically isolated strict database identity before owner acceptance. At minimum use a separate strict default data root and an incompatible, fail-closed schema/epoch contract; ensure strict packaging and startup never reuse the protocol-4 path implicitly; define explicit offline export/import only through the approved preflight; and add downgrade tests proving the old binary cannot mutate or serve the strict store. Document recovery from an attempted downgrade.
- **Status:** BLOCKING

## SH16-003 — Partial-rollout and post-launch incident recovery are not operationally complete

- **Severity:** HIGH
- **Affected document/source:** `VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md` phases 0-6, halt conditions, rollback boundaries, failure table
- **Exact claim or defect:** “Halt or correct forward” is the correct safety principle but not an executable incident plan. Incident commander, halt/resume authority, launch membership, communications/authentication, mining and relay shutdown sequence, evidence custody, corrected-release trust/distribution, quorum/convergence criteria, and per-node database recovery are unresolved. The plan does not close partial rollout, strict-node disagreement after blocks propagate, protocol isolation failure after launch, or discovery of historical production data after strict history exists.
- **Evidence:** The owner-decision list still leaves launch participants/topology and incident commander/halt/resume authority open. Failure rows say “halt rollout” or “invoke an owner-approved plan” without defining scope or state transitions. The deployment premise says a false premise returns to design review, which is insufficient after a shared strict chain has already propagated.
- **Consequence:** Operators may continue mining on divergent strict tips, normalize a mixed-validator failure, restore incompatible data, or take inconsistent recovery actions during the exact incidents this plan is meant to control.
- **Required correction:** Add an approved incident runbook/state machine for prelaunch, partial launch, and postlaunch: named authority and authenticated channel; objective network-wide halt triggers; stop-mining/relay/API-readiness sequence; evidence and database preservation; node census; known-good binary/config identity; corrected-release qualification and distribution; restore/fresh-sync rules; convergence and resume criteria; handling of one lost database; and governance paths for newly discovered production history, network reset, or new genesis. Rehearse it in the closed four-node topology.
- **Status:** BLOCKING

## SH16-004 — Terminal `u64` height behavior and downstream arithmetic remain incomplete

- **Severity:** MEDIUM
- **Affected document/source:** normative checked-add rule, adversarial HGT-010/MINE-002/DB-007, `src/miner/job.rs:100-133`, `src/miner/manager.rs:155-191`, `src/chain/storage.rs:98`, `src/chain/snapshots.rs:207`, `src/node/bootstrap.rs:257-261`
- **Exact claim or defect:** The rule correctly rejects every child of a `u64::MAX` parent, but it permits the strict-valid transition `u64::MAX-1 -> u64::MAX`. The design does not define the resulting terminal-chain behavior or require a complete audit of all downstream `height + 1`, range, shift, and `u64 -> usize` operations.
- **Evidence:** Current source contains unchecked additions in mining, reorg index cleanup, snapshot truncation, and startup replay. The temporary probe reproduced a debug panic in `block_reward(u64::MAX)`; the optimized extreme-height acceptance probe was terminated after its child-selected far-future VisionX epoch did not complete within the bounded review interval.
- **Consequence:** A formally valid terminal block can expose debug/release divergence, panic, wrap, unbounded work, or platform-width truncation outside the new helper. Although reaching that height through a strict chain is not operationally plausible, the consensus contract remains incomplete at its declared numeric boundary.
- **Required correction:** Define height `u64::MAX` as a terminal valid tip or introduce an earlier explicit maximum-height validity rule. Audit every height-derived addition, range, shift, allocation, index conversion, reward/epoch calculation, snapshot operation, reorg write, API conversion, and mining path with checked/bounded behavior and debug/release vectors.
- **Status:** NON-BLOCKING BY SEVERITY; REQUIRED BEFORE IMPLEMENTATION AUTHORIZATION

## SH16-005 — The no-production-history premise remains locally supported, not exhaustively proven

- **Severity:** MEDIUM
- **Affected document/source:** ADR 0016 activation premise, `VISION_AUTHORITATIVE_LINEAGE_REPORT.md`, rollout deployment premise
- **Exact claim or defect:** No available evidence establishes authoritative post-genesis production Vision-Core history, but the evidence package expressly lacks an external/offline operator census. It also records an explained WAN dry-run seed at height 3,055.
- **Evidence:** The lineage report classifies the 37,015-block and Constellation histories as obsolete testnets, identifies release Core data as genesis-only, and labels other modern databases qualification/soak/replay/dry-run artifacts. It explicitly states that no census of every machine/operator was performed.
- **Consequence:** Strict-from-genesis is sound only conditionally. An undisclosed value-bearing or promised Core chain would invalidate this activation choice.
- **Required correction:** Before post-review owner acceptance and again at implementation/release freeze, obtain and preserve a signed owner/operator network-and-database census, public seed disposition, supported-history declaration, and explicit statement that qualification/WAN chains carry no production obligations. Discovery of contrary evidence remains a stop condition.
- **Status:** NON-BLOCKING FOR THE RULE; BLOCKING LAUNCH/IMPLEMENTATION FREEZE UNTIL SATISFIED

## SH16-006 — Exact protocol mismatch is sufficient only with a unique immutable epoch assignment

- **Severity:** LOW
- **Affected document/source:** protocol separation sections, `src/p2p/protocol.rs:44-196`, `src/p2p/connection.rs:462-552`, `src/node/services.rs:445-523`, `src/p2p/sync.rs:113-147`
- **Exact claim or defect:** Existing handshakes compare `PROTOCOL_VERSION` exactly in inbound, outbound/seed, and dedicated sync paths before block exchange. `CONSENSUS_VERSION` is only embedded in a diagnostic node tag and is not independently validated. A rules fingerprint is therefore defense-in-depth, not a substitute for assigning a unique strict protocol value.
- **Evidence:** `validate_handshake` rejects any unequal protocol version; pre-handshake messages are limited to Handshake/Disconnect; callers close or reject unexpected replies. Strict `apply_block` remains necessary for out-of-band, stored, orphan, and locally mined blocks.
- **Consequence:** Reusing or accidentally colliding on the strict protocol number could make different rule sets appear compatible; a mere consensus diagnostic bump would not isolate them.
- **Required correction:** Owner-select and freeze one unique exact protocol epoch, test both directions plus seed/reconnect/control-message cases, and maintain an immutable release-to-rules mapping. Add a consensus-rules fingerprint if desired as defense-in-depth.
- **Status:** NON-BLOCKING

## SH16-007 — Review disposition vocabulary is inconsistent

- **Severity:** LOW
- **Affected document/source:** `VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEW_PACKAGE.md` review deliverable; controlling review request
- **Exact claim or defect:** The package offers `APPROVE DESIGN FOR OWNER ACCEPTANCE`, while the controlling request requires `APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE`.
- **Evidence:** The two literal disposition strings differ.
- **Consequence:** Automation or owner review could treat semantically similar dispositions as different gates.
- **Required correction:** Normalize the package to the controlling exact vocabulary.
- **Status:** NON-BLOCKING

## SH16-008 — Rule, placement, ingestion, and fork-choice concepts are otherwise coherent

- **Severity:** INFORMATIONAL
- **Affected document/source:** ADR 0016; consensus specification; adversarial matrix; `accept.rs`, `orphan.rs`, `reorg.rs`, `bootstrap.rs`, miner and P2P sources
- **Exact claim or defect:** No defect found in the core invariant or its selected primary location. Genesis identity is independent of child number; `u64::checked_add` has identical debug/release semantics; unknown-parent children re-enter `apply_block`; side blocks become work-eligible only after individual validation; greater work does not override validity; equal-work and valid shorter/higher-work behavior can remain unchanged; no checkpoint finality is required by the selected modern-lineage premise.
- **Evidence:** Source/path tracing and the independent model vectors passed. Current malformed greater-work behavior was dynamically reproduced, showing why the check must precede side persistence/work eligibility.
- **Consequence:** After blocking persistence/operations issues are corrected, the exact parent-relative rule and unified placement are suitable foundations for re-review.
- **Required correction:** Preserve these properties while correcting SH16-001 through SH16-003 and expanding boundary tests for SH16-004.
- **Status:** INFORMATIONAL

## SH16-009 — Exchange safety boundaries are preserved

- **Severity:** INFORMATIONAL
- **Affected document/source:** ADR 0016 Exchange consequences; consensus specification; rollout maturity section
- **Exact claim or defect:** Strict height alone does not establish wall-clock time, deterministic PoW finality, VIS lock/claim/refund correctness, Bitcoin commitment safety, cross-chain atomicity, or production Exchange readiness.
- **Evidence:** All reviewed v1.6 documents retain separate implementation, maturity, reorg, timeout, Bitcoin, atomicity, and production authorization gates.
- **Consequence:** VIS timelocks and production Exchange correctly remain NO-GO.
- **Required correction:** None; retain the boundary verbatim in every corrected design and release gate.
- **Status:** INFORMATIONAL

## Severity summary

| Severity | Count | Open blocking |
| --- | ---: | ---: |
| CRITICAL | 0 | 0 |
| HIGH | 3 | 3 |
| MEDIUM | 2 | 0 by review severity; both gate later work as stated |
| LOW | 2 | 0 |
| INFORMATIONAL | 2 | 0 |

Because three HIGH findings remain open, the design cannot pass this review.
