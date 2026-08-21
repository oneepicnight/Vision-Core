# Vision-Core v1.6-r2 Post-Review Owner Acceptance

## Owner disposition

At `2026-08-21T14:38:25Z`, after completion of the independent r2 design
review and closure of the signed census gate, the repository owner stated:

> i accept the design

The repository records that statement as:

**ACCEPT — THE EXACT v1.6-r2 DESIGN IS OWNER-ACCEPTED FOR DESIGN GOVERNANCE.**

## Exact accepted object

| Item | Value |
| --- | --- |
| Design branch | `design/vision-core-strict-height-v1-6-r2` |
| Reviewed design commit | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` |
| Reviewed design tree | `21bf475c5e02de3fe147f5f6f228c4e8d784fb01` |
| Runtime baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Independent r2 disposition | **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE** |
| Independent r2 model | 64 pass, 0 fail |
| Open Critical/High findings | 0 |
| Signed census gate | **`SH16-005` CLOSED; COMPLETE THRESHOLD; NOT WAIVED** |
| Census closeout SHA-256 | `9897a2f2d1654fccc5831b3bc01a542c894c5fcaefe2ab09773885651f3af407` |
| Final owner-signed census SHA-256 | `1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546` |
| Reviewer-overlay manifest SHA-256 | `1691ff0905ff1f565e9782221d5b3a6b43719012e60fb750e8cd693d6f3f5e97` |

The accepted object is the exact r2 design identified by the commit and tree,
not the later census carrier worktree and not any future corrected revision.

## Scope and retained gates

This acceptance completes post-review owner design acceptance only. It grants
no authority to modify Vision-Core runtime code or to perform database
migration, merge, release, deployment, Desktop, wallet, VIS timelock, or Vision
Exchange production work.

The following independently reported findings remain open before any
implementation authorization:

- `SH16-R2-013` — MEDIUM startup evidence-copy contract;
- `SH16-R2-014` — LOW documentation correction;
- `SH16-R2-015` — LOW owner-model evidence correction; and
- `SH16-R2-016` — LOW rollout requirement correction.

The owner subsequently authorized correction of those findings. Any normative
correction is a new exact design object and requires fresh independent review;
it does not rewrite this accepted r2 object or its historical evidence.

The census must be repeated at the later implementation/release freeze.
Contrary or unexplained post-genesis production-history evidence remains an
immediate stop condition.
