# Vision-Core v1.6-r3 Independent Verification Evidence

## Identity and environment

- Review date: `2026-08-21`
- Commit: `8dcea05860902dbcf7dd8eed11ce8dbedc183e8e`
- Tree: `9eb9c49c771ddd81d49f99b7eccf7ccb70bdfc10`
- Direct parent: `c8144e6010fa974a87e001d93fe8c9b44f0b5647`
- Source worktree status: clean before and after review
- Git: `2.55.0.windows.2`
- Windows PowerShell: `5.1.26100.9168`
- PowerShell: `7.6.4`

The exact docs tree was exported with:

```powershell
git -c core.autocrlf=false archive --format=zip --output=<review.zip> `
  8dcea05860902dbcf7dd8eed11ce8dbedc183e8e -- docs
Expand-Archive -LiteralPath <review.zip> -DestinationPath <review-dir>
```

Review export ZIP SHA-256:
`9aece71a18795bc8a25ee7b505287592a1e7020dfb1fc97840c20a6702b229fa`.

## R3 raw-input manifest

Manifest SHA-256:
`2469f506102855f570d21c750db496d7ccb5ac6be81989911fe85287c30e84ef`.

All 19 raw committed files matched:

```text
70cd36150f2df4a43b959ada4e8b5c5d85d2dda762c4b52be240d1f80eaa5ee6  docs/CONSENSUS_BOUNDARIES.md
b1efe86182122284223a0a4e1486e08ae358e6b9ca93167b05ab93dee42e91b4  docs/DECISIONS/0016_strict_parent_relative_height.md
c4b49e8221be20d1c0fa88897822916507349449f7fa2d4b432fc126ab530552  docs/TESTING_POLICY.md
6b1e3e61862d38ce322b49b0873dd4299159a6c27ee72b55ccc3025af1046802  docs/exchange/VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md
fae10a8475dda783283bdbc8d8e33e7b5e5949c8a9372d2473c6a43dcf58a64d  docs/exchange/VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md
9897a2f2d1654fccc5831b3bc01a542c894c5fcaefe2ab09773885651f3af407  docs/exchange/VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md
cb2c30999bf7b7f73a50d20e60a2dc140a4d69a344b38d6c372acad490b9dd6b  docs/exchange/VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md
9302a8c02039b01f520f18b8d0c4ab9543eae435677cc705d0a60a69143ef41c  docs/exchange/VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md
b157cc0ef5db68cfd08637b9248747c4ffc5d6877cacf423b93659041d0beb64  docs/exchange/VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R3.md
39f2c44624a89226d2a800bbce63568d49bd121d64850d6cf0ee51121622119e  docs/exchange/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REREVIEW_PACKAGE_R3.md
14e9d40dc4da80da9d2f7bd0871e5ad676ad97d11393922b0304a4a0c27a272e  docs/exchange/VISION_STRICT_HEIGHT_V1_6_R2_POST_REVIEW_OWNER_ACCEPTANCE.md
ba5bbd82622c804d2d18dc623cf3684b56428f1f5c95890cc2b7d0a6da740a11  docs/exchange/VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R3.md
952eda925bb9ac9bdb292bad71a4dfa557367c33c883750a46312ad37377bad9  docs/exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md
c1ce1cdc6ee629736075b63ae674edf4db4f17a06ad4985dc1c0f406e68faa45  docs/exchange/review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1
149b728b0b122fa78740c70a2d5cd56dcfb6b2d5cb0ecf55054c2f4742902303  docs/exchange/review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL_EVIDENCE.md
f4f276eae64073816e94ae1fbc4a4f72d072f4baffb212e3ac526d172715cf3a  docs/exchange/review/VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_REREVIEW_REPORT.md
add0440f436208613d837b4f16b3ed907c50c6c248511cfd5664bdaa6b985cb5  docs/exchange/review/VISION_STRICT_HEIGHT_V1_6_R2_REREVIEW_FINDINGS.md
66a6cc7815dfc9d4883dd4b74e27849708dca89812e5f82109eb43e5c683c4d3  docs/exchange/review/VISION_STRICT_HEIGHT_V1_6_R3_OWNER_MODEL_EVIDENCE.md
14094b6835863a265691c1a09d37720326472b765fc9da97aa0fdcac5cf045a1  docs/exchange/review/strict_height_r3_design_conformance_model.ps1
```

## Preserved r1 raw-object hashes

Exported from the first Git object containing the preserved review artifacts,
the accepted r2 commit `06445a841f8273e48c7921f8a7ba0f146c6c80b4`:

| Artifact | Result | SHA-256 |
| --- | --- | --- |
| R1 report | PASS | `53099f3545e0a73b045e28cd4df3744e54083b435362fb59d41c36786011e56f` |
| R1 findings | PASS | `a5cd6ce5c49d8ba38fd81a292837a2205b8424ebb3ccb80415904319f0a62af5` |
| R1 model evidence | PASS | `545a0850c6519534cc53d792e5342371cd1cbb143dc43f9ca8a8400263c9f8dd` |
| R1 model | PASS | `9fbb73ab798e50d6a5e4acb541bc9b240358d4a15c5bc00a49b978d84e4eaf8b` |
| R1 input manifest | PASS | `ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5` |

## Model commands and results

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  .\docs\exchange\review\VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1
# SUMMARY pass=64 fail=0 total=64

powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  .\docs\exchange\review\strict_height_r3_design_conformance_model.ps1
# SUMMARY pass=50 fail=0 total=50

pwsh -NoProfile -File `
  .\VISION_STRICT_HEIGHT_V1_6_R3_INDEPENDENT_MODEL.ps1 -DocsRoot <raw-export>\docs
# SUMMARY pass=46 fail=8 total=54; exit 1 as designed
```

The supplied models also reproduced 64/64 and 50/50 under PowerShell 7.6.4.
The independent failures are:

- five stale governing/normative r2 references;
- missing metadata/filesystem-overhead capacity accounting;
- missing actual post-copy reserve check; and
- missing complete-marker rename durability barrier.

## Scope audit

`git diff --name-only 890c98a…8dcea05 -- src Cargo.toml Cargo.lock` returned
zero paths. `git diff --check c8144e6..8dcea05` passed. No database was opened,
no Core/VeraCrypt executable ran, no network or remote was changed, and no
owner/reviewer signature was created.

