# Vision-Core v1.6-r3 — Independent Re-review Package

- Status: third corrected design proposed for fresh independent adversarial
  re-review
- Accepted r2 commit: `06445a841f8273e48c7921f8a7ba0f146c6c80b4`
- Accepted r2 tree: `21bf475c5e02de3fe147f5f6f228c4e8d784fb01`
- Runtime baseline: `890c98a02c7147e166805fe52002d22d1fcd81f9`
- R3 candidate identity: the reviewer must record the exact containing commit
  and tree from the isolated branch tip; this package does not predeclare its
  own containing commit
- Runtime/Cargo change: none permitted
- Implementation, migration, merge, release, deployment, VIS timelocks,
  Desktop, wallet, and Vision Exchange production: **NO-GO**

## Mandate

Determine independently whether r3 closes `SH16-R2-013` through
`SH16-R2-016` without reopening any accepted r2 invariant. Review one immutable
clean commit. Do not modify runtime source, Cargo, databases, preserved r2
review evidence, Desktop, Exchange runtime, remotes, tags, releases, or
networks.

## Required inputs

1. [ADR 0016](../DECISIONS/0016_strict_parent_relative_height.md)
2. [r2 owner acceptance](VISION_STRICT_HEIGHT_V1_6_R2_POST_REVIEW_OWNER_ACCEPTANCE.md)
3. [r3 review response](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R3.md)
4. [consensus specification](VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
5. [r1 database migration protocol](VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md)
6. [r3 downgrade prevention](VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md)
7. [r3 incident runbook](VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md)
8. [adversarial matrix](VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
9. [r3 rollout/recovery plan](VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md)
10. [r2 independent report](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_REREVIEW_REPORT.md)
11. [r2 independent findings](review/VISION_STRICT_HEIGHT_V1_6_R2_REREVIEW_FINDINGS.md)
12. [r2 independent model evidence](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL_EVIDENCE.md)
13. [r2 independent model](review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1)
14. [r3 owner model evidence](review/VISION_STRICT_HEIGHT_V1_6_R3_OWNER_MODEL_EVIDENCE.md)
15. [r3 owner model](review/strict_height_r3_design_conformance_model.ps1)
16. [census signature-gate closeout](VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md)
17. [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
18. [Testing Policy](../TESTING_POLICY.md)
19. `review/VISION_STRICT_HEIGHT_V1_6_R3_REVIEW_INPUT_SHA256.txt`, generated
    from the exact raw Git blobs staged for the isolated r3 design object

The preserved r1 re-review artifacts have these raw Git/export SHA-256 values:

| Artifact | SHA-256 |
| --- | --- |
| R1 re-review report | `53099f3545e0a73b045e28cd4df3744e54083b435362fb59d41c36786011e56f` |
| R1 findings | `a5cd6ce5c49d8ba38fd81a292837a2205b8424ebb3ccb80415904319f0a62af5` |
| R1 model evidence | `545a0850c6519534cc53d792e5342371cd1cbb143dc43f9ca8a8400263c9f8dd` |
| R1 independent model | `9fbb73ab798e50d6a5e4acb541bc9b240358d4a15c5bc00a49b978d84e4eaf8b` |
| R1 input manifest | `ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5` |

The final row restores the `8` omitted in the r2 package table. Do not edit the
r2 package or any preserved r1 artifact.

## Required attacks

### `SH16-R2-013` — startup evidence-copy contract

Independently attempt to make the evidence destination resolve to a root/home/
workspace, strict root, active store, staging/store directory, ancestor,
descendant, alias, hard-linked identity, bind mount, symlink, junction, mount
redirection, reparse point, or the active-store physical volume. Every case
must fail before sled open.

Attack unsigned or inconsistent capacity fields, arithmetic overflow,
insufficient actual free bytes, projected count/byte ceilings, concurrent or
reused attempt IDs, absent/unflushed incomplete markers, interrupted copies,
source mutation, destination mismatch, and absent/unflushed complete markers.
No failed case may reach quarantine open.

Verify incomplete/failed/incident/non-superseded evidence is never deleted by
startup. Verify a signed stopped-node backup binds the attempt and manifest
before supersession. Verify minimum retention and separate owner-authorized
offline destruction. Verify a retention ceiling halts rather than deletes.

### `SH16-R2-014` — declared hash

Export the r1 files from their original Git object with
`core.autocrlf=false`. Confirm the r1 input manifest is byte-preserved and its
SHA-256 is exactly:

```text
ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5
```

### `SH16-R2-015` — owner-model evidence

Rerun the preserved r2 owner model without editing it, then run the separate r3
owner model. Confirm both forbidden first-direction bindings are denied. Attack
conflicting channel hashes, replay, expiry, wrong key, wrong launch ID, skipped
sequence, wrong prior hash, and missing owner countersignature. Create or adapt
an independent model; owner evidence alone cannot close this finding.

### `SH16-R2-016` — rollout gate

Confirm r3 Phase 4 explicitly requires `DOWN-001` through `DOWN-012`. Prove a
result containing only `DOWN-001` through `DOWN-009` cannot pass mechanical
downgrade qualification.

### Preserved boundaries

Reconfirm strict height, terminal height, protocol/ruleset/schema identity,
copy-before-open migration, origin-bound incident recovery, channel authority,
fork choice, no checkpoint finality, excluded legacy import, census closure,
and every downstream NO-GO boundary. Stop on any runtime or Cargo delta.

## Hash reproduction

The final reviewer must hash raw committed bytes, not a line-ending-converted
working tree:

```powershell
$reviewToken = [guid]::NewGuid().ToString('N')
$reviewZip = Join-Path ([IO.Path]::GetTempPath()) "vision-r3-review-$reviewToken.zip"
$reviewDir = Join-Path ([IO.Path]::GetTempPath()) "vision-r3-review-$reviewToken"
git -c core.autocrlf=false archive --format=zip --output=$reviewZip <R3-COMMIT> -- docs
Expand-Archive -LiteralPath $reviewZip -DestinationPath $reviewDir
```

Compare every required input to
`VISION_STRICT_HEIGHT_V1_6_R3_REVIEW_INPUT_SHA256.txt`. Record checkout hashes
separately if useful.

## Deliverables and disposition

Return exact commit/tree/status, input hashes, commands, tool versions,
independent model and evidence, full findings ledger, limitations, and exactly
one disposition:

- **APPROVE R3 CORRECTIONS FOR POST-REVIEW OWNER ACCEPTANCE**;
- **REVISE AND RE-REVIEW**; or
- **REJECT DESIGN**.

Approval requires zero open Critical, High, Medium, or Low findings in this r3
correction scope. It does not authorize implementation or any downstream
action.

## Current gates

| Workstream | Status |
| --- | --- |
| Exact r2 design | **OWNER-ACCEPTED; PRESERVED** |
| Signed census / `SH16-005` | **CLOSED; COMPLETE THRESHOLD; NOT WAIVED** |
| R3 corrections | **PROPOSED; OWNER MODEL 50/50 PASS** |
| Fresh r3 independent review | **PENDING** |
| R3 post-review owner acceptance | **PENDING** |
| Core implementation and migration | **NO-GO** |
| Merge, release, and deployment | **NO-GO** |
| VIS timelocks | **NO-GO** |
| Vision Exchange production | **NO-GO** |
