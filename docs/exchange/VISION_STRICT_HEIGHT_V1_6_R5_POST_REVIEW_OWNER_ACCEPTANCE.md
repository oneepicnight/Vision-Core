# Vision-Core v1.6-r5 Post-Review Owner Acceptance

## Owner disposition

On `2026-08-21`, after fresh independent review approved the exact r5
correction for post-review owner acceptance, the repository owner stated:

> I accept the exact Vision-Core v1.6-r5 correction at commit
> 412a4f17e2eb6de23505e1bc16c66f986066ea34, tree
> b4981205be247e3e8e5c7d918b69693b623bcec7, for design governance only. This
> does not authorize implementation or downstream actions.

The repository records that statement as:

**ACCEPT — THE EXACT v1.6-r5 CORRECTION IS OWNER-ACCEPTED FOR DESIGN
GOVERNANCE ONLY.**

## Exact accepted object

| Item | Value |
| --- | --- |
| Design branch observed during review | `research/vision-core-strict-height-v1-6-census` |
| Reviewed correction commit | `412a4f17e2eb6de23505e1bc16c66f986066ea34` |
| Reviewed correction tree | `b4981205be247e3e8e5c7d918b69693b623bcec7` |
| Parent evidence commit | `c438d3c90905d2fe79f1f19667b6289c91ef7888` |
| Runtime baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Independent disposition | **APPROVE R5 CORRECTION FOR POST-REVIEW OWNER ACCEPTANCE** |
| Fresh independent authority model | 27 pass, 0 fail |
| Retained models | 29/29, 64/64, 50/50, 54/54, 75/75, 46/46, and 83/83 pass |
| Open Critical/High/Medium/Low findings | 0/0/0/0 |
| R5 input-manifest SHA-256 | `66aa229c4309bc372cc5509418bfd4bd5dd1b8c928bd9ed62de6b521f2f5ac70` |
| Review-output manifest SHA-256 | `bd31c460bdc95e2c21b4b3210ba6aad5ac845fb78cae376b2b83eba9f82fa31a` |
| Sealed review ZIP SHA-256 | `721e6420f3473f2b57d4baafc81ca824e2c42145fb619004b6af9c137b45e3ad` |

The accepted object is the exact r5 correction identified by the reviewed
commit and tree. The later evidence and acceptance carrier commits do not
replace that identity. The accepted r2 object and rejected r3/r4 objects remain
preserved as historical evidence.

## Scope and retained gates

This acceptance completes post-review owner acceptance of the r5 correction
for design governance only. `SH16-R4-020` is closed, every earlier closed
finding remains preserved, and no Critical, High, Medium, or Low finding is
open in the accepted correction scope.

This acceptance grants no authority to modify Vision-Core runtime code or to
perform database migration, merge, release, deployment, Desktop, wallet, VIS
timelock, or Vision Exchange work. Every implementation and downstream action
requires separately named owner authorization and its own review,
qualification, and release gates.

The census closure, sole-owner testimony, legacy-testnet classification,
no-real-user-value conclusion, and unmounted USB limitation remain unchanged.
The census must be repeated at the later implementation/release freeze.
Contrary or unexplained post-genesis production-history evidence remains an
immediate stop condition.
