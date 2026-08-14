# 0015: Vision Height Compatibility and Activation

- Status: Proposed
- Scope: historical compatibility, validator rollout, and activation design
- Supersedes: no accepted decision
- Depends on: ADR 0014

## Context

ADR 0014 established Outcome C: rebuilt Vision-Core allows a producer-asserted
nonzero block number unrelated to its parent's number, and malformed heights
can become canonical.

v1.4 located and scanned a preserved legacy Vision history. Its 37,015
canonical blocks from 0 through 37,014 form one continuous parent-hash chain,
and every child number equals its parent's number plus one. An earlier
20,857-block database is an exact prefix. This removes an observed historical
incompatibility for that chain, but not the deployment risk.

The preserved chain's height-9 hash differs from the bootstrap checkpoint baked
into tagged legacy v1.0.4 and the current legacy source snapshot. They share
genesis but represent different post-genesis lineages. v1.4 therefore cannot
declare either one authoritative from local evidence alone.

Relevant implementations accept different block sets. Tagged legacy nodes omit
the rule on direct extension but enforce sequential fork-reorg input. A current
untracked legacy source snapshot contains a strict rule. All rebuilt Core
consensus tags omit the rule; v1.3 reproduced canonical malformed heights on
the current release and development lines. Current rebuilt Core uses exact
wire protocol 4, while legacy software uses protocol 2 and a different message
shape.

## Proposed decision

1. Preserve the located sequential history as compatible evidence; do not
   rewrite or renumber it.
2. Do not activate strict height using a candidate's asserted number, timestamp,
   local wall clock, or height index.
3. Prefer a checkpoint-anchored protocol epoch for independent review:
   - an exact approved block hash identifies the last legacy block;
   - its first child and all descendants require checked
     `child.number == parent.number + 1`;
   - no canonical reorganization may exclude or rewrite the checkpoint; and
   - a new exact P2P protocol epoch isolates broader-rule validators.
4. Require a fail-closed, parent-hash-based database preflight and staged
   reindex before an upgraded database is accepted.
5. Never auto-select a replacement tip, auto-renumber a malformed block, or
   repair a live database in place.
6. Leave the authoritative lineage, exact checkpoint, protocol identity,
   deployment population, migration schema, rollback boundary, and activation
   maturity as Owner Decision Required.
7. Keep height-dependent VIS assets and production Exchange code blocked until
   this ADR or a superseding design is accepted, implemented, independently
   reproduced, adversarially tested, and released through the consensus process.

## Why checkpoint ancestry

An exact parent hash is consensus-committed and cannot be selected by changing
the candidate's claimed height. Once checkpoint ancestry is final, every strict
descendant derives its expected number from an already verified parent.

A handshake version is useful for deployment isolation but does not validate
blocks from storage, bootstrap, local production, or file import. A height or
timestamp threshold lets candidate data influence the boundary. Current block
headers contain no serialized version field; the `BLOCK_VERSION` constant is
part of local hashing and cannot serve as a backward-compatible activation bit.

## Consequences

- The located preserved chain can remain intact under a future strict rule.
- Activation adds checkpoint finality and therefore changes reorg policy as
  well as height validity.
- Old validators must not remain in the strict network after activation.
- Downgrading after the first strict block is unsafe.
- Existing databases must be authenticated from tip hash through parent links;
  numeric height indexes become derived evidence.
- Release provenance, the conflicting legacy height-9 checkpoint, a current
  network tip, and the deployment census must be reconciled before selecting a
  checkpoint.
- A new genesis remains a valid alternative if continuity cannot be deployed
  safely.
- No runtime, persistence, Desktop, or Exchange behavior changes through this
  proposed record.

## Gate

| Decision | Status |
| --- | --- |
| Located-lineage structural compatibility | **PASS; authority unresolved** |
| Checkpoint-anchored design | **PROPOSED** |
| Owner acceptance | **PENDING** |
| Independent reproduction/security review | **PENDING** |
| Consensus implementation | **NO-GO** |
| Height-dependent Exchange implementation | **NO-GO** |

## Evidence

- [v1.4 compatibility and activation report](../exchange/VISION_HEIGHT_COMPATIBILITY_ACTIVATION_V1_4.md)
- [v1.4 migration and reindex specification](../exchange/VISION_HEIGHT_MIGRATION_REINDEX_V1_4.md)
- [v1.4 adversarial test plan](../exchange/VISION_HEIGHT_V1_4_ADVERSARIAL_TEST_PLAN.md)
- [ADR 0014 — Vision Block-Height Characterization](0014_vision_block_height_characterization.md)
- [Consensus Change Policy](../CONSENSUS_CHANGE_POLICY.md)
