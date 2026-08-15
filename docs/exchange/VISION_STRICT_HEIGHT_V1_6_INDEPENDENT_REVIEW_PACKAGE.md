# Vision-Core v1.6 — Independent Strict Height Review Package

- Status: owner-authorized for independent design review; implementation remains prohibited
- Review object: ADR 0016 and its specification, adversarial matrix, and
  rollout/recovery plan
- Required reviewer posture: challenge the proposal; do not assume current or
  historical documentation is correct

## Review question

Should modern Vision-Core adopt this exact invariant in a new incompatible
validator/network epoch before production dependence?

```text
for every non-genesis block:
    child.header.number == checked_add(parent.header.number, 1)
```

The reviewer must determine whether the proposed rule, validation order,
strict-from-genesis activation, reorg behavior, database handling, network
isolation, and recovery boundary are complete and internally consistent.

## Owner-authorized scope

The owner has accepted ADR 0016 for independent adversarial review. The
strict-height concept, incompatible protocol epoch separation, absence of
checkpoint finality, and exclusion of legacy testnet import are the accepted
review baseline.

This authorization does not permit implementation, a release-Core merge,
deployment, VIS timelocks, or production Exchange work. A reviewer disposition
can approve or reject the design; it cannot authorize runtime changes.

## Review inputs

### Repository identity

- worktree branch: `design/vision-core-strict-height-v1-6`
- starting design base: `1438110023a6a2c6b673b9fe6369b58ff63d5683`
- review candidate: resolve and record the branch's full `HEAD` after this
  documentation package is committed; do not review a moving or dirty tree
- source baseline: `origin/main`
  `890c98a02c7147e166805fe52002d22d1fcd81f9`
- source delta between those revisions: none

### Required documents

