# Vision-Core v1.6-r1 — Independent Re-review Package

- Status: corrected design proposed for independent adversarial re-review
- Prior reviewed commit: `ddb5c8ebb32fe4f6e2e2ee544bf15c2c9985a377`
- Prior disposition: **REVISE AND RE-REVIEW**
- Review candidate: record the full clean `HEAD` of branch
  `design/vision-core-strict-height-v1-6-r1`
- Runtime source baseline: `890c98a02c7147e166805fe52002d22d1fcd81f9`
- Runtime changes from that baseline: none
- Implementation, merge, deployment, VIS timelocks, and Exchange production:
  **NO-GO**

## Reviewer mandate

Independently determine whether r1 closes the prior findings without creating
new consensus, persistence, downgrade, operational, or Exchange risks. Do not
assume the correction is sound because it is detailed. Review the exact clean
commit, hash every input, reproduce relevant findings, attack failure paths,
and return one allowed disposition.

This is design review only. Do not edit Core runtime code, validation,
checkpoints, databases, Desktop, or Exchange runtime code. Do not push, merge,
tag, release, publish, migrate, or deploy. Synthetic fixtures and isolated
temporary models are allowed; remove undocumented temporary probes.

## Required review inputs

1. [ADR 0016](../DECISIONS/0016_strict_parent_relative_height.md)
2. [r1 review response](VISION_STRICT_HEIGHT_V1_6_REVIEW_RESPONSE_R1.md)
3. [strict-height consensus specification](VISION_STRICT_HEIGHT_CONSENSUS_V1_6.md)
4. [database migration protocol r1](VISION_STRICT_HEIGHT_V1_6_DATABASE_MIGRATION_PROTOCOL_R1.md)
5. [downgrade prevention r1](VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R1.md)
6. [incident response runbook r1](VISION_STRICT_HEIGHT_V1_6_INCIDENT_RESPONSE_RUNBOOK_R1.md)
7. [network/database census attestation r1](VISION_STRICT_HEIGHT_V1_6_NETWORK_CENSUS_ATTESTATION_R1.md)
8. [adversarial test matrix](VISION_STRICT_HEIGHT_V1_6_ADVERSARIAL_TEST_MATRIX.md)
9. [rollout and recovery plan](VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md)
10. [prior independent review report](review/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEW_REPORT.md)
11. [prior findings ledger](review/VISION_STRICT_HEIGHT_V1_6_REVIEW_FINDINGS.md)
12. [prior independent model evidence](review/VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_MODEL_EVIDENCE.md)
13. [prior independent model script](review/strict_height_independent_model.ps1)
14. [v1.5 lineage report](VISION_AUTHORITATIVE_LINEAGE_REPORT.md)
15. [v1.3 height characterization](VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md)
16. [Consensus Boundaries](../CONSENSUS_BOUNDARIES.md)
17. [Testing Policy](../TESTING_POLICY.md)

The four prior review artifacts are byte-preserved with these SHA-256 values:

| Artifact | SHA-256 |
| --- | --- |
| `VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEW_REPORT.md` | `124822668e4dac61154411ace7d74dccd07bb4915f37566d5fd98d2b31f379de` |
| `VISION_STRICT_HEIGHT_V1_6_REVIEW_FINDINGS.md` | `4999a14f3ea766b5c1c420d94643435097e97611f3dba49e626824cc2a5b187a` |
| `VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_MODEL_EVIDENCE.md` | `0ab36f14dfaf9c7b0c619fa2261bc8291d23c679165678e5cccab3133bb1691a` |
| `strict_height_independent_model.ps1` | `cfa3d59a09f80d5bbd10955f792036b80d48824d530c014b905193e094da9ccd` |

The copied Markdown retains a few intentional two-space hard line breaks. Run
the authored-document whitespace check with the preserved evidence directory
excluded; verify the evidence directory by hash instead.

Inspect at least `src/chain/{accept,reorg,storage,state,orphan,snapshots}.rs`,
`src/node/bootstrap.rs`, `src/miner/{job,manager}.rs`,
`src/p2p/{protocol,sync}.rs`, `src/config/constants.rs`, and
`src/types/header.rs` to confirm that the documentation still describes the
unchanged baseline. A changed runtime tree invalidates this design-only review.

## Prior evidence to preserve and reproduce

Confirm or challenge the existing reproduction of `[0,2]`, `[0,1,1]`, the
greater-work reorganization to `[0,100,1]`, index-resolution panic, and debug
extreme-height arithmetic panic. Confirm all 15 prior model vectors or explain
any difference. Do not claim the optimized extreme-height result unless a
bounded run completes.

## Closure tests for blocking findings

### `SH16-001` — database safety

Attempt to falsify every guarantee in the migration protocol:

- prove whether the original and sealed evidence copy can remain unopened and
  byte-identical while only a disposable working copy reaches database APIs;
- verify source-format admission occurs before a parser can mutate anything;
- inject termination at every state boundary and write/flush/rename step;
- show that `BUILDING`, failed, unsigned, cross-filesystem, tampered, or
  partially written stores cannot be selected or opened;
- test parent-hash ancestry, cycles, missing parents, wrong hashes/keys,
  malformed height, work overflow, state/snapshot mismatch, side-block
  quarantine, retry identity, retention, and restore drill; and
- determine whether canonical JSON, SHA-256, Ed25519 domain separation,
  two-signature threshold, and `ACTIVE.json` atomicity are unambiguous across
  Windows and Linux filesystems.

Any way to mutate the only evidence copy, activate an incomplete store, guess
a chain, or perform an unsafe in-place repair is blocking.

