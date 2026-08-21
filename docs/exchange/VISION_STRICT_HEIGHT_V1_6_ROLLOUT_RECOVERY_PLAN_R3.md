# Vision-Core v1.6-r3 — Strict Height Rollout and Recovery Plan

- Status: revised after r3 independent **REVISE AND RE-REVIEW**; proposed as a
  new exact correction object
- Corrects: `SH16-R2-016`
- Runtime implementation: **NO-GO**
- Deployment: **NO-GO**
- Target identity: protocol `5`, consensus diagnostic version `4`, ruleset
  `vision-mainnet-consensus-v4-strict-height-v1`
- Rollback boundary: before launch, abandon the candidate; after strict-network
  operation, halt or correct forward—never downgrade to protocol 4

This plan is governed by three normative documents:

1. [database migration protocol r1](VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md);
2. [mechanical downgrade prevention r3](VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md); and
3. [incident response runbook r3](VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md).

If this summary conflicts with a normative document, the safer fail-closed
requirement controls and the conflict is a blocking review finding.

## Deployment premises

The design assumes modern Vision-Core is the future network identity, strict
height applies from its first post-genesis block, legacy testnet import is out
of scope, and no authoritative post-genesis production Core history exists.
The last premise is not accepted on memory alone: it requires the signed
[network and database census](VISION_STRICT_HEIGHT_V1_6_NETWORK_CENSUS_ATTESTATION_R1.md)
before post-review owner acceptance and again at release freeze.

Discovery of contrary evidence stops the work and returns it to design and
network-identity review. Neither the old 37,015-block Vision Node testnet nor
the synthetic Constellation testnet may be silently promoted or imported.

## Phase 0 — design and authority gates

Before implementation authorization:

- corrected r2 receives independent review with no open Critical or High;
- the reviewer uses the exact disposition vocabulary in the re-review package;
- the repository owner records a new post-review disposition;
- the signed census is complete, with every known operator and database
  classified;
- protocol, consensus, ruleset, schema, and migration IDs remain exact;
- the repository owner approves named implementation scope only; and
- Core release, deployment, VIS timelocks, and Exchange production remain
  separately prohibited.

Both prior acceptances applied only to designs sent for review. The r1
re-review also returned **REVISE AND RE-REVIEW**. Neither acceptance can be
treated as implementation authorization for r2.

## Phase 1 — future implementation candidate

If separately authorized, implementation remains isolated and reviewable:

1. characterization tests preserving the reproduced broad-validator defect;
2. terminal-height and parent-relative consensus validation;
3. reorg/startup defense in depth;
4. checked height-derived reward, epoch, snapshot, index, and mining arithmetic;
5. schema-2 migration and activation tooling;
6. strict-root storage and downgrade-residue detection;
7. protocol-5 handshake and ruleset diagnostics;
8. signed launch/directive verification and readiness gates; and
9. documentation and frozen release evidence.

No future implementation is permitted to weaken the normative database,
downgrade, or incident contracts merely to simplify runtime work.

## Phase 2 — signed census and offline database admission

All known repositories, binaries, nodes, peers, archives, databases, bootstrap
files, and operator-held copies are enumerated in the signed census. Every
database is classified as fresh, genesis-only, qualification, soak, malformed,
unsupported legacy, or unknown. Unknown is a blocking result.

Only fresh/genesis-only stores or sequential Core stores admitted by the r1
migration protocol may proceed. Passing qualification does not convert a test
chain into production history.

## Phase 3 — migration and restore qualification

For every admitted source:

1. stop the node and record exclusive ownership;
2. hash the original without opening it;
3. create a verified sealed evidence copy that is never opened;
4. create the only disposable working copy that database APIs may open;
5. reconstruct canonical ancestry by parent hash from the tip hash;
6. replay and independently derive indexes, work, state, and snapshots;
7. build a new schema-2 destination in `BUILDING` state;
8. flush, close, reopen, validate, hash, and obtain both required signatures;
9. atomically select one admitted `COMPLETE` store with immutable control
   artifacts using `ACTIVE.json`; and
10. complete a restore drill into a separate clean root.

Any mutation or hash change in the source or sealed copy is a failure. An
interrupted or unsigned destination can never become active. Retry uses a new
migration/store ID and retains the failed attempt as evidence.

## Phase 4 — mechanical downgrade qualification

The strict package uses only `VISION_STRICT_DATA_DIR` and a schema-2 root/store
layout that protocol-4 Core cannot resolve as its `chain.db`. Strict startup
recursively detects sibling or nested legacy residue and fails before storage
open, mining, sync, relay, transaction admission, or mutating API readiness.

The downgrade matrix `DOWN-001` through `DOWN-012` must pass. This includes the
complete r3 startup evidence-copy path, alias, capacity, attempt-state,
interruption, retention, quarantine-open, and internal-mismatch subcases before
mechanical downgrade qualification may pass. Recovery from residue copies the
verified strict store into a new clean root; nobody repairs, deletes, or reuses
the contaminated root in place.

