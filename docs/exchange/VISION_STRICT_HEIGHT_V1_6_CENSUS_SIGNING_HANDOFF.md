# Vision-Core v1.6 Census Owner-Signing Handoff

## Status

**OWNER AND INDEPENDENT-REVIEWER SIGNING COMPLETE; `SH16-005` CLOSED.**

Independent review of commit
`acb6195bddf8703fb9c02fb225d894f77b7d09cc`, tree
`329502d9e4797e0c98aa871980361336453faa05`, returned 39 pass and zero fail.
The USB limitation was accepted as non-blocking provided it remains explicit.

The registered owner key, operator signature, repository-owner census
signature, independent-reviewer key, and independent-reviewer signature all
verify. Owner-controlled import verification reproduced the complete threshold
and closed `SH16-005` without waiver. This does not constitute post-review
owner design acceptance or authorize implementation.

## Frozen operator response

File:
`evidence/strict-height-census-v1/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json`

Required SHA-256:
`e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549`

The only authorized response bytes are compact UTF-8 without BOM, recursively
lexicographic object keys, no insignificant whitespace, and exactly one final
LF byte. Any CR byte, different hash, missing final LF, or extra trailing byte
must fail closed.

The evidence directory now contains a scoped `.gitattributes` rule requiring
LF checkout for JSON. This reduces accidental conversion but does not replace
the mandatory pre-sign hash comparison.

## Owner public signing result

| Item | Verified value |
| --- | --- |
| Raw Ed25519 public key | `7b4dd59bec4eac06c8ae0efbd59111b1c2232ce166db9a4c3a67756f32835b0b` |
| Stable key ID | `1c8d80fab64c62b3be40406f139f0be065eabbc5328daeca9da8076072759528` |
| Signature encoding | raw 64-byte detached Ed25519 |
| Canonical census SHA-256 | `40633e8ef1d1bd257d844e9791ed6eae7a9225d839034fe1c1ef69e5093c29a7` |
| Domain-separated census digest | `a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d` |
| Final owner-signed SHA-256 | `1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546` |

The private key, seed, passwords, and device secrets remain outside the
repository and transcripts. Only public material left the signing environment.

## Byte check before signing

On Windows, verify the exact file before giving it to the signer:

```powershell
$p = 'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json'
$b = [System.IO.File]::ReadAllBytes($p)
if ($b[-1] -ne 0x0a -or $b -contains 0x0d) { throw 'Reject non-canonical line endings' }
(Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash.ToLowerInvariant()
```

The output must equal the frozen SHA-256 above. This check is read-only.

## Completion after owner signing

The fresh independent reviewer reproduced 32/32 final-signature checks and
39/39 prior census checks, supplied a distinct reviewer signature over the
domain-separated census digest, and recommended closure. The reviewer overlay
manifest SHA-256 is
`1691ff0905ff1f565e9782221d5b3a6b43719012e60fb750e8cd693d6f3f5e97`.
Owner-controlled import verification passed, and the closeout is recorded in
`VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md`.

Core implementation, database migration, merge, release, deployment, VIS
timelocks, and Vision Exchange production remain **NO-GO** throughout this
sequence.
