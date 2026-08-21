# Vision-Core v1.6-r5 Owner Design-Model Evidence

- Status: owner-side correction evidence; not independent approval
- Scope: `SH16-R4-020` and preserved prior invariants
- Runtime/database authority: none
- Model: `strict_height_r5_design_conformance_model.ps1`

## Commands

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File `
  docs/exchange/review/strict_height_r5_design_conformance_model.ps1

powershell -NoProfile -ExecutionPolicy Bypass -File `
  docs/exchange/review/r4-review-v1/VISION_STRICT_HEIGHT_V1_6_R4_INDEPENDENT_MODEL.ps1 `
  -DocsRoot docs
```

## Observed result

```text
R5 owner model: SUMMARY pass=83 fail=0 total=83
Unchanged r4 independent model: SUMMARY pass=46 fail=0 total=46
```

The eight r5 vectors scan the exchange index, historical rollout, ADR, and r5
manifest. They require current navigation to select the r3 rollout, prohibit a
generic link to the historical rollout, require historical/non-governing labels
on all indexed r2 controls, preserve the old rollout's internal r2 text, and
require both previously omitted files in the raw manifest.

The inherited 75 owner vectors preserve the r3/r4 capacity, durability,
authority, origin, directive, retention, and rollout contracts. These models
do not validate an implementation, filesystem primitive, or database. A fresh
independent reviewer must verify the final committed bytes and adapt or create
independent attacks.
