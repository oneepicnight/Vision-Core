# Vision-Core v1.6-r5 — Independent Re-review Package

- Status: indexed-authority correction proposed for fresh independent review
- Accepted r2 commit/tree: `06445a841f8273e48c7921f8a7ba0f146c6c80b4` /
  `21bf475c5e02de3fe147f5f6f228c4e8d784fb01`
- Rejected r4 commit/tree: `bb54376cbe8846666ba6689e88816a85cfe03ee7` /
  `38bc9386d85bf169bfb64f8b6a2c069057c25fe8`
- R4 disposition: **REVISE AND RE-REVIEW**
- R5 candidate identity: reviewer records the exact containing commit/tree
- Runtime/Cargo change: none permitted
- Implementation and every downstream action: **NO-GO**

## Mandate

Determine whether r5 closes `SH16-R4-020`, and therefore completes
`SH16-R3-017`/`SH16-R2-013`, without changing historical r2 bytes or reopening
any closed capacity, durability, origin, evidence-hash, or rollout finding.
Review one clean immutable commit. Do not modify source, Cargo, databases,
review evidence, remotes, tags, releases, Desktop, wallet, or Exchange systems.

## Required authority surface

The exact raw manifest must include and the reviewer must inspect:

- `docs/exchange/README.md`;
- `docs/DECISIONS/0016_strict_parent_relative_height.md`;
- the current consensus specification and normative r3 rollout, downgrade, and
  incident documents;
- byte-preserved historical r2 rollout, downgrade, and incident documents;
- the r2 owner acceptance and r3/r4 independent dispositions;
- the r4 independent report, findings, evidence, limitations, model, and
  output manifest;
- all supplied r2/r3/r4/r5 models and evidence;
- the r3/r4 review-input manifests and r5 review-input manifest; and
- this package and the r5 response.

`VISION_STRICT_HEIGHT_V1_6_R5_REVIEW_INPUT_SHA256.txt` is controlling for the
complete path list and exact raw Git blob hashes. It must include both
`docs/exchange/README.md` and
`docs/exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md`.

The historical rollout must retain raw SHA-256
`b351da4decb6b103f5e35567bc8938eeb171f1b2e702adb94080e7803c16a90f`.
Do not edit it merely to remove its historical r2 language.

## Required authority attacks

1. Enter through `docs/exchange/README.md`; the current rollout link must reach
   `VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md`.
2. Search the index for every link to the unversioned historical rollout and
   r2 downgrade/incident documents. Each must be explicitly labeled
   `Historical/non-governing`.
3. Prove no generic/current index label reaches the unversioned historical
   rollout.
4. Confirm ADR 0016 independently labels the unversioned rollout
   historical/non-governing while naming the r3 rollout/downgrade/incident
   documents normative.
5. Confirm the r5 manifest authenticates the index, historical alias, current
   normative documents, and model that performs these checks.
6. Add or adapt an independent model. Supplied owner checks are evidence, not
   independent approval.

## Preserved-gate reproduction

Reproduce the supplied 64/64 r2, 50/50 r3, 54/54 preserved independent r3,
75/75 r4, and r5 owner-model results. Run the unchanged fresh r4 independent
model against the r5 bytes; its prior indexed-authority failure should pass.
Reconfirm capacity and durability remain closed, `DOWN-001` through `012`
remain mandatory, historical hashes remain intact, and runtime/Cargo delta is
empty.

## Raw-byte reproduction

```powershell
$token = [guid]::NewGuid().ToString('N')
$zip = Join-Path ([IO.Path]::GetTempPath()) "vision-r5-review-$token.zip"
$dir = Join-Path ([IO.Path]::GetTempPath()) "vision-r5-review-$token"
git -c core.autocrlf=false archive --format=zip --output=$zip <R5-COMMIT> -- docs
Expand-Archive -LiteralPath $zip -DestinationPath $dir
```

Compare the exported files with
`VISION_STRICT_HEIGHT_V1_6_R5_REVIEW_INPUT_SHA256.txt`. Record exact commit,
tree, clean status, raw hashes, commands, tool versions, independent model,
findings, evidence, and limitations.

## Disposition

Return exactly one:

- **APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE**;
- **REVISE AND RE-REVIEW**; or
- **REJECT DESIGN**.

Approval requires zero open Critical, High, Medium, or Low findings in scope.
It does not authorize implementation or any downstream action.
