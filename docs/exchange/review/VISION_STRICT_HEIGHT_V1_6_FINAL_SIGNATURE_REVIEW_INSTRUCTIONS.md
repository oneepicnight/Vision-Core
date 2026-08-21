# Vision-Core v1.6 Final Census Signature Review Instructions

## Current gate state

The owner/operator and repository-owner signatures have been obtained and
verified. The independent reviewer disposition and signature are deliberately
absent. `SH16-005` remains **OPEN**. This package does not authorize Core
implementation, migration, merge, release, deployment, Desktop, VIS timelock,
or Exchange actions.

The fresh reviewer must be distinct from the census assembler and owner
signer. The reviewer must not reuse the Vision release-authority private key,
act as the owner, or treat this assembler-side verification as independent
approval.

## Frozen public values

| Item | Required value |
| --- | --- |
| Owner/operator payload SHA-256 | `e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549` |
| Raw Ed25519 public key | `7b4dd59bec4eac06c8ae0efbd59111b1c2232ce166db9a4c3a67756f32835b0b` |
| Stable key ID | `1c8d80fab64c62b3be40406f139f0be065eabbc5328daeca9da8076072759528` |
| Canonical JSON without top-level signatures | 8,992 bytes |
| Canonical JSON SHA-256 | `40633e8ef1d1bd257d844e9791ed6eae7a9225d839034fe1c1ef69e5093c29a7` |
| Domain-separated census digest | `a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d` |
| Final owner-signed record | 9,550 bytes |
| Final owner-signed SHA-256 | `1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546` |
| Signature encoding | raw 64-byte detached Ed25519; lowercase hex only in JSON/text renderings |

The key ID is exactly:

```text
lowercase_hex(SHA256("VISION-STRICT-ED25519-KEY-ID-V1\0" || public_key_raw_32))
```

The operator signature input is the raw 32-byte SHA-256 digest of the exact
frozen payload. The census signature input is exactly:

```text
SHA256("VISION_STRICT_NETWORK_CENSUS_V1\0" || canonical_json_without_top_level_signatures)
```

## Required read-only reproduction

From the repository root, run with Python 3 and `cryptography` available:

```text
python docs/exchange/review/VISION_STRICT_HEIGHT_V1_6_FINAL_SIGNATURES_INDEPENDENT_VERIFICATION.py --package-dir docs/exchange/evidence/strict-height-census-v1/owner-signing-v1
```

On Windows, a deeply nested checkout may exceed the legacy path-length limit.
Use a byte-identical copy of the complete review package at a short path and
reverify `PACKAGE_MANIFEST.json` before running the packaged verifier there.

The command must return `RESULT: 32 PASS / 0 FAIL`, report the exact values
above, and end with `independent_reviewer_signature=ABSENT` and
`SH16-005=OPEN`. The verifier is read-only and must itself be hashed through
the independent-review package manifest before use.

The reviewer must also independently reproduce or inspect the prior 39/39
evidence checks and answer all eight questions in
`VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_REVIEW_INSTRUCTIONS.md`. Do not
open a blockchain database or mount the declared legacy census USB merely to
repeat this review.

Reject the package if any byte, hash, key ID, signature, canonicalization rule,
classification, sole-owner statement, no-real-user-value conclusion, or
limitation differs. In particular, preserve this exact limitation:

```text
the identified offline USB legacy copy was not mounted, hashed, or independently enumerated
```

## Reviewer disposition and signature

The fresh reviewer must issue a separate dated review report that:

1. identifies the reviewed commit/tree and independent reviewer identity;
2. records the verifier command, versions, full result, and package-manifest
   hash;
3. explicitly accepts or rejects the sole-owner roster, legacy-testnet
   classification, no-real-user-value conclusion, and unmounted-USB
   limitation;
4. states whether the complete signature threshold permits recommending
   closure of `SH16-005` without weakening or waiver; and
5. records any limitation, discrepancy, or required re-signing.

If the reviewer approves, the reviewer—not the assembler—must supply a
registered raw 32-byte Ed25519 public key, its stable key ID, and a raw 64-byte
detached Ed25519 signature over the same domain-separated census digest. The
reviewer must add only the reviewer signature/disposition artifacts allowed by
the accepted control-object contract. The owner-signed canonical bytes must
not be edited. Any factual or limitation edit changes the digest and requires
owner re-signing and a new review.

The owner-signed record describes the pre-review state in its explicit
review-pending limitation. If the reviewer concludes that this wording cannot
remain in the completed artifact, the disposition must be **REVISE AND
RE-REVIEW**; it must not be silently changed after owner signing.

Until the fresh reviewer completes those steps, do not close `SH16-005` and do
not begin any downstream action.
