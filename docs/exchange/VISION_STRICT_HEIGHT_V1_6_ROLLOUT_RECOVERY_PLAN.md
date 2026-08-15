# Vision-Core v1.6 — Strict Height Rollout and Recovery Plan

- Status: proposed operations design; no deployment authority
- Target: rebuilt modern Vision-Core network before production dependence
- Rollback principle: before launch, revert the candidate; after strict-network
  operation begins, halt or correct forward—do not downgrade to a broader validator

## Deployment premise

This plan assumes:

1. modern Vision-Core is the authoritative network identity going forward;
2. no authoritative post-genesis production Core history exists;
3. the 37,015-block and Constellation databases remain archived testnets;
4. strict height applies from the first child of Core genesis;
5. all participating validators enter one new protocol epoch; and
6. no legacy testnet import is included in the release.

If any premise becomes false, deployment stops and returns to design review.

## Phase 0 — owner and design gates

Before runtime work:

- accept or revise ADR 0016;
- select exact protocol/consensus version identifiers;
- decide explicitly whether legacy Vision Node testnet import is excluded;
- approve database schema, preflight, backup, reindex, and incident authority;
- approve rollback and launch topology;
- complete independent design review with no blocking findings; and
- authorize a named isolated implementation branch and scope.

No release branch is used for experimental implementation.

## Phase 1 — characterization and implementation candidate

The future implementation series should remain separable:

1. deterministic characterization tests showing the broad-rule defect;
2. shared parent-relative validation helper and primary `apply_block` rule;
3. reorg/startup defense-in-depth checks;
4. mining checked arithmetic;
5. database preflight and staged reindex behavior;
6. protocol epoch isolation and handshake vectors;
7. operator diagnostics/readiness behavior; and
8. documentation and release evidence.

Consensus logic, persistence migration, protocol identity, and documentation
should remain distinct commits where review and rollback boundaries permit.

## Phase 2 — offline database census

Inventory every database intended for the modern launch. For each record:

- absolute path and operator purpose;
- Core commit/version and configuration provenance;
- database file hashes from a stopped-node copy;
- genesis, tip hash, claimed tip height, and canonical block count;
- strict parent-path validation result;
- full replay/state/snapshot result;
- side-block disposition; and
- classification: fresh, genesis-only, qualification, soak, malformed,
  unsupported legacy, or unknown.

Only fresh/genesis-only stores or fully validated sequential Core stores may
enter later rehearsal. Qualification and soak chains remain test evidence; they
do not become production history by passing.

## Phase 3 — isolated node and database qualification

For each supported database class:

1. stop all node processes and acquire exclusive DB ownership;
2. create and verify an immutable backup/copy;
3. run read-only tip-hash/parent-path preflight;
4. produce a machine-readable report;
5. build any destination database separately;
6. replay and reconstruct indexes, work, state, and snapshots;
7. flush, close, reopen, and repeat validation;
8. run crash/interruption fixtures; and
9. preserve source and evidence without in-place repair.

Malformed or ambiguous databases are quarantined. A tool never chooses a
replacement tip, renumbers a block, or imports an old testnet automatically.

## Phase 4 — closed multi-node rehearsal

Use isolated ports, data directories, and no public seed addresses.

Minimum topology:

- four strict nodes with independent databases and miners;
- one protocol-4 broad-rule node proving handshake isolation;
- a malicious fixture peer serving valid-PoW malformed heights; and
- an independent observer/harness.

Required scenarios:

- normal mining and convergence;
- competing valid children and cumulative-work reorg;
- higher-work malformed fork rejection;
- partition, independent mining, reconnect, and convergence;
- node/process crash and full persistence restart;
- stale snapshot and damaged-index rejection;
- liar height/work advertisements;
- all nodes disappearing and later reconstructing the same chain; and
- bounded resource behavior under extreme-height/orphan input.

Any validity disagreement, unexplained nondeterminism, partial persistence, or
unsafe mixed-version communication stops the release.

## Phase 5 — frozen release candidate

The candidate is frozen by full commit and tree. Run all gates required by the
consensus, protocol, persistence, and release rows of `TESTING_POLICY.md`, plus
the v1.6 adversarial matrix and independent harness.