1. [ADR 0016](../DECISIONS/0016_strict_parent_relative_height.md)
2. [v1.6 consensus specification](VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
3. [v1.6 adversarial matrix](VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
4. [v1.6 rollout/recovery plan](VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md)
5. [v1.5 authoritative lineage report](VISION_AUTHORITATIVE_LINEAGE_REPORT.md)
6. [v1.3 height characterization](VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md)
7. [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
8. [Testing Policy](../TESTING_POLICY.md)

### Primary source paths

- `src/chain/accept.rs`
- `src/chain/reorg.rs`
- `src/chain/storage.rs`
- `src/chain/state.rs`
- `src/chain/orphan.rs`
- `src/chain/snapshots.rs`
- `src/node/bootstrap.rs`
- `src/miner/job.rs`
- `src/miner/manager.rs`
- `src/p2p/protocol.rs`
- `src/p2p/sync.rs`
- `src/config/constants.rs`
- `src/types/header.rs`

## Findings the reviewer must reproduce

Before approving the proposal, independently confirm:

1. current `apply_block` resolves the parent but omits parent-relative height;
2. current child number influences coinbase/reward, VisionX epoch, indexes, tip
   metadata, and vector/hash lookups;
3. locally mined and remotely supplied blocks converge on `apply_block`;
4. unknown-parent blocks re-enter that path after parent arrival;
5. side blocks become reorg-eligible by cumulative work;
6. current startup trusts numeric height metadata/indexes before independently
   proving parent-relative continuity;
7. protocol-4 handshake matching is exact but contains no validated strict-rule
   identity beyond the protocol version;
8. the 37,015-block and Constellation histories are separate obsolete testnets;
9. no approved post-genesis production Core lineage appears in the supplied
   evidence; and
10. old Vision Node import into Core has not been tested or promised.

If any item fails reproduction, classify the effect and stop approval where it
changes the design premise.

## Required attacks on the proposal

### Rule completeness

- Can any non-genesis child reach state, work, side storage, or canonical
  storage before the comparison?
- Is `checked_add` defined identically in debug and release?
- Can genesis special handling accept a number-zero child?
- Can coinbase/header internal consistency mask parent discontinuity?
- Can a prevalidated/cached PoW result bypass the rule?

### Activation circularity

- Does any candidate-controlled number, timestamp, work advertisement, or local
  clock select the rule set?
- Is strict-from-genesis truly unconditional in the new software epoch?
- Is a protocol bump sufficient for transport isolation while `apply_block`
  remains authoritative out of band?
- Is checkpoint finality unnecessary, or does undiscovered production history
  require a different activation model?

### Reorganization

- Can an individually accepted malformed side block exist after the change?
- Does branch replay independently verify ordered parent and height continuity?
- Does greater work ever override validity?
- Are valid shorter/higher-work and equal-work branches unchanged?
- Does restart after reorg reproduce the exact selected tip and state?

### Persistence and migration

- Can preflight reconstruct from `meta:tip_hash` without trusting height keys?
- Are cycles, missing parents, wrong key/hash, overflow, and `u64::MAX` bounded?
- Can a staged rebuild avoid mutating the source and remain recoverable after
  interruption?
- Are indexes, snapshots, work, state roots, and tip metadata derived and
  cross-checked?
- Does the plan refuse old testnet import without silently destroying archives?

### Network and operations

- Can protocol-4 and strict nodes exchange block data in any supported path?
- Can advertised height/work activate or bypass validation?
- Are downgrade and rollback language operationally accurate?
- Are halt conditions objective enough to prevent a split from being normalized?
- Is readiness withheld when strict identity or DB ancestry is unproven?

### Exchange boundary

- Does any wording incorrectly imply strict height proves wall-clock time or
  deterministic PoW finality?
- Does the package preserve the separate native VIS, Bitcoin, cross-chain
  atomicity, and production authorization gates?

## Independent model requirement

The second reviewer should build or specify a minimal validator independent of
Vision-Core's eventual helper:

```text
input: parent header number, child header number, genesis/non-genesis identity
output: Accept | ParentOverflow | ParentRelativeMismatch | GenesisViolation
```

Extend it to an ordered branch and tip-hash parent walk. It must consume frozen
serialized fixtures and report the first exact failing block. Do not import or
call the future Core helper; agreement must be independently derived.

At minimum reproduce:

- `0→1` accept;
- `0→2`, `0→0`, `0→100`, and `0→u64::MAX` reject;
- `100→101` accept;
- `100→100`, `100→102`, and `100→1` reject;
- parent `u64::MAX` overflow reject;
- malformed greater-work branch reject; and
- valid strict higher-work branch remain eligible.

## Review deliverable

The reviewer returns:

1. exact repository/commit and document hashes reviewed;
2. source paths and commands inspected;
3. reproduced current-behavior evidence;
4. independent model/vector results;
5. findings classified Critical, High, Medium, Low, or Informational;
6. every unresolved owner decision;
7. one disposition:
   - **APPROVE DESIGN FOR OWNER ACCEPTANCE**;
   - **REVISE AND RE-REVIEW**; or
   - **REJECT DESIGN**; and
8. explicit confirmation that approval does not authorize implementation,
   migration, release, or Exchange value movement.

No design is approvable with:

- an open Critical or High finding;
- activation chosen by untrusted child data;
- a bypass around unified acceptance;
- ambiguous database mutation or rollback;
- mixed validators able to peer as compatible;
- unexplained modern production history; or
- claims that strict height alone makes Exchange atomic or production-ready.

## Suggested reproducibility commands

```powershell
git status --short --branch
git rev-parse HEAD
git rev-parse origin/main
git diff --stat origin/main..HEAD -- src Cargo.toml Cargo.lock
rg -n "header.number|parent_hash|apply_block|cumulative_work|tip_height|height:" src
git diff --check
```

The reviewer should add environment-specific source/test commands only after a
future implementation exists. This package contains no runtime candidate to
execute.

## Current gate recommendation

| Workstream | Recommendation |
| --- | --- |
| Strict-height design | **ACCEPTED FOR INDEPENDENT REVIEW** |
| Independent adversarial review | **AUTHORIZED / PENDING EXECUTION** |
| Strict-height implementation | **NO-GO** |
| Merge to release Core | **NO-GO** |
| Deployment | **NO-GO** |
| Database migration/reindex implementation | **NO-GO** |
| Protocol epoch change | **NO-GO** |
| Height-dependent VIS primitive | **NO-GO** |
| Production Vision Exchange | **NO-GO** |