### `SH16-002` — mechanical downgrade prevention

Attack the proposed separation with an unmodified protocol-4 Core binary:

- point it at the strict root, active store directory, parent, child, and
  plausible aliases;
- vary legacy/strict environment variables, paths, symlinks/junctions,
  relative paths, casing, and launcher bypass;
- determine whether it can open the active schema-2 sled tree or write files
  that strict Core later trusts;
- verify sentinel parse failure occurs before service/application mutation;
- verify strict startup recursively detects sibling/nested residue before
  storage open and that recovery never cleans in place; and
- separate honest operational error from a malicious administrator with raw
  filesystem authority, then test backup recovery for the latter.

Operational prose alone does not close the finding. The proposed filesystem,
schema, configuration, package, startup, and residue barriers must jointly
make an accidental downgrade fail closed.

### `SH16-003` — rollout and incident execution

Tabletop and model the signed launch/directive system:

- no missing mandatory node may be normalized by majority or operator choice;
- `STAGED` and `PARTIAL_LAUNCH` must not mine, relay, admit transactions, or
  claim production readiness;
- each operator can halt locally without waiting, while resume always requires
  valid authority;
- halt/resume/amendment directives reject wrong keys, wrong manifest, replay,
  expiry, broken prior-hash chain, and out-of-order sequence;
- simulate every objective halt trigger and exact per-node shutdown sequence;
- freeze two offline evidence copies before recovery;
- execute lost-database, interrupted-migration, strict disagreement, protocol
  failure, production-history discovery, key compromise, and reset/new-genesis
  paths; and
- require corrected artifacts, complete requalification, a four-node rehearsal,
  unanimous mandatory-operator acknowledgement, and signed resume authority.

Any recovery path to protocol 4, unilateral resume, ambiguous Incident
Commander, or ability to serve production during partial rollout is blocking.

## Remaining findings

- `SH16-004`: attack `MAX_BLOCK_HEIGHT = 269_107_199`; verify `MAX-1 → MAX`
  and terminal rejection, and enumerate all height-derived arithmetic in debug
  and optimized behavior. A chosen maximum is inadequate if any downstream
  operation can panic, wrap, allocate by height, or loop unboundedly.
- `SH16-005`: judge the census schema and pass/fail rule, but do not mark the
  unexecuted census complete. It remains a real gate before owner acceptance.
- `SH16-006`: determine whether exact protocol `5`, consensus diagnostic `4`,
  and immutable ruleset identity prevent mixed validator compatibility on all
  supported and out-of-band paths.
- `SH16-007`: use the exact disposition literal below.
- Preserve the sound core-rule/fork-choice findings and all Exchange boundaries.

## Independent model extension

Do not import a future Core helper. Extend or replace the prior model so it
independently represents:

```text
0 → 1                                      Accept
0 → 0, 2, 100, u64::MAX                   Reject
100 → 101                                 Accept
100 → 100, 102, 1                         Reject
MAX_BLOCK_HEIGHT - 1 → MAX_BLOCK_HEIGHT   Accept
MAX_BLOCK_HEIGHT → any                    TerminalHeightReached
child > MAX_BLOCK_HEIGHT                  Reject
```

Model ordered branches, greater-work fork eligibility, tip-hash parent walk,
migration states, active-pointer admission, directive state/sequence, and
partial-launch readiness. Exercise every `MIG-*`, `DOWN-*`, and `INC-*` vector
or document why a full implementation-dependent vector must remain a future
implementation gate.

## Required re-review deliverables

Return:

1. exact repository, branch, commit, tree, runtime baseline, dirty status, and
   SHA-256 of every reviewed artifact;
2. commands, OS/filesystem assumptions, source paths, fixtures, and limitations;
3. current-defect reproduction and independent-model results;
4. a complete finding ledger with old finding IDs preserved;
5. separate judgments for each `SH16-001` through `SH16-009`;
6. any new findings classified Critical, High, Medium, Low, or Informational;
7. explicit status of the unexecuted census gate; and
8. exactly one final disposition:
   - **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**;
   - **REVISE AND RE-REVIEW**; or
   - **REJECT DESIGN**.

Approval requires zero open Critical or High findings. It does not satisfy the
census, record owner acceptance, authorize implementation, authorize migration,
or open any release, deployment, timelock, wallet, or Exchange gate.

## Reproducibility checks

```powershell
git status --short --branch
git rev-parse HEAD
git rev-parse HEAD^{tree}
git diff --stat 890c98a02c7147e166805fe52002d22d1fcd81f9..HEAD -- src Cargo.toml Cargo.lock
git diff --check -- . ':(exclude)docs/exchange/review/*'
Get-FileHash -Algorithm SHA256 docs/exchange/VISION_STRICT_HEIGHT_*.md
Get-FileHash -Algorithm SHA256 docs/exchange/review/*
```

The runtime diff must be empty. Any non-documentation change stops this review.

## Gate table

| Workstream | Status |
| --- | --- |
| Prior ADR 0016 design review | **FAIL — REVISE AND RE-REVIEW** |
| Corrected v1.6-r1 design | **PROPOSED FOR INDEPENDENT RE-REVIEW** |
| Independent re-review | **PENDING** |
| Network/database census | **PENDING; NOT WAIVED** |
| Post-review owner acceptance | **PENDING** |
| Core implementation | **NO-GO** |
| Merge to release Core | **NO-GO** |
| Deployment | **NO-GO** |
| VIS timelocks | **NO-GO** |
| Vision Exchange production | **NO-GO** |
