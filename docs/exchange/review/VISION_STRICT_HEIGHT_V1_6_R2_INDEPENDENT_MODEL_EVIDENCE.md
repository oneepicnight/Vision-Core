# Vision-Core v1.6-r2 Independent Model Evidence

- Candidate: `06445a841f8273e48c7921f8a7ba0f146c6c80b4`
- Tree: `21bf475c5e02de3fe147f5f6f228c4e8d784fb01`
- Independent model: `VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1`
- Core dependency: none
- Owner-model dependency: none
- Database/network access: none
- Result: **64 PASS, 0 FAIL**

## Preserved model results

| Model | Result | Exit |
| --- | --- | ---: |
| Initial independent model | 15 PASS, 0 FAIL | 0 |
| Historical r1 independent model | 30 PASS, 1 expected historical failure (`R1-INC-007`) | 1 |
| R2 owner model | 29 PASS, 0 FAIL | 0 |
| R2 independent model | 64 PASS, 0 FAIL | 0 |

The r1 nonzero exit remains correct evidence for the r1 graph and was not
rewritten. The independent r2 model represents the r2 normative documents,
not the owner model's functions.

## Independent coverage

The 64 vectors cover:

- every allowed network-state edge, including halt from `STAGED`,
  `PARTIAL_LAUNCH`, and `ACTIVE`;
- `INC-013` through `INC-021`;
- evidence freeze, pre-active abort, corrected pre-active return through
  `REQUALIFYING -> STAGED`, and active-only resume;
- immutable origin/target guards at the first recovery direction;
- forbidden pre-active resume, active return to `STAGED`, active abort, and
  every path to protocol 4;
- terminal abort plus a new launch ID, sequence-zero root, null prior hash,
  and new owner-signed manifest;
- continued launch ID, monotonically increasing sequence, and prior-hash chain
  across pre-active recovery;
- one-channel safety action, two-channel matching enable/recovery action,
  conflicting hashes, missing channel, wrong IC, wrong launch, expiry, skipped
  sequence, broken prior hash, suspected IC key, suspected owner key, and local
  halt overlay;
- owner countersignature on the first direction and separate governance for
  reset/new-network pending;
- `DOWN-010` through `DOWN-012`, including Phase-1 internal-key exclusion,
  filesystem residue, sealed-copy admission, recorded sled recovery writes,
  internal mismatch, semantic failure, and readiness; and
- preserved terminal-height arithmetic at `MAX` and `MAX+1`.

## Owner-model differential

The normative r2 runbook correctly forbids cross-origin target selection. The
owner model does not encode that guard at the first direction edge:

```text
Test-Transition EVIDENCE_FROZEN RECOVERY_CANDIDATE PARTIAL_LAUNCH ACTIVE = Allowed
Test-Transition EVIDENCE_FROZEN RECOVERY_CANDIDATE ACTIVE STAGED         = Allowed
```

The independent model returns `Denied` for both. The owner model later denies
the wrong terminal return/resume edges, so this is a model-coverage defect, not
a defect in the normative r2 state contract.

## Command

```powershell
& powershell.exe -NoProfile -ExecutionPolicy Bypass `
  -File .\VISION_STRICT_HEIGHT_V1_6_R2_INDEPENDENT_MODEL.ps1
# SUMMARY pass=64 fail=0 total=64; exit 0
```

## Limits

The model cannot prove Ed25519 implementation, canonical JSON encoding,
filesystem durability, sled recovery behavior, reparse-point handling,
process shutdown order, evidence-copy capacity, or four-node convergence.
Those remain mandatory future implementation/rehearsal gates. No runtime or
database implementation exists in r2.
