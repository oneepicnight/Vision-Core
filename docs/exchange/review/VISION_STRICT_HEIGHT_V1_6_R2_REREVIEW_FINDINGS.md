# Vision-Core v1.6-r2 Independent Re-review Findings

## Summary

R2 has zero open Critical or High findings. The prior blocking incident finding
is closed in design. One new MEDIUM implementation-contract issue and three LOW
documentation/evidence issues remain; none reopens consensus, migration,
downgrade isolation, or incident authority at HIGH severity.

| ID | Severity | Status | Summary |
| --- | --- | --- | --- |
| `SH16-001` | HIGH | **CLOSED / PRESERVED** | Copy-before-open migration contract remains intact. |
| `SH16-002` | HIGH | **CLOSED / PRESERVED** | Supported legacy path/config/schema isolation remains mechanical. |
| `SH16-003` | HIGH | **CLOSED IN R2 DESIGN** | Legal origin-bound halt, abort, return, and resume paths now cover pre-active and active incidents. |
| `SH16-004` | MEDIUM | **CLOSED IN DESIGN; IMPLEMENTATION PROOF PENDING** | Terminal-height contract remains coherent. |
| `SH16-005` | MEDIUM | **OPEN EXTERNAL GATE** | Signed census remains unexecuted and not waived. |
| `SH16-006`–`009` | LOW / INFORMATIONAL | **CLOSED / PRESERVED** | Fixed epoch identity, disposition, fork choice, and Exchange boundaries remain intact. |
| `SH16-R1-010` | MEDIUM | **CLOSED IN R2 DESIGN** | Filesystem checks and database-internal checks are now separated. |
| `SH16-R1-011` | LOW | **CLOSED IN R2 DESIGN** | One-channel safety and two-channel enable/recovery thresholds are explicit. |
| `SH16-R1-012` | LOW | **CLOSED IN METHOD** | Raw Git/export hash procedure correctly avoids checkout-EOL conversion. |
| `SH16-R2-013` | MEDIUM | **OPEN; PRE-IMPLEMENTATION** | Startup evidence-copy destination and lifecycle lack the path/alias/capacity controls applied to migration copies. |
| `SH16-R2-014` | LOW | **OPEN** | The r2 package declares one incorrect r1 evidence hash. |
| `SH16-R2-015` | LOW | **OPEN** | The owner model accepts two forbidden cross-origin direction bindings and overstates channel-conflict coverage. |
| `SH16-R2-016` | LOW | **OPEN** | Rollout Phase 4 names only `DOWN-001`–`009`, omitting the new Phase-1/Phase-2 vectors until the later full-matrix gate. |

## `SH16-003` — Partial-launch and active incident execution

- **Prior severity:** HIGH
- **R2 status:** CLOSED IN DESIGN
- **Evidence:** The exhaustive graph now permits halt from `STAGED`,
  `PARTIAL_LAUNCH`, and `ACTIVE`, and every halt reaches `EVIDENCE_FROZEN`.
  Halt binds immutable origin and an undecided target. The first post-evidence
  direction binds the target under IC plus owner signatures and two matching
  channels. Pre-active incidents may terminate at `LAUNCH_ABORTED` or pass
  through requalification back to `STAGED`; active incidents alone may pass
  through `RESUME_AUTHORIZED` to `ACTIVE`.
- **Guards:** Pre-active origin cannot choose target `ACTIVE` or use resume;
  active origin cannot choose target `STAGED`, return to staged, or abort. A
  terminal abort has no outgoing edge for that launch ID. A later attempt uses
  a new owner-signed manifest, launch ID, sequence-zero root, and null prior
  hash. No edge reaches protocol 4.
- **Local safety:** A signed local-halt record is explicitly a per-node overlay,
  not a fabricated network transition. The node remains halted until valid
  network authority catches up.
- **Independent result:** All allowed edges and representative forbidden edges,
  including `INC-013`–`021`, passed the 64-vector independent model.

## `SH16-R1-010` — Pre-open versus post-open startup ordering

- **Prior severity:** MEDIUM
- **R2 status:** CLOSED IN DESIGN
- **Evidence:** Phase 1 is limited to canonical filesystem paths, links/reparse
  points, immutable controls, ruleset identity, and filesystem namespace
  residue. It expressly disclaims inspection of sled keys. Phase 2 requires a
  verified sealed copy before quarantine open, records possible sled recovery
  writes, validates magic/schema/ruleset/epoch/sentinel/key allowlist before
  chain loading or services, and performs full semantic replay before
  readiness. Internal mismatch closes unready and preserves both pre-open and
  post-open evidence.
- **Residual:** The copy destination/lifecycle itself is under-specified; see
  `SH16-R2-013`.

## `SH16-R1-011` — Directive channel threshold

- **Prior severity:** LOW
- **R2 status:** CLOSED
- **Evidence:** One authenticated configured channel is sufficient only for
  immediate `HALT_DECLARED`/`EVIDENCE_FREEZE` safety action. Activation,
  recovery direction, abort, cohort amendment, return, and resume require the
  identical directive hash over both configured channels. Conflicting hashes
  hold enable paths halted and trigger investigation. Signature, launch,
  expiry, sequence, and prior-hash validation remain mandatory regardless of
  transport count.