## Phase 5 — four-node closed rehearsal

The repository owner signs `STRICT_LAUNCH_MANIFEST.json`, naming the Incident
Commander key, every mandatory node/operator key, exact artifacts, strict
identity, database roots, configured directive channels, and rehearsal window.

Use isolated ports and no public seeds. The minimum topology is four strict
nodes with independent stores and miners, one protocol-4 incompatibility
fixture, one malicious malformed-height peer, and an independent observer.

While state is `STAGED` or `PARTIAL_LAUNCH`, mining, relay, transaction
admission, and production readiness remain disabled. `ACTIVE` requires every
mandatory node to attest the exact manifest; a majority is insufficient.

Exercise normal convergence, valid reorg, malformed higher-work rejection,
partition/rejoin, process and persistence restart, interrupted migration,
downgrade residue, snapshot/index failure, liar advertisements, and all
`INC-*` vectors. The rehearsal must include local and signed halt from both
`STAGED` and `PARTIAL_LAUNCH`, evidence freeze, terminal pre-active abort,
corrected-candidate return to `STAGED`, repeated partial launch, activation,
active recovery, and unanimous resume.

## Phase 6 — frozen release qualification

Freeze full commit, tree, binaries, toolchain, dependencies, configuration,
identities, migration reports, database roots, launch manifest, and operator
keys. Run all consensus/protocol/persistence/release gates in `TESTING_POLICY.md`,
the full r2 adversarial matrix, and an independent model.

Repeat the signed network/database census. Any missing operator, database,
unknown lineage, artifact mismatch, open Critical/High, or incomplete rehearsal
blocks promotion. Release promotion, tag, publication, and network launch each
require explicit authority beyond design approval.

## Phase 7 — launch and partial rollout

Launch uses the signed manifest and incident state machine:

```text
DESIGN -> STAGED -> PARTIAL_LAUNCH -> ACTIVE
STAGED | PARTIAL_LAUNCH | ACTIVE -> HALT_DECLARED -> EVIDENCE_FROZEN
```

Pre-active evidence may proceed to terminal `LAUNCH_ABORTED` or through a
corrected candidate and `REQUALIFYING` back to `STAGED`. Active evidence may
proceed through requalification and `RESUME_AUTHORIZED` back to `ACTIVE`.
Origin is bound at halt; target is owner-countersigned and bound only after
evidence freeze. Both then remain bound to the same signed directive chain.

No production service is available until all mandatory nodes are present and
identical. A cohort change requires an owner-signed manifest amendment; an
operator cannot silently remove a missing node. Protocol-4 peers never exchange
blocks with protocol-5 nodes.

Strict height alone authorizes no height-dependent asset. VIS timelocks and
Vision Exchange value movement remain **NO-GO**.

## Halt and recovery

Each operator may halt locally from `STAGED`, `PARTIAL_LAUNCH`, or `ACTIVE`
without waiting for the Incident Commander. The Incident Commander coordinates
a signed global directive. Directives are canonical JSON, domain-separated,
signed, sequenced, expiring, and chained to the prior directive hash. One
configured authenticated channel is sufficient for halt/evidence-freeze; an
identical hash over both configured channels is mandatory for activation,
recovery direction, cohort amendment, return, or resume.

Triggers include validator disagreement, old-protocol block exchange,
malformed persistence/work eligibility, restart mismatch, identity or binary
mismatch, downgrade residue, newly discovered production history, and key
compromise. Operators follow the exact stop/evidence sequence in the incident
runbook and preserve two independently hashed offline copies.

Recovery states are:

```text
STAGED | PARTIAL_LAUNCH
  -> HALT_DECLARED -> EVIDENCE_FROZEN
  -> LAUNCH_ABORTED

STAGED | PARTIAL_LAUNCH
  -> HALT_DECLARED -> EVIDENCE_FROZEN -> RECOVERY_CANDIDATE
  -> REQUALIFYING -> STAGED -> PARTIAL_LAUNCH -> ACTIVE

ACTIVE -> HALT_DECLARED -> EVIDENCE_FROZEN -> RECOVERY_CANDIDATE
       -> REQUALIFYING -> RESUME_AUTHORIZED -> ACTIVE
```

A pre-active return requires corrected frozen artifacts, all invalidated gates,
the complete pre-active incident rehearsal, unanimous mandatory-operator
acknowledgement, and a two-channel-confirmed `RETURN_TO_STAGED`. Active resume
requires the complete four-node rehearsal and two-channel-confirmed
`RESUME_AUTHORIZED`. No recovery path leads to protocol 4. A reset or new
genesis is a separate signed governance decision.

## Remaining gates, not design gaps

- independent r2 re-review;
- signed owner/operator census completion;
- post-review owner acceptance;
- any implementation authorization;
- implementation and attack of implementation;
- release qualification and authority;
- deployment authority;
- VIS timelock maturity; and
- cross-chain atomicity and Exchange production approval.

This document authorizes none of them.
