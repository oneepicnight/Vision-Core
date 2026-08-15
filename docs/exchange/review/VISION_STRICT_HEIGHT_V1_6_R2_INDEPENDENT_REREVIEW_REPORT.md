# Vision-Core v1.6-r2 Independent Adversarial Re-review

## Final disposition

**APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**

R2 closes the remaining HIGH incident finding. The exhaustive graph now has
legal, origin-bound halt and evidence paths from `STAGED`, `PARTIAL_LAUNCH`,
and `ACTIVE`; pre-active abort/return cannot cross into active resume; active
recovery cannot return to staging; directive sequence and target binding
continue through recovery; and no path reaches protocol 4. The channel and
startup-order corrections also resolve the two r1 subsidiary findings.

The independent r2 model passes 64/64 vectors. No open Critical or High
finding remains. One MEDIUM pre-implementation copy-destination contract and
three LOW evidence/documentation findings remain. The signed census is still
pending and not waived. Therefore this approval does not record owner
acceptance or authorize implementation, migration, merge, release, deployment,
VIS timelocks, wallet exposure, or Vision Exchange production.

## Exact review object and isolation

| Item | Value |
| --- | --- |
| Repository | `C:\Users\bighe\Documents\Codex\2026-08-14\referenced-chatgpt-conversation-this-is-an\work\Vision-Core-strict-height-v1.6-r2` |
| Candidate branch | `design/vision-core-strict-height-v1-6-r2` |
| Candidate commit | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` |
| Candidate tree | `21bf475c5e02de3fe147f5f6f228c4e8d784fb01` |
| Direct parent / reviewed r1 | `2586fad9ea81e45d9ddbc1418c9b60943abf1b53` |
| Runtime baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Candidate starting/final status | clean |
| Runtime/Cargo delta from baseline and r1 | none |
| Review branch | `review/vision-core-strict-height-v1-6-r2` |
| Review worktree | `C:\Users\bighe\Documents\Codex\2026-08-15\files-mentioned-by-the-user-vision\work\Vision-Core-strict-height-v1.6-r2-independent-rereview` |
| Review-only changes | uncommitted report, findings, model, evidence, and input-hash manifest |

The supplied branch, commit, tree, clean state, direct r1 ancestry, and
documentation-only delta all matched. No runtime source, Cargo file, database,
Desktop, Exchange runtime, remote ref, tag, release, process, or network was
modified.

## Inputs and integrity

`VISION_STRICT_HEIGHT_V1_6_R2_REVIEW_INPUT_SHA256.txt` records SHA-256 for all
reviewed Git-object bytes exported with `core.autocrlf=false`. Inputs included
the r2 package/response/runbook/downgrade/matrix/rollout documents, governing
ADR and policies, r1 migration/census documents, initial and r1 independent
evidence, owner model/evidence, and every unchanged source path inspected in
the prior reviews.

Raw Git export confirms the five r1 artifacts are byte-preserved. Four match
the r2 package table exactly. The r1 input manifest also matches its original
r1 output, but the r2 table omits one character from its declared value:

```text
declared: ec9bcc0635aaadb16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5
actual:   ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5
```

This is LOW `SH16-R2-014`, not evidence mutation. The raw-export procedure
correctly fixes r1's checkout-EOL ambiguity.

## Method, commands, and limits

Representative commands:

```powershell
git status --short --branch
git rev-parse HEAD
git rev-parse 'HEAD^{tree}'
git rev-parse 'HEAD^'
git diff --name-status 890c98a02c7147e166805fe52002d22d1fcd81f9..HEAD -- src Cargo.toml Cargo.lock
git diff --check 2586fad9ea81e45d9ddbc1418c9b60943abf1b53..HEAD
git -c core.autocrlf=false archive --format=zip ...
Get-FileHash -Algorithm SHA256 ...
rg -n 'EVIDENCE_FROZEN|RECOVERY_CANDIDATE|evidence location|DOWN-010' docs
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  .\docs\exchange\review\strict_height_independent_model.ps1
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  .\docs\exchange\review\VISION_STRICT_HEIGHT_V1_6_R1_INDEPENDENT_MODEL.ps1
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  .\docs\exchange\review\strict_height_r2_design_conformance_model.ps1
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  .\VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1
```

Environment and limits:

- Windows PowerShell 5.1 on Windows; local worktrees and raw temporary exports.
- No database was opened or created and no signed directive was issued.
- The unchanged current broad-validator defect was not dynamically reprobed;
  its source and prior byte-preserved reproductions remain identical.
- The optimized historical `0 -> u64::MAX` outcome remains unclaimed, exactly
  as in the initial review.
- Models assess normative design state/guards. They cannot prove Ed25519,
  canonical JSON, sled recovery, durable rename, reparse behavior, process
  shutdown, copy capacity, or four-node convergence without an implementation.

## Prior models and current source

| Model | Result |
| --- | --- |
| Initial independent model | 15 PASS, 0 FAIL |
| Historical r1 independent model | 30 PASS, 1 expected r1 failure |
| R2 owner model | 29 PASS, 0 FAIL |
| R2 independent model | **64 PASS, 0 FAIL** |

The historical r1 model continues to fail only
`PARTIAL_LAUNCH -> HALT_DECLARED`, as it should for the r1 graph. It was not
rewritten to make r2 pass.

Runtime remains byte-identical to the already reviewed baseline. The current
broad validator therefore still lacks parent-relative height enforcement and
retains the previously reproduced `[0,2]`, `[0,1,1]`, `[0,100,1]`, index panic,
and debug extreme-height behavior. R2 remains documentation only and claims no
runtime fix.

## Incident graph and origin/target guards

The r2 graph is exhaustive and coherent:

```text
DESIGN -> STAGED -> PARTIAL_LAUNCH -> ACTIVE