## `SH16-R1-012` — Hash reproducibility

- **Prior severity:** LOW
- **R2 status:** CLOSED IN METHOD
- **Evidence:** The package now explicitly hashes raw Git/export bytes with
  `core.autocrlf=false`. Four of five declared r1 hashes match; the fifth raw
  object is also byte-preserved but its table value contains a typographical
  omission (`SH16-R2-014`).

## `SH16-R2-013` — Startup evidence-copy destination and lifecycle are not safely constrained

- **Severity:** MEDIUM
- **Status:** OPEN; required before implementation authorization
- **Affected documents:** downgrade prevention r2 Phase 2; incident launch-
  manifest field list; rollout downgrade qualification
- **Defect:** Phase 2 requires a complete sealed stopped-store copy “in the
  launch-manifest evidence location,” but the incident runbook's launch-
  manifest field list does not include that location. The startup contract does
  not require the destination to be canonicalized, distinct from and outside
  the strict root/active store, non-nested, non-aliasing, non-reparse, or
  capacity-qualified. It also has no per-attempt ID/completeness marker or
  explicit interrupted-copy/retention cleanup rule beyond retention until a
  later backup supersedes it.
- **Consequence:** An erroneous destination can recurse, create unexpected
  strict-root residue, write into/under the active store before sled open, or
  exhaust storage across repeated failed startups. The design fails closed
  when a copy cannot be verified, so this is not an open HIGH consensus or
  downgrade-isolation finding, but implementation would otherwise have to
  invent safety policy.
- **Required correction:** Freeze the evidence root/path and capacity policy in
  the signed launch manifest. Reuse the migration protocol's handle/final-path,
  alias, root/home/workspace, reparse, distinct-physical-location, manifest,
  and interruption rules. Give each startup copy a unique attempt ID and
  incomplete/complete state, prohibit nesting beneath either source or strict
  root, and define supersession/retention without deleting incident evidence.

## `SH16-R2-014` — One preserved-artifact SHA-256 is declared incorrectly

- **Severity:** LOW
- **Status:** OPEN
- **Evidence:** The r2 package declares the r1 input-manifest hash as
  `ec9bcc0635aaadb16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5`.
  Raw export produces
  `ec9bcc0635aaad8b16e2f8e03e7bd8d4c27b16eacab6b809580625d4ce6143d5`.
  The latter matches the original r1 output; the file is byte-preserved.
- **Required correction:** Restore the omitted `8` in the r2 package table.

## `SH16-R2-015` — Owner model does not enforce target binding at direction selection

- **Severity:** LOW
- **Status:** OPEN evidence defect; normative design unaffected
- **Evidence:** Owner-model `Test-Transition` accepts any `STAGED` or `ACTIVE`
  target for `EVIDENCE_FROZEN -> RECOVERY_CANDIDATE` without checking origin.
  Direct calls return `Allowed` for both `PARTIAL_LAUNCH -> target ACTIVE` and
  `ACTIVE -> target STAGED`. The owner evidence also describes conflicting-
  channel rejection, while its channel function represents only a count of
  matching channels and has no conflicting-hash vector.
- **Consequence:** The reported 29/29 result does not independently prove the
  most important first-direction cross-origin guard. The runbook itself is
  correct, and the independent model denies both cases and exercises conflict.
- **Required correction:** Add origin-derived target validation at the
  evidence-to-recovery edge and explicit conflicting-hash, replay, expiry,
  wrong-key/launch, skipped-sequence, and prior-hash vectors. Update the owner
  evidence count if the model changes; do not rewrite historical r1 evidence.

## `SH16-R2-016` — Rollout downgrade phase omits the new startup vectors

- **Severity:** LOW
- **Status:** OPEN
- **Evidence:** Rollout Phase 4 still requires only `DOWN-001` through
  `DOWN-009`, while the r2 matrix adds `DOWN-010` through `DOWN-012`. Phase 6
  later requires the full matrix, so the vectors are not lost before release.
- **Required correction:** Make Phase 4 require `DOWN-001` through `DOWN-012`
  so two-phase startup ordering is part of mechanical downgrade qualification,
  not deferred to frozen-release qualification.

## Preserved findings and gates

- `SH16-001`: r1 migration remains copy-before-open, signed, interruption-safe,
  atomic, quarantined, and restore-tested in design.
- `SH16-002`: legacy `chain.db` path semantics cannot address the active
  `store-v2.sled` through supported configuration; schema sentinel and strict
  startup remain defense in depth.
- `SH16-004`: exact terminal height remains coherent; implementation arithmetic
  and resource proof are still required.
- `SH16-005`: census template remains adequate but unsigned and unexecuted.
- `SH16-006`–`009`: fixed protocol/ruleset identity, parent-relative validity,
  cumulative-work-only-among-valid-branches, no checkpoint finality, and all
  Exchange NO-GO boundaries are preserved.

## Severity summary

| Severity | Open |
| --- | ---: |
| CRITICAL | 0 |
| HIGH | 0 |
| MEDIUM | 2 (`SH16-005` external gate; `SH16-R2-013` pre-implementation) |
| LOW | 3 |

The design meets the package's approval threshold of zero open Critical or
High findings.

Final disposition: **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**.
