# Vision-Core v1.6-r2 — Independent Re-review Package

- Status: second corrected design proposed for independent adversarial re-review
- R1 reviewed commit: `2586fad9ea81e45d9ddbc1418c9b60943abf1b53`
- R1 disposition: **REVISE AND RE-REVIEW**
- R2 candidate: record the clean full `HEAD` and tree of
  `design/vision-core-strict-height-v1-6-r2`
- Runtime baseline: `890c98a02c7147e166805fe52002d22d1fcd81f9`
- Runtime/Cargo change: none permitted
- Implementation, migration, merge, release, deployment, VIS timelocks, and
  Vision Exchange production: **NO-GO**

## Mandate

Determine independently whether r2 closes `SH16-003`, `SH16-R1-010`,
`SH16-R1-011`, and `SH16-R1-012` without reopening any closed finding. Review
one immutable clean commit. Do not modify runtime source, Cargo, databases,
Desktop, Exchange runtime, remotes, tags, releases, or networks.

## Required inputs

1. [ADR 0016](../DECISIONS/0016_strict_parent_relative_height.md)
2. [r2 review response](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R2.md)
3. [consensus specification](VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
4. [r1 database migration protocol](VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md)
5. [r2 downgrade prevention](VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R2.md)
6. [r2 incident runbook](VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R2.md)
7. [network/database census template](VISION_STRICT_HEIGHT_V1_6_NETWORK_CENSUS_ATTESTATION_R1.md)
8. [r2 adversarial matrix](VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
9. [r2 rollout/recovery plan](VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md)
10. [r1 independent re-review report](review/VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_REREVIEW_REPORT.md)
11. [r1 complete findings](review/VISION_STRICT_HEIGHT_V1_6_R1_REREVIEW_FINDINGS.md)
12. [r1 model evidence](review/VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_MODEL_EVIDENCE.md)
13. [r1 independent model](review/VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_MODEL.ps1)
14. [r1 reviewed-input manifest](review/VISION_STRICT_HEIGHT_V1_6_R1_REVIEW_INPUT_SHA256.txt)
15. [r2 owner model evidence](review/VISION_STRICT_HEIGHT_V1_6_R2_OWNER_MODEL_EVIDENCE.md)
16. [r2 owner design model](review/strict_height_r2_design_conformance_model.ps1)
17. Initial review artifacts and model under `review/`
18. [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
19. [Testing Policy](../TESTING_POLICY.md)

The five r1 re-review artifacts are byte-preserved with these SHA-256 values:

| Artifact | SHA-256 |
| --- | --- |
| R1 re-review report | `53099f3545e0a73b045e28cd4df3744e54083b435362fb59d41c36786011e56f` |
| R1 findings | `a5cd6ce5c49d8ba38fd81a292837a2205b8424ebb3ccb80415904319f0a62af5` |
| R1 model evidence | `545a0850c6519534cc53d792e5342371cd1cbb143dc43f9ca8a8400263c9f8dd` |
| R1 independent model | `9fbb73ab798e50d6a5e4acb541bc9b240358d4a15c5bc00a49b978d84e4eaf8b` |
| R1 input manifest | `ec9bcc0635aaadb16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5` |

Inspect the unchanged source paths identified by the r1 report. Stop if any
runtime or Cargo delta exists from the baseline.

## Required attacks

### Exhaustive incident graph

Independently enumerate the runbook graph. At minimum prove:

- `STAGED -> HALT_DECLARED` is allowed;
- `PARTIAL_LAUNCH -> HALT_DECLARED` is allowed;
- `ACTIVE -> HALT_DECLARED` remains allowed;
- every halt reaches `EVIDENCE_FROZEN`;
- pre-active evidence can terminate at `LAUNCH_ABORTED`;
- pre-active recovery reaches `REQUALIFYING -> STAGED` and repeats partial
  launch;
- active recovery reaches `REQUALIFYING -> RESUME_AUTHORIZED -> ACTIVE`;
- pre-active origin cannot use `RESUME_AUTHORIZED`;
- active origin cannot return to `STAGED`;
- `LAUNCH_ABORTED` has no outgoing edge for that launch ID;
- reset/new-network remains separately governed; and
- no edge reaches protocol 4.

Model immutable halt-time `origin_state`, post-evidence `recovery_target`,
continuing sequence and prior-hash chain, terminal abort, and the new launch-ID/
root-chain requirement.
Distinguish signed local halt records from network-state transitions.

### Channel authority

Verify one valid configured channel is sufficient only for halt and evidence
freeze. Verify the first post-evidence recovery/abort direction also requires
an owner/release-key countersignature. Verify activation, recovery direction,
cohort amendment, `RETURN_TO_STAGED`, and `RESUME_AUTHORIZED` require identical
directive hashes
through both configured channels. Attack missing channels, conflicting hashes,
replay, expiry, wrong key/launch, skipped sequence, and compromised IC/owner
paths.

### Startup ordering

Confirm Phase 1 can inspect only filesystem paths, links/reparse points,
immutable controls, and namespace residue without sled. Confirm it makes no
internal-key claim. Confirm Phase 2 occurs after a verified sealed pre-open
copy, opens only the strict schema-2 store in quarantine mode, records possible
sled recovery writes, and validates magic/schema/ruleset/epoch/sentinel/key
allowlist before chain loading, application writes, or services. Challenge
copy cost, retention, failure, and evidence sufficiency as design contracts.

### Preserved findings

Reconfirm migration admission, physical downgrade isolation, terminal height,
protocol identity, strict fork-choice ordering, no checkpoint finality, census
status, and Exchange boundaries. The census is unexecuted and cannot be marked
passed by this review.

## Independent model

Rerun both preserved models first. The r1 model is expected to retain its
historical 30-pass/1-fail result because it models the reviewed r1 graph.
Create a separate r2 model; do not rewrite historical evidence. It must include
all `INC-013` through `INC-021`, `DOWN-010` through `DOWN-012`, every allowed
edge, representative denied cross-origin edges, and directive-channel rules.
Zero r2 model failures are required for approval.

## Hash reproducibility

Declared evidence hashes refer to raw Git object/export bytes, not CRLF/LF-
converted working-tree files. Reproduce them with a temporary raw export:

```powershell
$reviewToken = [guid]::NewGuid().ToString('N')
$reviewZip = Join-Path ([IO.Path]::GetTempPath()) "vision-r2-review-$reviewToken.zip"
$reviewDir = Join-Path ([IO.Path]::GetTempPath()) "vision-r2-review-$reviewToken"
git -c core.autocrlf=false archive --format=zip --output=$reviewZip HEAD -- docs/exchange/review
Expand-Archive -LiteralPath $reviewZip -DestinationPath $reviewDir
Get-FileHash -Algorithm SHA256 (Join-Path $reviewDir 'docs/exchange/review/*')
```

Record working-tree hashes separately if useful; never compare them to a raw-
object manifest without accounting for checkout conversion.

## Deliverables and disposition

Return exact commit/tree/status, input hashes, commands, source paths, model,
model evidence, full findings ledger, limitations, census status, and exactly
one disposition:

- **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**;
- **REVISE AND RE-REVIEW**; or
- **REJECT DESIGN**.

Approval requires zero open Critical or High findings. It does not complete the
census or authorize any runtime, migration, release, deployment, timelock,
wallet, or Exchange action.

## Current gates

| Workstream | Status |
| --- | --- |
| Initial v1.6 review | **FAIL — REVISE AND RE-REVIEW** |
| R1 re-review | **FAIL — REVISE AND RE-REVIEW** |
| R2 design | **PROPOSED FOR INDEPENDENT RE-REVIEW** |
| Census | **PENDING; NOT WAIVED** |
| Post-review owner acceptance | **PENDING / BLOCKED** |
| Core implementation and migration | **NO-GO** |
| Merge, release, and deployment | **NO-GO** |
| VIS timelocks | **NO-GO** |
| Vision Exchange production | **NO-GO** |