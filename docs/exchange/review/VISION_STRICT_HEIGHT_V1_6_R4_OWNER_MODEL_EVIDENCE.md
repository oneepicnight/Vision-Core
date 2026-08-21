# Vision-Core v1.6-r4 Owner Design-Model Evidence

- Status: owner-side correction evidence; not independent approval
- Scope: `SH16-R3-017` through `SH16-R3-019` plus preserved r3 invariants
- Runtime or database authority: none
- Model: `strict_height_r4_design_conformance_model.ps1`

## Command

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File `
  docs/exchange/review/strict_height_r4_design_conformance_model.ps1
```

## Result

```text
SUMMARY pass=75 fail=0 total=75
```

The 50 inherited r3 vectors remain passing. The 25 r4 vectors cover stale
normative authority, bounded evidence metadata/filesystem overhead, checked
capacity arithmetic, source growth and copy mismatch, durable rename/directory
persistence, final-marker reopen/identity, actual post-copy reserve, actual
attempt allocation, and retained count/allocated-byte ceilings.

The prior independent r3 model was not modified. When run against the corrected
working tree it reports `SUMMARY pass=54 fail=0 total=54`, compared with its
recorded 46 pass / 8 fail result on rejected commit `8dcea05`.

This evidence does not validate a Rust implementation, filesystem accounting
API, platform durability primitive, power-loss behavior, or database open. A
fresh independent reviewer must verify the final committed bytes and build or
adapt independent attacks.
