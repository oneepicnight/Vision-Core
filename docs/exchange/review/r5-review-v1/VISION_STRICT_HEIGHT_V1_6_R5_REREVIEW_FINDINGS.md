# Vision-Core v1.6-r5 Independent Findings

- Reviewed commit: `412a4f17e2eb6de23505e1bc16c66f986066ea34`
- Reviewed tree: `b4981205be247e3e8e5c7d918b69693b623bcec7`
- Disposition: **APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE**

| ID | Severity | Result | Evidence | Required action |
| --- | --- | --- | --- | --- |
| `SH16-R4-020` | MEDIUM | CLOSED | The index has exactly one current normative rollout link and it reaches r3. All three indexed r2 control links are explicitly historical/non-governing. No generic/current label reaches the historical rollout. ADR independently records the same authority classification. The index and historical file are manifest-authenticated. | Preserve; separate owner acceptance remains required. |
| `SH16-R3-017` | MEDIUM | CLOSED VIA R5 | ADR, consensus, current rollout, and active index navigation form one r3 normative authority chain. | Preserve. |
| `SH16-R2-013` | MEDIUM | CLOSED VIA R5 | The corrected r3 operational controls are now reachable without an indexed r2 split. | Preserve. |
| `SH16-R3-018` | MEDIUM | PRESERVED CLOSED | Signed allocation/overhead budgets, checked arithmetic, continuous reserve protection, and actual post-copy reserve/count/allocated-byte checks remain present. R4 and r5 models pass. | Preserve; implementation adapter review remains future work. |
| `SH16-R3-019` | LOW | PRESERVED CLOSED | No-replace rename, reviewed directory-persistence barrier, durable success, final reopen/identity/content/binding proof, and post-copy gating remain present. | Preserve; implementation adapter review remains future work. |
| `SH16-R2-014` | LOW | PRESERVED CLOSED | Historical evidence and r4 review-output hashes reproduce. | Preserve. |
| `SH16-R2-015` | LOW | PRESERVED CLOSED | Origin and directive controls remain passing in retained models. | Preserve. |
| `SH16-R2-016` | LOW | PRESERVED CLOSED | Normative r3 rollout requires `DOWN-001` through `DOWN-012`. | Preserve. |
| `SH16-R5-021` | Boundary | PRESERVED | Runtime/Cargo delta is empty; all implementation and downstream actions remain NO-GO. | Preserve. |

## Open severity summary

| Severity | Open |
| --- | ---: |
| CRITICAL | 0 |
| HIGH | 0 |
| MEDIUM | 0 |
| LOW | 0 |

The r5 approval threshold is met.
