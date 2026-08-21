# Vision-Core v1.6-r4 — Independent Review Disposition

- Reviewed commit: `bb54376cbe8846666ba6689e88816a85cfe03ee7`
- Reviewed tree: `38bc9386d85bf169bfb64f8b6a2c069057c25fe8`
- Disposition: **REVISE AND RE-REVIEW**
- Review-output manifest SHA-256:
  `d40b0efa55d968cecae9fc70fe952e16301ea9a2792882c85231985be42f6fb6`
- Sealed review ZIP SHA-256:
  `42563142bc4456f21d1205e8c8a69b475144543ba4c582b7178ea8f58490b2af`
- Runtime/Cargo delta: none
- Implementation and downstream authority: none

## Reproduced evidence

- R4 raw inputs: 29/29 pass.
- Supplied models: 64/64, 50/50, 54/54, and 75/75 pass.
- Fresh independent model: 45 pass / 1 fail.
- Source worktree: clean.

The exact reviewer output is preserved under `review/r4-review-v1/`. Its six
manifested files verify; `PUBLIC_REVIEW_SHA256SUMS.txt` is the seventh
read-only output file.

## Finding disposition

| Finding | Severity | Status |
| --- | --- | --- |
| `SH16-R3-018` | MEDIUM | Closed; capacity and post-copy allocation/reserve gates preserved. |
| `SH16-R3-019` | LOW | Closed; rename/directory durability and final-marker verification preserved. |
| `SH16-R4-020` | MEDIUM | Open: the exchange index exposes the historical rollout as generic/current authority and does not classify adjacent r2 control links as historical/non-governing. |
| `SH16-R2-013` / `SH16-R3-017` | MEDIUM | Remain open only through `SH16-R4-020`. |
| `SH16-R2-014` / `015` / `016` | LOW | Closed and preserved. |

The r4 object is not approved. A new exact object must preserve the historical
rollout bytes, make current navigation select the normative r3 rollout, label
every indexed r2 rollout/downgrade/incident link historical and non-governing,
include both the index and historical rollout in its raw manifest and model,
then receive fresh independent review.

All Core implementation, migration, merge, release, deployment, Desktop,
wallet, VIS timelock, and Vision Exchange actions remain **NO-GO**.