Release evidence must include:

- exact source, binaries, toolchain, and configuration hashes;
- exact protocol/consensus/genesis/network/economics/PoW identities;
- DB preflight and staged-reindex artifact hashes;
- focused/full test commands and counts;
- multi-node logs and final hashes;
- warning and ignored-test counts;
- independent review disposition; and
- explicit owner authorization for promotion, tag, and network launch.

## Phase 6 — launch

Preferred modern-network launch posture:

- initialize from fresh or validated genesis-only databases;
- permit no protocol-4 peers;
- expose no height-dependent asset method;
- monitor parent-height rejections, peer-version mismatches, sync progress,
  tip/work convergence, restart results, and resource bounds;
- keep Desktop/wallet readiness fail-closed on Core incompatibility; and
- retain signed launch evidence and backups.

No node joins merely because its directory is named `mainnet`. Identity and
preflight must pass cryptographically and structurally.

## Halt conditions

Immediately stop activation or launch when:

- a post-genesis production Core lineage is discovered;
- strict validators disagree on a serialized candidate;
- an old peer exchanges blocks despite epoch mismatch;
- any ingestion path bypasses `apply_block`;
- a malformed-height candidate reaches side/canonical persistence or work;
- restart/reindex changes tip, state root, or cumulative work;
- preflight needs to guess a tip or repair a source DB;
- a validation failure is nondeterministic or unexplained;
- independent review has an open critical/high finding; or
- rollback/recovery authority is unclear for the observed failure.

## Rollback boundaries

### Before a strict block is used by an approved launch network

The unpromoted candidate may be abandoned. Preserve its commit and evidence,
return operators to the prior development release using separate known-good
test databases, and correct through a new candidate. Do not rewrite the failed
commit or evidence.

### After strict-network operation begins

Do not run a protocol-4 broad validator against strict-network data or peers.
The old validator accepts blocks that the strict network rejects, so downgrade
is a consensus retreat even when the existing chain happens to be sequential.

Recovery options are:

1. halt affected nodes while preserving DB and logs;
2. deploy an independently reviewed forward correction that retains the strict
   rule and network epoch; or
3. invoke an owner-approved chain/database incident plan.

Restoring a prelaunch database is not a way to rewrite already shared strict
history. Any network-wide reset or new genesis is a separate governance event.

## Failure recovery table

| Failure | Required response |
| --- | --- |
| Candidate test failure before promotion | Preserve evidence, fix forward on a new candidate, rerun invalidated gates. |
| Preflight finds malformed height | Quarantine source; no renumber/import; determine provenance. |
| Preflight finds index-only corruption with clean parent path | Keep source read-only; owner-approved staged rebuild only. |
| Migration/reindex interruption | Reject incomplete destination; source remains authoritative evidence. |
| Strict node receives malformed higher-work chain | Reject, record bounded diagnostics, investigate peer; do not follow work. |
| Strict nodes disagree | Halt network rollout; preserve exact block/DB/binary evidence. |
| Snapshot mismatch | Reject snapshot; replay only from verified canonical ancestry. |
| Protocol-4 peer accepted | Treat as compatibility failure; halt rollout. |
| Post-launch validator defect | Halt or forward-correct under incident authority; no broad-rule downgrade. |
| Lost/corrupt local database | Restore verified strict backup or fresh strict sync; never import ambiguous testnet data. |

## Height-dependent asset maturity

Strict launch does not authorize VIS timelocks. A later owner decision must set
an evidence-based maturity gate after:

- stable strict operation and restarts;
- independent node convergence;
- reorg and incident drills;
- native lock/claim/refund implementation review; and
- cross-chain timeout/atomicity approval.

Until then, Core may enforce strict height while Exchange production remains
**NO-GO**.

## Owner decisions still required

- exact strict protocol and consensus versions;
- legacy testnet import: excluded or separate supported product;
- database schema/migration and retention policy;
- authorized launch participants and topology;
- incident commander and halt/resume authority;
- release promotion/tag/publication actions; and
- post-launch maturity threshold for height-dependent value.
