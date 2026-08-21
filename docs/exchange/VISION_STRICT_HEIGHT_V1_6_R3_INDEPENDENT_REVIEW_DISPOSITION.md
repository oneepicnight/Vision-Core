# Vision-Core v1.6-r3 — Independent Review Disposition

- Reviewed commit: `8dcea05860902dbcf7dd8eed11ce8dbedc183e8e`
- Reviewed tree: `9eb9c49c771ddd81d49f99b7eccf7ccb70bdfc10`
- Disposition: **REVISE AND RE-REVIEW**
- Review-output manifest SHA-256:
  `8aeffc7ec62cfba278349f51cab3bc85c259be937cb188a4d904fbcdea96bc78`
- Runtime/Cargo delta: none
- Implementation and downstream authority: none

## Reproduced evidence

- Raw r3 inputs: 19/19 pass.
- Preserved r1 hashes: 5/5 pass.
- Preserved r2 model: 64/64 pass.
- R3 owner model: 50/50 pass.
- Independent model: 46 pass / 8 fail; the failures map to three blocking
  findings.

The exact reviewer output is preserved under
`review/r3-review-v1/`. Its six-file public manifest verifies; the manifest is
the seventh read-only output file.

## Finding disposition

| Finding | Severity | Status |
| --- | --- | --- |
| `SH16-R3-017` | MEDIUM | Open: r2 downgrade/incident documents remain designated normative in five authority references. |
| `SH16-R3-018` | MEDIUM | Open: evidence metadata/filesystem overhead and actual post-copy reserve/ceiling verification are absent. |
| `SH16-R3-019` | LOW | Open: durable persistence of final rename/containing-directory metadata is absent. |
| `SH16-R2-014` | LOW | Closed and preserved. |
| `SH16-R2-015` | LOW | Closed and preserved. |
| `SH16-R2-016` | LOW | Locally corrected; final closure depends on removing the authority split. |

The r3 object is not approved and cannot receive owner acceptance. A revised
exact object must correct all three open findings, preserve the reviewed r3
evidence unchanged, pass fresh independent review with no open Critical, High,
Medium, or Low finding, and only then return for a separate owner disposition.

All Core implementation, migration, merge, release, deployment, Desktop,
wallet, VIS timelock, and Vision Exchange actions remain **NO-GO**.
