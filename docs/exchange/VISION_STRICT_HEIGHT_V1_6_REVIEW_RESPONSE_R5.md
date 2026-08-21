# Vision-Core v1.6-r5 — Response to r4 Independent Re-review

- Accepted r2 design: commit `06445a841f8273e48c7921f8a7ba0f146c6c80b4`
- Rejected r4 object: commit `bb54376cbe8846666ba6689e88816a85cfe03ee7`,
  tree `38bc9386d85bf169bfb64f8b6a2c069057c25fe8`
- R4 disposition: **REVISE AND RE-REVIEW**
- R4 review-output manifest SHA-256:
  `d40b0efa55d968cecae9fc70fe952e16301ea9a2792882c85231985be42f6fb6`
- R5 scope: `SH16-R4-020` only
- Runtime/Cargo/database changes: none
- Implementation and downstream actions: **NO-GO**

## Revision rule

The accepted r2 files, including
`VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md`, remain byte-preserved.
That rollout is historical/non-governing evidence. The r5 correction changes
only navigation, authority classification, review coverage, and maintained
governance records.

## Finding disposition

| Finding | R4 result | R5 correction | Status |
| --- | --- | --- | --- |
| `SH16-R4-020` | MEDIUM; exchange index exposed historical r2 rollout as generic/current authority | The current index link now resolves to the normative r3 rollout. The retained r2 rollout, downgrade, and incident links are explicitly `Historical/non-governing`. ADR 0016 applies the same classification. README and the byte-preserved historical rollout are included in the r5 raw manifest and scanned by the r5 model. | **CORRECTED; RE-REVIEW REQUIRED** |
| `SH16-R3-017` / `SH16-R2-013` | Open only through indexed split authority | The complete navigable authority surface now selects r3 and preserves r2 only as labeled history. | **CORRECTED; RE-REVIEW REQUIRED** |
| `SH16-R3-018` | Closed by r4 review | Capacity/allocation/post-copy contract unchanged. | **CLOSED; PRESERVED** |
| `SH16-R3-019` | Closed by r4 review | Rename/directory durability contract unchanged. | **CLOSED; PRESERVED** |
| `SH16-R2-014` / `015` / `016` | Closed | Historical hashes, origin/directive coverage, and mandatory `DOWN-001` through `012` remain unchanged. | **CLOSED; PRESERVED** |

## Indexed authority invariant

The exchange index must simultaneously satisfy all of these conditions:

1. its current rollout entry resolves to
   `VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN_R3.md`;
2. no generic/current entry resolves to
   `VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md`;
3. every link to the r2 rollout, downgrade, or incident document says
   `Historical/non-governing`; and
4. the raw review manifest authenticates the index, historical rollout, and
   current normative r3 rollout together.

The historical rollout may continue to describe the r2 authority chain inside
its preserved bytes because the active index and ADR explicitly classify that
file as historical/non-governing. It cannot control r5 or future implementation.

## Preserved boundaries

Consensus, protocol, schema, persistence, capacity, durability, incident,
census, legacy-import, fork-choice, and downstream NO-GO boundaries are
unchanged. Passing owner models do not authorize implementation. Fresh
independent review and a separate later owner disposition remain mandatory.
