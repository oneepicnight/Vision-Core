# Vision-Core v1.6-r2 Owner Design-Model Evidence

- Model: `strict_height_r2_design_conformance_model.ps1`
- Classification: non-production owner-side design tooling
- Core dependency: none
- Database access: none
- Result: **29 PASS, 0 FAIL**
- Independent review status: pending

The model covers 17 allowed/denied state transitions, 6 directive-channel
threshold cases, 2 owner-direction authority cases, and 4 two-phase startup-
order cases. It specifically confirms
the former failing requirement:

```text
PARTIAL_LAUNCH -> HALT_DECLARED = Allowed
```

It also confirms `STAGED -> HALT_DECLARED`, pre-active abort, pre-active return
to `STAGED`, active-only resume, forbidden cross-origin return/resume, terminal
launch abort, and no transition from `ACTIVE` to protocol 4.

One authenticated channel accepts only halt/evidence-freeze safety action.
Recovery, return, activation, resume, and cohort changes remain held while
halted until two matching configured channels deliver the same directive hash.

The startup model treats database-internal keys as explicitly out of scope for
Phase 1, rejects Phase 2 without a sealed pre-open evidence copy, and closes
unready while preserving evidence on an internal-key mismatch.

The byte-preserved initial model still reports 15/15 pass. The byte-preserved
r1 independent model intentionally remains 30 pass/1 fail because it models the
reviewed r1 graph. Historical evidence was not rewritten to make r2 pass.

This owner model is not independent approval. The r2 reviewer must create or
adapt an independent model and challenge the documented graph and guards.