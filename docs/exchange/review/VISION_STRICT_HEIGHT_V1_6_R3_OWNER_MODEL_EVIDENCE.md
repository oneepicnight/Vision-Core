# Vision-Core v1.6-r3 Owner Design-Model Evidence

- Model: `strict_height_r3_design_conformance_model.ps1`
- Classification: non-production owner-side design tooling
- Core dependency: none
- Database access: none
- Result: **50 PASS, 0 FAIL**
- PowerShell: `7.6.4`
- Independent review status: pending

The r3 model replaces, but does not rewrite, the preserved 29/29 r2 owner model.
It directly corrects `SH16-R2-015` by enforcing origin-derived recovery targets
at `EVIDENCE_FROZEN -> RECOVERY_CANDIDATE`:

```text
PARTIAL_LAUNCH origin + ACTIVE target = Denied
ACTIVE origin + STAGED target         = Denied
```

It also contains explicit vectors for conflicting channel hashes, replay,
expiry, wrong IC key, wrong launch ID, skipped sequence, prior-hash mismatch,
and missing owner countersignature.

The startup-evidence portion challenges the r3 correction for `SH16-R2-013`:

- signed policy and canonical, non-aliasing/non-nested paths;
- a distinct physical evidence volume;
- checked capacity arithmetic and signed count/byte ceilings;
- unique attempt IDs and durable incomplete/complete markers;
- source stability and exact copy-manifest equality;
- interrupted or incomplete copy preservation;
- no automatic evidence deletion;
- signed backup supersession, minimum retention, and separate destruction
  authority; and
- quarantine-open failure before readiness.

The rollout portion proves that Phase 4 is incomplete when only `DOWN-001`
through `DOWN-009` are present and complete only with `DOWN-001` through
`DOWN-012`, addressing `SH16-R2-016`.

Command:

```powershell
pwsh -NoProfile -File .\docs\exchange\review\strict_height_r3_design_conformance_model.ps1
```

Result:

```text
SUMMARY pass=50 fail=0 total=50
```

This is owner-side evidence, not independent approval and not runtime
validation. A fresh independent reviewer must construct or adapt a separate
model and attempt to falsify the r3 contract.
