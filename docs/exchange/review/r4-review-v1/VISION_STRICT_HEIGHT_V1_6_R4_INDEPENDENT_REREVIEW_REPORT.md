# Vision-Core v1.6-r4 Independent Re-review Report

- Review date: 2026-08-21, America/New_York
- Reviewed commit: `bb54376cbe8846666ba6689e88816a85cfe03ee7`
- Reviewed tree: `38bc9386d85bf169bfb64f8b6a2c069057c25fe8`
- Parent: `4fb6dcfacab0575d4217d8568fb481e064c43d90`
- Later status-only commit not reviewed as the candidate: `22cb6ed8a61dfcfaafb8e9db9eebc4b09dc192a9`
- Runtime/Cargo delta: none
- Database, remote, branch, tag, release, deployment, Desktop, wallet, timelock, and Exchange mutations: none

## Disposition

**REVISE AND RE-REVIEW**

The capacity and rename/directory-durability corrections close
`SH16-R3-018` and `SH16-R3-019`. The revised ADR, consensus specification, and
r3 rollout plan also select the r3 downgrade and incident documents correctly.
However, the exact r4 tree still exposes an unlabeled historical rollout plan
as the generic v1.6 rollout plan, and that plan explicitly declares the r2
downgrade and incident documents normative. This leaves `SH16-R3-017` open in
the complete review object and prevents closure of `SH16-R2-013`.

## Blocking finding

`SH16-R4-020` (MEDIUM): the active exchange index points “Strict-height rollout
and recovery plan v1.6” to
`VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md`. That indexed file says it
is governed by the r2 downgrade and r2 incident documents. Neither the index
entry nor its adjacent r2 downgrade/runbook entries labels them historical or
non-governing. The r4 29-input manifest omits both the index and this stale
plan, so its 29/29 result and the owner model cannot detect the conflict.

This is the same class of split-authority defect as `SH16-R3-017`, not a prose
cosmetic issue: a reviewer or operator entering through the repository index is
directed to the obsolete control chain.

## Required correction

Preserve the accepted r2 artifacts, but make navigation unambiguous:

1. make the generic/current rollout link resolve to the normative r3 rollout;
2. label every index link to the r2 rollout, downgrade, and incident artifacts
   explicitly historical and non-governing;
3. include the exchange index and any retained generic rollout alias in the
   next raw-Git review manifest; and
4. extend the authority model to scan the complete navigable authority surface,
   not only ADR 0016, the consensus specification, and the r3-named rollout.

If the historical r2 rollout must remain byte-preserved, it need not be edited;
the active index/alias can carry the historical/non-governing classification.

## Reproduced evidence

- r3 public review-output manifest: 6/6 PASS; manifest SHA-256
  `8aeffc7ec62cfba278349f51cab3bc85c259be937cb188a4d904fbcdea96bc78`
- r4 raw-input manifest: 29/29 PASS; manifest SHA-256
  `b69ad488328d59e99e9c4b832ecff59657d75c733fdd245418829d4081784938`
- r2 independent model: 64/64 PASS in PowerShell 7 and Windows PowerShell 5.1
- r3 owner model: 50/50 PASS in both engines
- preserved r3 independent model: 54/54 PASS in both engines
- r4 owner model: 75/75 PASS in both engines
- fresh independent r4 model: 45 PASS / 1 FAIL in both engines; the sole
  failure is `IND-R4-AUTH-005`, which detects the indexed stale normative r2
  plan
- exact raw archive SHA-256:
  `baf9fc6af5bc238bb9f94a37a60f644a94230f80b770fc47fa2db2503c9c203f`
- census closeout says `SH16-005` is closed, verified, and not waived
- worktree clean; no `src`, `Cargo.toml`, or `Cargo.lock` delta from runtime
  baseline `890c98a02c7147e166805fe52002d22d1fcd81f9`

## Correction analysis

### Capacity — closed

The signed policy binds the allocation unit and reviewed adapter, metadata and
filesystem overhead budgets, retained allocated-byte ceiling, and checked
arithmetic. It rejects unsupported sparse/compressed states and ambiguous
allocation measurements. It continuously protects reserve during copying and,
before sled open, requires actual post-copy reserve, per-attempt allocation,
retained count, and retained allocated bytes to satisfy signed ceilings.
Source change, manifest mismatch, budget overrun, or measurement ambiguity
keeps the evaluated state `INCOMPLETE`; a complete-marker filename cannot
override the gate.

### Rename/directory durability — closed

The contract requires temp content/metadata flush and reopen, no-replace atomic
rename, a reviewed platform/filesystem-specific containing-directory
persistence barrier, explicit durable success, and final-marker reopen through
the pinned no-follow parent. Identity, canonical bytes, SHA-256, state,
bindings, and manifest hashes must match before the post-copy gate can permit
sled open. Every attacked failure or crash point remains `INCOMPLETE`.

### Preserved boundaries

Protocol 5, consensus diagnostic version 4, schema 2, the exact ruleset,
excluded legacy import, cumulative-work fork choice, no-checkpoint policy,
mandatory `DOWN-001` through `DOWN-012`, census closure, and downstream NO-GO
states remain preserved in the reviewed inputs. The r2 64-vector and r3
50-/54-vector models remained unchanged and passing.

## Gate effect

This disposition does not approve r4 for owner acceptance. It does not reopen
the accepted r2 design or authorize implementation. Core implementation,
migration, merge, release, deployment, Desktop, wallet, VIS timelocks, and
Vision Exchange production remain **NO-GO**.
