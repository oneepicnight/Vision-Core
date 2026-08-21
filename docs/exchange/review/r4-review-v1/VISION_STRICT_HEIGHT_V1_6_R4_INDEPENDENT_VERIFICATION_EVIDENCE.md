# Vision-Core v1.6-r4 Independent Verification Evidence

## Identity and isolation

| Item | Observed value |
| --- | --- |
| Review commit | `bb54376cbe8846666ba6689e88816a85cfe03ee7` |
| Review tree | `38bc9386d85bf169bfb64f8b6a2c069057c25fe8` |
| Parent | `4fb6dcfacab0575d4217d8568fb481e064c43d90` |
| Source worktree | clean |
| Raw docs archive | `Vision-Core-strict-height-v1.6-r4-independent-rereview.zip` |
| Raw archive SHA-256 | `baf9fc6af5bc238bb9f94a37a60f644a94230f80b770fc47fa2db2503c9c203f` |
| Export method | `git -c core.autocrlf=false archive --format=zip ... -- docs` |

The later status-only tip was observed but not substituted for the candidate.
No source repository file was changed.

## Manifest reproduction

The raw r4 manifest contains 29 entries. Each SHA-256 was recomputed from the
raw archive export and matched. Its own SHA-256 is:

```text
b69ad488328d59e99e9c4b832ecff59657d75c733fdd245418829d4081784938
```

The preserved r3 output manifest contains six entries. All matched; the
manifest SHA-256 is:

```text
8aeffc7ec62cfba278349f51cab3bc85c259be937cb188a4d904fbcdea96bc78
```

## Model reproduction

| Model | PowerShell 7.6.4 | Windows PowerShell 5.1.26100.9168 |
| --- | ---: | ---: |
| r2 independent | 64/64 PASS | 64/64 PASS |
| r3 owner | 50/50 PASS | 50/50 PASS |
| preserved r3 independent | 54/54 PASS | 54/54 PASS |
| r4 owner | 75/75 PASS | 75/75 PASS |
| fresh r4 independent | 45 PASS / 1 FAIL | 45 PASS / 1 FAIL |

The independent failure is deterministic:

```text
IND-R4-AUTH-005
expected: NoIndexedStaleNormativeR2Plan
actual:   IndexedStaleNormativeR2Plan
```

The owner model's five authority checks read ADR 0016, the consensus
specification, and the r3-named rollout only. It therefore passes while the
repository's generic indexed rollout still selects the r2 authority chain.

## Exact stale objects

| Path | Git blob | SHA-256 | Relevant lines |
| --- | --- | --- | --- |
| `docs/exchange/VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md` | `63e9d6feb722ab717b7b40e1e1e1c363bb1e3562` | `b351da4decb6b103f5e35567bc8938eeb171f1b2e702adb94080e7803c16a90f` | 11–15: says the plan is governed by r1 migration plus r2 downgrade and r2 incident documents |
| `docs/exchange/README.md` | `a9ad065c8b3d35596f4e69c626461716895d4afd` | `2e145c5497a53cbd9eeab627c92c5dc310899eae86c0aec8c4295e1febbfe4db` | 68: generic v1.6 rollout link selects the stale file; 70–71: r2 control links lack historical/non-governing labels |

Neither object appears in
`VISION_STRICT_HEIGHT_V1_6_R4_REVIEW_INPUT_SHA256.txt`.

## Capacity attacks

The fresh model covered unsigned policy; zero/invalid allocation unit;
unreviewed/ambiguous allocation adapter; arithmetic overflow and conversion;
sparse/compressed/unsupported state; source growth; metadata and filesystem
overhead budget overruns; concurrent reserve loss; destination-manifest
mismatch; insufficient post-copy reserve; attempt-budget exceedance; retained
count exceedance; and retained allocated-byte exceedance. All fail closed or
remain `INCOMPLETE` as required.

## Durability attacks

The fresh model covered temp flush/reopen failure; rename failure or
replacement; unsupported adapter; directory persistence failure; final reopen
failure; file-identity mismatch; byte/hash/state mismatch; binding mismatch;
and failure of the final post-copy gate. All prevent sled open and retain
`INCOMPLETE` as required.

## Commands

Representative commands (paths shortened here only for readability):

```powershell
git -C <repo> rev-parse bb54376cbe8846666ba6689e88816a85cfe03ee7
git -C <repo> rev-parse 'bb54376cbe8846666ba6689e88816a85cfe03ee7^{tree}'
git -C <repo> status --short
git -C <repo> diff --name-only 890c98a02c7147e166805fe52002d22d1fcd81f9..bb54376cbe8846666ba6689e88816a85cfe03ee7 -- Cargo.toml Cargo.lock src
git -C <repo> -c core.autocrlf=false archive --format=zip --output=<raw.zip> bb54376cbe8846666ba6689e88816a85cfe03ee7 -- docs
Get-FileHash -Algorithm SHA256 -LiteralPath <file>
pwsh -NoProfile -File <model> -DocsRoot <raw-export>\docs
powershell.exe -NoProfile -ExecutionPolicy Bypass -File <model> -DocsRoot <raw-export>\docs
rg -n -i -C 2 'DOWNGRADE_PREVENTION_R2|INCIDENT_RESPONSE_RUNBOOK_R2|r2 downgrade|r2 incident' <raw-export>\docs
```

## Tools

- Git `2.55.0.windows.2`
- PowerShell `7.6.4`
- Windows PowerShell `5.1.26100.9168`
- ripgrep `15.1.0`
