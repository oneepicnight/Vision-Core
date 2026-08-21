# Vision-Core v1.6-r5 Independent Re-review Report

- Review date: 2026-08-21, America/New_York
- Reviewed commit: `412a4f17e2eb6de23505e1bc16c66f986066ea34`
- Reviewed tree: `b4981205be247e3e8e5c7d918b69693b623bcec7`
- Parent: `c438d3c90905d2fe79f1f19667b6289c91ef7888`
- Branch observed: `research/vision-core-strict-height-v1-6-census`
- Source worktree: clean
- Runtime/Cargo delta: none
- Remote, database, migration, release, deployment, Desktop, wallet, timelock,
  and Exchange mutations: none

## Disposition

**APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE**

The r5 correction closes `SH16-R4-020`. Consequently, the inherited authority
status in `SH16-R3-017` and `SH16-R2-013` is also closed for this correction
object. No open Critical, High, Medium, or Low finding remains in r5 scope.

This approves only the exact documentation correction for a separate owner
acceptance decision. It is not implementation authorization.

## Independent authority result

The complete indexed authority path is now coherent:

1. `docs/exchange/README.md` contains exactly one current rollout link. It is
   labeled `Current normative` and resolves to
   `VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md`.
2. The only index links to the historical r2 rollout, downgrade-prevention
   document, and incident runbook are each labeled
   `Historical/non-governing`.
3. No generic/current index label resolves to the unversioned historical
   rollout.
4. ADR 0016 independently labels the unversioned r2 rollout
   historical/non-governing, says the retained r2 downgrade/incident documents
   do not govern the correction object, and names the r3 rollout, downgrade,
   and incident documents normative.
5. The consensus specification and r3 rollout independently select the r3
   downgrade and incident documents.
6. The 47-input raw manifest authenticates the index, historical aliases,
   current normative documents, r4 review evidence, and r5 model/package.

The preserved r2 rollout continues to contain its original r2 authority text,
as required for historical byte preservation, but no current repository index
or ADR authority path presents it as governing.

## Hash and preservation evidence

- R5 input manifest: 47/47 PASS
- R5 manifest SHA-256:
  `66aa229c4309bc372cc5509418bfd4bd5dd1b8c928bd9ed62de6b521f2f5ac70`
- Historical r2 rollout SHA-256:
  `b351da4decb6b103f5e35567bc8938eeb171f1b2e702adb94080e7803c16a90f`
- Historical r2 downgrade SHA-256:
  `3edbdd4f4c3a23e620c0df0bde51cab13808b93cc6885ad65b91b7e304db2e07`
- Historical r2 incident SHA-256:
  `2e263861d1b79873d18209750d0812224bd886a3d6ca8782cbc77cdf5e7f894f`
- Preserved r4 review-output manifest: 6/6 PASS
- R4 output-manifest SHA-256:
  `d40b0efa55d968cecae9fc70fe952e16301ea9a2792882c85231985be42f6fb6`
- Raw r5 docs archive SHA-256:
  `8e80f94646c32b6304ca0af25bfdf47b6ca4bf50bd4008487317ead23eb10990`

## Model reproduction

Every model was run against the raw Git archive in PowerShell 7.6.4 and
Windows PowerShell 5.1.26100.9168:

| Model | Result in each engine |
| --- | ---: |
| r2 owner | 29/29 PASS |
| r2 independent | 64/64 PASS |
| r3 owner | 50/50 PASS |
| preserved r3 independent | 54/54 PASS |
| r4 owner | 75/75 PASS |
| formerly failing fresh r4 independent | 46/46 PASS |
| r5 owner | 83/83 PASS |
| fresh r5 independent | 27/27 PASS |

The fresh model parses the index's Markdown links and classifies each target,
rather than relying only on one exact positive text match. It also recomputes
all 47 input hashes, verifies the preserved r4 review package, and checks the
ADR, consensus, r3 rollout, capacity, durability, incident, rollout-vector,
status, and downstream gates.

## Preserved findings and boundaries

- `SH16-R3-018`: capacity/allocation/post-copy gate remains closed.
- `SH16-R3-019`: rename/containing-directory durability gate remains closed.
- `SH16-R2-014`: historical evidence hashes remain closed and preserved.
- `SH16-R2-015`: origin and directive controls remain closed and preserved.
- `SH16-R2-016`: `DOWN-001` through `DOWN-012` remain mandatory.
- Protocol 5, consensus diagnostic version 4, schema 2, strict ruleset,
  excluded legacy import, cumulative-work fork choice, and no-checkpoint policy
  remain unchanged.
- Census closure remains recorded as complete and not waived.
- Core implementation and every downstream action remain **NO-GO**.

## Required next gate

The repository owner may separately accept this exact r5 correction for design
governance. That acceptance still cannot authorize implementation, migration,
merge, release, deployment, Desktop, wallet, VIS timelocks, or Vision Exchange
production. Those actions require separately named authorization and their own
gates.
