# Vision-Core v1.6-r1 Independent Re-review Findings

## Disposition basis

One HIGH finding remains open. The corrected design therefore does not meet
its own approval condition of zero open Critical or High findings.

| ID | Severity | r1 status | Summary |
| --- | --- | --- | --- |
| `SH16-001` | HIGH | **CLOSED IN DESIGN** | Copy-before-open migration, staged destination, signed completion, atomic activation, quarantine, restore, and interruption rules are now concrete. |
| `SH16-002` | HIGH | **CLOSED AS PRIOR HIGH** | Separate path/config/package/schema boundaries mechanically prevent a supported accidental legacy launch from addressing the active strict store. A narrower new ordering defect is `SH16-R1-010`. |
| `SH16-003` | HIGH | **OPEN / BLOCKING** | The exhaustive incident graph still has no halt/recovery transition from `STAGED` or `PARTIAL_LAUNCH`. |
| `SH16-004` | MEDIUM | **CLOSED IN DESIGN; IMPLEMENTATION PROOF PENDING** | Exact terminal height and downstream checked/bounded audit contract are defined. |
| `SH16-005` | MEDIUM | **OPEN EXTERNAL GATE** | Census template is adequate but unexecuted; owner acceptance and implementation remain blocked. |
| `SH16-006` | LOW | **CLOSED IN DESIGN** | Protocol 5, diagnostic consensus 4, ruleset, and schema mapping are fixed and non-reusable. |
| `SH16-007` | LOW | **CLOSED** | Exact disposition vocabulary is normalized. |
| `SH16-008` | INFORMATIONAL | **PRESERVED** | Core rule, placement, ingestion, and fork-choice properties remain coherent. |
| `SH16-009` | INFORMATIONAL | **PRESERVED** | VIS timelock and Exchange production boundaries remain NO-GO. |
| `SH16-R1-010` | MEDIUM | **OPEN** | Pre-sled manifest walk is required to detect database-internal legacy keys, which cannot be inspected by a filesystem manifest walk alone. |
| `SH16-R1-011` | LOW | **OPEN** | Directive delivery is specified as both-channel in the runbook but either-channel in `INC-003`. |
| `SH16-R1-012` | LOW | **OPEN** | The prescribed Windows working-tree hash command does not reproduce the declared preserved-artifact hashes under `core.autocrlf=true`. Raw Git object bytes do match. |

## `SH16-001` — Safe database preflight and migration

- **Prior severity:** HIGH
- **r1 result:** CLOSED IN DESIGN
- **Evidence:** The original and sealed source copy are never opened by sled;
  only a verified disposable working copy reaches the historical reader. The
  tip-hash parent walk is bounded by a visited set and validates exact block
  key/hash, configured genesis, strict height, PoW, state, work, indexes, and
  snapshots. Side blocks are quarantined. Destination states are fail-closed;
  `BUILDING`, failed, unsigned, cross-filesystem, tampered, and unselected
  stores cannot be opened. Completion requires close/reopen/full replay, two
  signatures, immutable controls, same-filesystem promotion, atomic
  `ACTIVE.json`, backup restore, and retention.
- **Limit:** Filesystem durability, signature verification, crash injection,
  and sled behavior remain implementation-test obligations. No r1 runtime or
  migration implementation exists.

## `SH16-002` — Mechanical downgrade prevention

- **Prior severity:** HIGH
- **r1 result:** CLOSED AS PRIOR HIGH
- **Evidence:** Strict Core requires `VISION_STRICT_DATA_DIR`, a signed active
  pointer, and `store-v2.sled`; it has no legacy fallback. The unchanged
  protocol-4 binary always appends `chain.db`. Against the strict root this is
  a sibling; against `store-v2.sled` it is nested. Neither path addresses the
  active sled tree. Strict startup rejects these residues, schema/ruleset/
  protocol mismatches, and ambiguous configuration. If an unsupported path
  manipulation exposes the exact tree, the reserved nonnumeric
  `meta:tip_height` makes the inspected legacy startup return an error before
  application block writes or services.
- **Residual issue:** See `SH16-R1-010`; it narrows an impossible pre-open
  detection-order claim without defeating physical path isolation.

## `SH16-003` — Partial rollout and incident execution

- **Severity:** HIGH
- **r1 result:** OPEN / BLOCKING
- **Claim:** The runbook says “Only these transitions are allowed” and draws
  `DESIGN -> STAGED -> PARTIAL_LAUNCH -> ACTIVE -> HALT_DECLARED`. It does not
  allow `STAGED -> HALT_DECLARED` or `PARTIAL_LAUNCH -> HALT_DECLARED`.
- **Contradictory requirements:** The same runbook defines objective halt
  triggers without limiting them to `ACTIVE`, allows immediate local safety
  halt, and mandates a rehearsal containing partial launch, local halt, and
  signed network-wide halt. The rollout plan likewise draws recovery only from
  `ACTIVE`. Independent vector `R1-INC-007` therefore returns `Denied` where
  the required result is `Allowed`.
- **Consequence:** A validator disagreement, protocol-isolation failure,
  downgrade residue, identity failure, or key compromise discovered during
  staging/partial launch has no legal signed transition into evidence freeze,
  recovery, or safe termination. Operators must either violate the exhaustive
  graph or improvise, recreating the partial-rollout gap from the prior review.
