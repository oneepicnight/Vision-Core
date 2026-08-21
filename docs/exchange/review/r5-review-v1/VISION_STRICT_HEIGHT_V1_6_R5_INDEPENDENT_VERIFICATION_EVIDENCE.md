# Vision-Core v1.6-r5 Independent Verification Evidence

## Bound object

| Item | Observed value |
| --- | --- |
| Commit | `412a4f17e2eb6de23505e1bc16c66f986066ea34` |
| Tree | `b4981205be247e3e8e5c7d918b69693b623bcec7` |
| Parent | `c438d3c90905d2fe79f1f19667b6289c91ef7888` |
| Branch | `research/vision-core-strict-height-v1-6-census` |
| Worktree | clean |
| Runtime/Cargo delta | empty |
| Raw export | `git -c core.autocrlf=false archive --format=zip ... -- docs` |
| Raw archive size | 956,935 bytes |
| Raw archive SHA-256 | `8e80f94646c32b6304ca0af25bfdf47b6ca4bf50bd4008487317ead23eb10990` |

## R5 input manifest

- 47 data rows
- 0 duplicate paths
- 0 missing files
- 0 hash mismatches
- manifest SHA-256:
  `66aa229c4309bc372cc5509418bfd4bd5dd1b8c928bd9ed62de6b521f2f5ac70`

Critical authority paths each occur exactly once:

- exchange index;
- ADR 0016;
- historical r2 rollout, downgrade, and incident documents;
- normative r3 rollout, downgrade, and incident documents;
- r4 independent model and complete r4 review output;
- r5 package, response, owner model, and owner-model evidence.

## Independent index parsing

The fresh model parsed every Markdown link in `docs/exchange/README.md`,
normalized local targets, and grouped the authority targets.

Observed:

```text
current r3 rollout links: 1
historical r2 authority links: 3
historical r2 links missing Historical/non-governing label: 0
generic/current links reaching historical rollout: 0
duplicate historical authority targets: 0
```

The historical rollout remains internally unchanged and still describes its r2
context. Its safe classification comes from current index and ADR authority,
not from rewriting accepted historical bytes.

## Historical identities

| Artifact | SHA-256 | Result |
| --- | --- | --- |
| r2 rollout | `b351da4decb6b103f5e35567bc8938eeb171f1b2e702adb94080e7803c16a90f` | PASS |
| r2 downgrade prevention | `3edbdd4f4c3a23e620c0df0bde51cab13808b93cc6885ad65b91b7e304db2e07` | PASS |
| r2 incident runbook | `2e263861d1b79873d18209750d0812224bd886a3d6ca8782cbc77cdf5e7f894f` | PASS |
| r4 public review manifest | `d40b0efa55d968cecae9fc70fe952e16301ea9a2792882c85231985be42f6fb6` | PASS; 6/6 entries |

## Model results

| Model | PowerShell 7.6.4 | Windows PowerShell 5.1.26100.9168 |
| --- | ---: | ---: |
| r2 owner | 29/29 | 29/29 |
| r2 independent | 64/64 | 64/64 |
| r3 owner | 50/50 | 50/50 |
| r3 independent | 54/54 | 54/54 |
| r4 owner | 75/75 | 75/75 |
| r4 independent | 46/46 | 46/46 |
| r5 owner | 83/83 | 83/83 |
| fresh r5 independent | 27/27 | 27/27 |

All exits were zero.

## Link resolution

Across the 37 Markdown files in the r5 manifest, the independent scan checked
189 local links. Of those, 188 resolved inside the docs-only raw export. The
remaining link is `docs/CURRENT_STATUS.md -> ../SECURITY.md`; `SECURITY.md`
exists at the reviewed Git commit but is intentionally outside the `-- docs`
archive. No missing committed target was found.

## Representative commands

```powershell
git -C <repo> status --short --branch
git -C <repo> show -s --format='%H%n%T%n%P%n%cI%n%s' 412a4f17e2eb6de23505e1bc16c66f986066ea34
git -C <repo> diff --name-only 890c98a02c7147e166805fe52002d22d1fcd81f9..412a4f17e2eb6de23505e1bc16c66f986066ea34 -- Cargo.toml Cargo.lock src
git -C <repo> -c core.autocrlf=false archive --format=zip --output=<raw.zip> 412a4f17e2eb6de23505e1bc16c66f986066ea34 -- docs
Get-FileHash -Algorithm SHA256 -LiteralPath <manifest-input>
pwsh -NoProfile -File <model> -DocsRoot <raw-export>\docs
powershell.exe -NoProfile -ExecutionPolicy Bypass -File <model> -DocsRoot <raw-export>\docs
rg -n -F 'VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md' <raw-export>\docs
```

## Tools

- Git `2.55.0.windows.2`
- PowerShell `7.6.4`
- Windows PowerShell `5.1.26100.9168`
- ripgrep `15.1.0`