STAGED | PARTIAL_LAUNCH | ACTIVE
  -> HALT_DECLARED -> EVIDENCE_FROZEN

pre-active origin:
  EVIDENCE_FROZEN -> LAUNCH_ABORTED
  EVIDENCE_FROZEN -> RECOVERY_CANDIDATE -> REQUALIFYING -> STAGED

active origin:
  EVIDENCE_FROZEN -> RECOVERY_CANDIDATE -> REQUALIFYING
                  -> RESUME_AUTHORIZED -> ACTIVE
```

`HALT_DECLARED` fixes `origin_state` and `recovery_target=UNDECIDED`.
`EVIDENCE_FREEZE` repeats both. The first post-evidence direction binds a
target consistent with origin and requires IC plus owner signatures over the
same directive digest. Later directives repeat the immutable origin/target and
continue one launch-ID sequence/prior-hash chain.

The independent model verifies:

- all three halt origins and all allowed recovery edges;
- pre-active target must be `STAGED`, never `ACTIVE`;
- active target must be `ACTIVE`, never `STAGED`;
- pre-active origin cannot use `RESUME_AUTHORIZED`;
- active origin cannot return to `STAGED` or terminate as clean pre-active
  abort;
- `LAUNCH_ABORTED` is terminal for its launch ID;
- a retry requires new owner manifest, new launch ID, sequence zero, and null
  prior hash;
- reset/new-network target requires separate governance; and
- protocol 4 is unreachable from every halted/recovery state.

This closes HIGH `SH16-003` in design.

## Local halt and directive authority

A local halt is now explicitly separated from the network graph. An operator
may sign a `LOCAL_HALT_RECORD`, execute the shutdown sequence, and remain
halted indefinitely while waiting for network authority; it cannot fabricate
`HALT_DECLARED` or resume locally.

Transport thresholds are consistent:

- one authenticated channel is sufficient for valid signed halt/evidence-
  freeze safety action;
- a second later safety copy must match, while conflict causes investigation;
- activation, recovery direction, abort, return, resume, and cohort amendment
  require identical hashes through both configured channels;
- first direction additionally requires owner countersignature;
- wrong key/launch, expiry, replay/skipped sequence, broken prior hash, missing
  channel, or conflict fails closed; and
- suspected IC/owner key paths retain halt and prohibit enable/recovery.

This closes LOW `SH16-R1-011`.

## Two-phase database startup

R2 correctly separates the formerly impossible check order.

Phase 1 opens no sled store and checks only canonical filesystem paths,
links/reparse points, immutable controls, signed identities, unexpected paths,
and sibling/nested `chain.db`. It explicitly makes no internal-key claim.

Phase 2 requires a verified sealed pre-open evidence copy, opens only the
active schema-2 store in quarantine mode, records possible sled recovery
writes, checks magic/schema/ruleset/epoch/sentinel/key allowlist before chain
loading or application writes, then performs semantic ancestry/replay before
readiness. Mismatch closes unready and retains before/after evidence.

This closes MEDIUM `SH16-R1-010` and preserves the prior HIGH downgrade
closure. `DOWN-010`–`012` pass the independent model at design level.

One new MEDIUM issue remains: the “launch-manifest evidence location” is not in
the launch-manifest field list and lacks explicit distinct-path, non-nesting,
alias/reparse, capacity, attempt-state, interruption, and retention controls.
That must be specified before implementation so the pre-open copy cannot
recurse, contaminate the strict root/store, or exhaust storage. See
`SH16-R2-013`. The existing fail-closed/no-readiness rules keep this below HIGH
at the design-review stage.

## Owner-model differential

The owner model reports 29/29 for its listed vectors but does not enforce the
origin-derived target at the first direction edge. Direct calls accept both:

```text
EVIDENCE_FROZEN -> RECOVERY_CANDIDATE
  origin PARTIAL_LAUNCH, target ACTIVE = Allowed
  origin ACTIVE, target STAGED         = Allowed