- **Required correction:** Define explicit pre-active abort/halt transitions
  and terminal/recovery states. At minimum, specify legal transitions from
  `STAGED` and `PARTIAL_LAUNCH` on local/global halt, whether evidence freeze
  and corrected-candidate requalification apply, how a clean pre-active abort
  returns to `STAGED` or `DESIGN`, and how sequence/chained directives behave
  across that path. Make the runbook, rollout diagram, and `INC-*` matrix agree,
  then re-run the state model and rehearsal tabletop.

## `SH16-004` — Terminal height and downstream arithmetic

- **Prior severity:** MEDIUM
- **r1 result:** CLOSED IN DESIGN; IMPLEMENTATION PROOF PENDING
- **Evidence:** `MAX_BLOCK_HEIGHT = 2_102_400 * 128 - 1 = 269_107_199`.
  At `MAX`, integer reward-shift quotient is 127; at `MAX+1`, it is 128.
  `MAX` and `MAX+1` fit a 32-bit unsigned/platform index, while the strict
  contract rejects every attempted child before dependent work. Independent
  vectors for `MAX-1 -> MAX`, every modeled child of `MAX`, above-maximum
  input, ordered ancestry, and debug/release-neutral integer semantics pass.
- **Implementation gate:** Existing runtime still contains unchecked
  height-derived additions/conversions and has not implemented the maximum.
  The required source-wide arithmetic/resource audit and debug/optimized tests
  remain mandatory before implementation review. The maximum does not itself
  prove that retaining hundreds of millions of in-memory block entries is an
  acceptable resource model.

## `SH16-005` — External census

- **Prior severity:** MEDIUM
- **r1 result:** OPEN EXTERNAL GATE; NOT WAIVED
- **Evidence:** The template names operator, endpoint, database, archive,
  unavailable scope, classification, signature, and fail conditions. Unknown
  or possible production lineage fails closed. It does not open databases just
  to complete the census.
- **Gate:** The template is explicitly unsigned and unexecuted. This re-review
  does not attest operator-list completeness or the absence of authoritative
  post-genesis production history. Post-review owner acceptance and any later
  implementation/release freeze remain blocked until the signed census passes.

## `SH16-006` through `SH16-009`

- `SH16-006`: fixed protocol `5`, diagnostic consensus `4`, ruleset
  `vision-mainnet-consensus-v4-strict-height-v1`, and schema `2` resolve the
  prior epoch-identity issue. Out-of-band blocks still require unified strict
  validation.
- `SH16-007`: the exact allowed approval literal is now used consistently.
- `SH16-008`: strict parent-relative validity precedes work eligibility;
  ordinary cumulative-work fork choice remains only among valid branches; no
  checkpoint finality was introduced.
- `SH16-009`: strict height remains necessary but insufficient for time,
  finality, atomicity, timelocks, or Exchange production. All associated gates
  remain NO-GO.

## `SH16-R1-010` — Database-internal residue cannot be detected by a pre-open filesystem walk

- **Severity:** MEDIUM
- **Status:** OPEN; required before implementation authorization
- **Evidence:** The downgrade document says strict startup performs a manifest
  walk before opening sled, then includes “legacy tip/index keys outside the
  schema-2 sentinel contract” among what that walk detects. The rollout plan
  summarizes all sibling/nested residue detection as occurring before storage
  open. Filesystem names, control artifacts, links, and nested `chain.db` paths
  can be checked pre-open; sled key namespaces cannot be inspected by that
  filesystem walk. The existing historical reader likewise learns
  `meta:tip_height` only after `sled::open`.
- **Consequence:** The normative startup order cannot be implemented literally,
  and tests could falsely claim all residue was excluded before database open.
- **Required correction:** Split the contract into (1) pre-open filesystem,
  path, link, control, and identity checks and (2) post-open/pre-service schema
  and key-namespace checks, or specify a concrete non-mutating raw-store
  inspector. State exactly which checks may cause sled-internal recovery writes
  and how those writes are handled as incident evidence.

## `SH16-R1-011` — Directive channel threshold is inconsistent

- **Severity:** LOW
- **Status:** OPEN
- **Evidence:** The runbook requires operators to verify a directive “through
  two configured communication channels before execution.” Matrix `INC-003`
  says delivery through “either configured channel” is sufficient.
- **Consequence:** Operators cannot implement one deterministic delivery/
  confirmation threshold, especially for resume under a channel outage.
- **Required correction:** Specify whether one authenticated channel is
  sufficient, two-channel confirmation is mandatory, or halt and resume use
  different thresholds. Align the matrix and rehearsal.

## `SH16-R1-012` — Preserved-artifact hash command is checkout-dependent

- **Severity:** LOW
- **Status:** OPEN
- **Evidence:** The four prior artifacts are byte-preserved in Git and their
  raw object bytes match every declared SHA-256. On the supplied Windows
  repository, `core.autocrlf=true`; the package's direct `Get-FileHash` command
  hashes CRLF-converted checkout bytes and returns four different values.
- **Consequence:** A faithful Windows reviewer following the exact command sees
  a false integrity failure.
- **Required correction:** Pin review-artifact EOL via `.gitattributes`, or
  prescribe hashing raw Git object/export bytes (for example, archive with
  `core.autocrlf=false`) and separately disclose working-tree hashes.

## Severity summary

| Severity | Open findings |
| --- | ---: |
| CRITICAL | 0 |
| HIGH | 1 |
| MEDIUM | 2 (`SH16-005` is an external gate; `SH16-R1-010` is a design correction) |
| LOW | 2 |
| INFORMATIONAL | 0 defects; 2 preserved boundaries |

Final disposition: **REVISE AND RE-REVIEW**.
