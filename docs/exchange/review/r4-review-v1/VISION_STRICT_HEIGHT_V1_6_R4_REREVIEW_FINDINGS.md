# Vision-Core v1.6-r4 Independent Findings

- Reviewed commit: `bb54376cbe8846666ba6689e88816a85cfe03ee7`
- Reviewed tree: `38bc9386d85bf169bfb64f8b6a2c069057c25fe8`
- Disposition: **REVISE AND RE-REVIEW**

| ID | Severity | Result | Evidence | Required correction | Blocks r4 acceptance? |
| --- | --- | --- | --- | --- | --- |
| `SH16-R4-020` | MEDIUM | OPEN | `docs/exchange/README.md:68` indexes the generic v1.6 rollout as `VISION_STRICT_HEIGHT_V1_6_ROLLOUT_RECOVERY_PLAN.md`; that file at lines 11–15 declares r2 downgrade and incident documents normative. README lines 70–71 also lists those r2 documents without historical/non-governing labels. Neither file is in the 29-input manifest, and owner vector `R4-AUTH-*` does not scan them. | Point current navigation to the normative r3 rollout; explicitly label retained r2 links historical/non-governing; add the navigable index/alias to the next raw manifest and model scan. | **Yes** |
| `SH16-R3-017` | MEDIUM | OPEN VIA `SH16-R4-020` | The three revised authority documents are correct, but the complete indexed object still exposes a second normative r2 chain. | Remove the indexed split authority without rewriting accepted historical evidence. | **Yes** |
| `SH16-R3-018` | MEDIUM | CLOSED | Signed allocation/overhead budgets, checked accounting, continuous reserve protection, and actual post-copy reserve/count/allocated-byte gates are mandatory and fail closed. Fresh capacity vectors pass. | Preserve the contract and implement only after separate authorization. | No |
| `SH16-R3-019` | LOW | CLOSED | Reviewed platform-specific directory/rename persistence, durable-success proof, final reopen, identity/content/state/binding verification, and post-copy gating precede sled open. Fresh crash/failure vectors pass. | Preserve the contract and require implementation-specific adapter review. | No |
| `SH16-R2-013` | MEDIUM | NOT CLOSED | The r3 operational controls themselves are corrected, but the indexed split authority prevents coherent completion. | Close `SH16-R4-020`, then re-review. | **Yes** |
| `SH16-R2-014` | LOW | PRESERVED CLOSED | Historical artifacts and manifests remain intact; r2 and preserved r3 models pass. | Preserve. | No |
| `SH16-R2-015` | LOW | PRESERVED CLOSED | Origin and directive controls remain passing in the retained models. | Preserve. | No |
| `SH16-R2-016` | LOW | CLOSED | The normative r3 rollout requires the complete `DOWN-001` through `DOWN-012` set; 001–009 cannot satisfy the model. | Preserve. | No |
| `SH16-R4-021` | Boundary | PRESERVED | Runtime/Cargo delta is empty and every downstream action remains NO-GO. | Preserve. | N/A |

## Open severity summary

| Severity | Open |
| --- | ---: |
| CRITICAL | 0 |
| HIGH | 0 |
| MEDIUM | 1 root defect (`SH16-R4-020`; `SH16-R3-017`/`SH16-R2-013` are its inherited status) |
| LOW | 0 |

Approval requires zero open Critical, High, Medium, or Low findings. The
threshold is not met.
