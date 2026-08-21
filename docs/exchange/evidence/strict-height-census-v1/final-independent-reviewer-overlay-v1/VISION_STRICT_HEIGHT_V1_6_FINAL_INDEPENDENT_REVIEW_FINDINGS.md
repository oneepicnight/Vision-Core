# Vision-Core v1.6 Final Census Signature Findings

| ID | Severity | Result | Finding | Required action | Blocks `SH16-005`? |
| --- | --- | --- | --- | --- | --- |
| `FSC-001` | Critical gate | PASS | The immutable review package contains 52 accounted files with no hash, size, inventory, reparse-point, or writable-file discrepancy. | Preserve package-manifest SHA-256 `9a662baf821cf664b844f843b96c80744c0f3eccd25dde437298ebab1711c454`. | No |
| `FSC-002` | Critical gate | PASS | The owner/operator signature verifies over the raw SHA-256 of the exact 3,468-byte frozen response. | Preserve the response, public key, and detached signature bytes. | No |
| `FSC-003` | Critical gate | PASS | The repository-owner signature verifies over the exact domain-separated census digest. Removing the top-level owner signature reproduces the exact 8,992 signed bytes. | Preserve the 9,550-byte owner-signed record unchanged. | No |
| `FSC-004` | High | PASS | The prior evidence suite reproduces 39/39 against manifest-verified LF bytes: 4,110 Core rows, 45 legacy rows, zero user-value rows, zero opened rows, and zero blocking classifications. | Preserve the evidence hashes and counts. | No |
| `FSC-005` | Medium | ACCEPTED LIMITATION | The offline USB legacy copy was not mounted, hashed, or independently enumerated. Sole-owner testimony classifies it as a duplicate of legacy test material; no contrary lineage evidence exists. | Keep the limitation verbatim. Any contrary future evidence reopens the gate. | No |
| `FSC-006` | Medium | PASS WITH BYTE-DISCIPLINE CONDITION | A normal Windows checkout converted the two canonical JSON files to CRLF and caused the expected four prior-verifier failures. The immutable LF handoff passed 39/39. | Hash exact bytes before every verification or archival import; never sign or substitute CRLF-altered copies. | Only on mismatch |
| `FSC-007` | Medium | PASS | The owner-signed pending-review limitation is a true statement about the pre-review state and need not be rewritten. The dated reviewer overlay records the later state transition. | Do not edit owner-signed canonical bytes. | No |
| `FSC-008` | Critical gate | PASS | A distinct, single-purpose reviewer key is registered and its raw 64-byte Ed25519 signature verifies over digest `a098d91d…91f6d`. | Import and reverify the reviewer overlay before recording closure. | No after verification |
| `FSC-009` | Record integrity | INFORMATIONAL | The signing artifacts are uncommitted at carrier HEAD `3647c468…`; the package manifest, not that Git tree, authenticates this review input. | Preserve/import the package and reviewer overlay by exact hashes in the eventual closeout record. | No |
| `FSC-010` | Boundary | PRESERVED | Census completion does not authorize downstream implementation or production actions. | Keep all downstream gates NO-GO until separately authorized. | N/A |

No finding requires owner re-signing or changes the disposition to
`REVISE AND RE-REVIEW` or `FAIL — POSSIBLE PRODUCTION HISTORY`.