```

The normative runbook prohibits both and the independent model returns
`Denied`. The owner model also lacks an explicit conflicting-hash vector even
though its evidence summary claims that coverage. This is LOW evidence finding
`SH16-R2-015`; it does not weaken the correct normative contract or the
independent 64/64 result.

## Preserved consensus, migration, network, and Exchange findings

- `SH16-001`: r1 migration remains copy-before-open, authenticated,
  interruption-safe, side-block quarantined, atomically activated, and
  restore-tested in design.
- `SH16-002`: strict root/path/schema/package isolation remains mechanical;
  supported protocol-4 configuration cannot address `store-v2.sled`.
- `SH16-004`: `MAX_BLOCK_HEIGHT=269_107_199` remains the terminal value; model
  confirms reward-shift quotients 127 at MAX and 128 at MAX+1. Implementation
  arithmetic/resource proof remains mandatory.
- `SH16-006`: protocol 5, diagnostic consensus 4, ruleset and schema mapping
  remain exact and non-reusable; out-of-band blocks still require strict
  validation.
- `SH16-008`: parent-relative validity precedes work eligibility; cumulative
  work selects only among valid branches; no checkpoint finality was added.
- `SH16-009`: strict height does not prove time, finality, timelock correctness,
  Bitcoin commitment safety, or cross-chain atomicity.

## Census gate

`SH16-005` remains open exactly as intended. The census template is adequate,
but it is unsigned and unexecuted. This review does not attest operator-list
completeness or absence of authoritative post-genesis production history.

The repository owner cannot record post-review acceptance until the signed
census passes. It must be repeated at implementation/release freeze. Contrary
history invalidates strict-from-genesis activation and returns the work to
lineage/design review.

## Findings

| Finding | R2 result |
| --- | --- |
| `SH16-001` | CLOSED / PRESERVED |
| `SH16-002` | CLOSED / PRESERVED |
| `SH16-003` | **CLOSED IN R2 DESIGN** |
| `SH16-004` | CLOSED IN DESIGN; implementation proof pending |
| `SH16-005` | OPEN EXTERNAL CENSUS GATE; not waived |
| `SH16-006`–`009` | CLOSED / PRESERVED |
| `SH16-R1-010` | CLOSED IN R2 DESIGN |
| `SH16-R1-011` | CLOSED IN R2 DESIGN |
| `SH16-R1-012` | CLOSED IN HASH METHOD |
| `SH16-R2-013` | OPEN MEDIUM — startup evidence-copy destination/lifecycle |
| `SH16-R2-014` | OPEN LOW — one incorrect declared SHA-256 |
| `SH16-R2-015` | OPEN LOW — owner-model cross-origin guard/coverage |
| `SH16-R2-016` | OPEN LOW — rollout Phase 4 omits `DOWN-010`–`012` |

Complete evidence and required corrections are in
`VISION_STRICT_HEIGHT_V1_6_R2_REREVIEW_FINDINGS.md`.

## Gates after this review

| Workstream | Status |
| --- | --- |
| Initial v1.6 review | **FAIL — REVISE AND RE-REVIEW** |
| R1 re-review | **FAIL — REVISE AND RE-REVIEW** |
| R2 independent re-review | **PASS — APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE** |
| Signed network/database census | **PENDING; NOT WAIVED** |
| Post-review owner acceptance | **PENDING / BLOCKED BY CENSUS** |
| Startup evidence-copy contract | **CORRECTION REQUIRED BEFORE IMPLEMENTATION AUTHORIZATION** |
| Core implementation and migration | **NO-GO** |
| Merge, release, and deployment | **NO-GO** |
| VIS timelocks | **NO-GO** |
| Vision Exchange production | **NO-GO** |

## Final disposition

**APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**
