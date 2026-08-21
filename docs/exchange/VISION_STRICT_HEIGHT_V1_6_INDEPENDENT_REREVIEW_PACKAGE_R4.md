# Vision-Core v1.6-r4 — Independent Re-review Package

- Status: revised correction object proposed for fresh independent adversarial
  re-review
- Accepted r2 commit/tree: `06445a841f8273e48c7921f8a7ba0f146c6c80b4` /
  `21bf475c5e02de3fe147f5f6f228c4e8d784fb01`
- Rejected r3 commit/tree: `8dcea05860902dbcf7dd8eed11ce8dbedc183e8e` /
  `9eb9c49c771ddd81d49f99b7eccf7ccb70bdfc10`
- R3 disposition: **REVISE AND RE-REVIEW**
- Runtime baseline: `890c98a02c7147e166805fe52002d22d1fcd81f9`
- R4 candidate identity: reviewer records the exact containing commit/tree;
  this package does not predeclare its own commit
- Runtime/Cargo change: none permitted
- Every implementation and downstream action: **NO-GO**

## Mandate

Determine independently whether the new exact object closes `SH16-R3-017`
through `SH16-R3-019` and completes `SH16-R2-013`/`016` without reopening any
accepted r2 invariant or the r3-closed `SH16-R2-014`/`015`. Review one clean,
immutable commit. Do not modify runtime, Cargo, databases, preserved review
evidence, remotes, tags, releases, Desktop, wallet, or Exchange systems.

## Required inputs

1. [ADR 0016](../DECISIONS/0016_strict_parent_relative_height.md)
2. [r2 owner acceptance](VISION_STRICT_HEIGHT_V1_6_R2_POST_REVIEW_OWNER_ACCEPTANCE.md)
3. [r3 review response](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R3.md)
4. [r3 independent report](review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_REREVIEW_REPORT.md)
5. [r3 findings](review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_REREVIEW_FINDINGS.md)
6. [r3 verification evidence](review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_VERIFICATION_EVIDENCE.md)
7. [r3 limitations](review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_REVIEW_LIMITATIONS.md)
8. [r3 independent model](review/r3-review-v1/VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_MODEL.ps1)
9. [r3 output manifest](review/r3-review-v1/PUBLIC_REVIEW_SHA256SUMS.txt)
10. [r3 independent disposition](VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_REVIEW_DISPOSITION.md)
11. [r4 review response](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R4.md)
12. [consensus specification](VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
13. [r1 database migration protocol](VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md)
14. [revised normative r3 downgrade prevention](VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md)
15. [revised normative r3 incident runbook](VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md)
16. [adversarial matrix](VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
17. [revised normative r3 rollout plan](VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md)
18. [r2 independent report](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_REREVIEW_REPORT.md)
19. [r2 independent findings](review/VISION_STRICT_HEIGHT_V1_6_R2_REREVIEW_FINDINGS.md)
20. [r2 independent model evidence](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL_EVIDENCE.md)
21. [r2 independent model](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1)
22. [r3 owner-model evidence](review/VISION_STRICT_HEIGHT_V1_6_R3_OWNER_MODEL_EVIDENCE.md)
23. [r3 owner model](review/strict_height_r3_design_conformance_model.ps1)
24. [r4 owner-model evidence](review/VISION_STRICT_HEIGHT_V1_6_R4_OWNER_MODEL_EVIDENCE.md)
25. [r4 owner model](review/strict_height_r4_design_conformance_model.ps1)
26. [census signature-gate closeout](VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md)
27. [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
28. [Testing Policy](../TESTING_POLICY.md)
29. `review/VISION_STRICT_HEIGHT_V1_6_R4_REVIEW_INPUT_SHA256.txt`, generated
    from the exact raw Git blobs in the isolated correction object

The r3 public output manifest is byte-preserved and has SHA-256
`8aeffc7ec62cfba278349f51cab3bc85c259be937cb188a4d904fbcdea96bc78`.
Its six entries must verify. Do not alter the r3 review artifacts or treat their
**REVISE AND RE-REVIEW** disposition as approval.

## Required attacks

### Authority chain (`SH16-R3-017`)

Prove ADR 0016, the consensus specification, and rollout plan all make the r3
downgrade and incident documents normative. Search for any r2 downgrade or
incident link that still claims governing, controlling, or normative status.
Historical r2 evidence links are permitted only when explicitly labeled
historical/non-governing.

### Capacity and post-copy gate (`SH16-R3-018`)

Attack allocation rounding, zero/invalid allocation units, metadata larger
than its signed budget, directory/journal/copy-tool overhead larger than its
signed budget, arithmetic overflow, retained-existing allocation, source
growth, concurrent free-space loss, sparse/compressed/unsupported filesystems,
and unavailable or ambiguous allocation measurements.

Before quarantine open, independently require actual post-copy free bytes at
or above reserve, actual attempt allocation within budget, retained count and
actual allocated bytes within signed ceilings, stable source identity/content,
and exact destination manifest equality. Every failure remains `INCOMPLETE`;
the presence of a complete-marker filename must not override a failed gate.

### Rename and directory durability (`SH16-R3-019`)

Attack temporary-file flush failure, rename failure/replacement, unsupported
platform/filesystem adapters, containing-directory persistence failure or
ambiguity, crash between each step, final-marker reopen failure, changed file
identity, and byte/hash/state/binding mismatch. No case may open sled. Confirm
the design requires a reviewed platform-specific primitive/flag profile and
fails closed when durable success cannot be established.

### Preserved findings and boundaries

Reproduce the 64/64 r2 model, 50/50 r3 owner model, and 75/75 r4 owner model.
Run the unchanged prior independent model; it should report 54/54 on the new
bytes, but that result is not a substitute for fresh independent attacks.
Reconfirm the corrected r1 hash, origin/directive controls, mandatory
`DOWN-001` through `DOWN-012`, census closure, consensus/network/schema
identities, excluded legacy import, fork choice, no-checkpoint policy, and all
downstream prohibitions. Stop on any runtime or Cargo delta.

## Hash reproduction

Export raw committed bytes rather than a line-ending-converted checkout:

```powershell
$token = [guid]::NewGuid().ToString('N')
$zip = Join-Path ([IO.Path]::GetTempPath()) "vision-r4-review-$token.zip"
$dir = Join-Path ([IO.Path]::GetTempPath()) "vision-r4-review-$token"
git -c core.autocrlf=false archive --format=zip --output=$zip <R4-COMMIT> -- docs
Expand-Archive -LiteralPath $zip -DestinationPath $dir
```

Compare every required input with
`VISION_STRICT_HEIGHT_V1_6_R4_REVIEW_INPUT_SHA256.txt` and record the exact
commit, tree, clean status, commands, and tool versions.

## Deliverables and disposition

Return the input hashes, models, full findings ledger, evidence, limitations,
and exactly one disposition:

- **APPROVE R4 CORRECTIONS FOR POST-REVIEW OWNER ACCEPTANCE**;
- **REVISE AND RE-REVIEW**; or
- **REJECT DESIGN**.

Approval requires zero open Critical, High, Medium, or Low findings in this
correction scope. It does not authorize implementation. An approved object
still requires a separate owner disposition and separately named implementation
authorization.
