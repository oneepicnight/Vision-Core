# Vision-Core v1.6 Census Signature Gate Closeout

## Disposition

**`SH16-005` CLOSED — COMPLETE SIGNATURE THRESHOLD VERIFIED; NOT WAIVED.**

At `2026-08-21T14:29:05Z`, the owner-controlled repository workspace imported
the fresh independent-reviewer overlay byte-for-byte, reverified its public
manifest and detached Ed25519 signature, and reverified the unchanged
owner-signed census package. The independent reviewer disposition is:

> APPROVE — complete signature threshold may recommend closure of `SH16-005`.

This closeout records only the census-signature gate transition. It is not
post-review owner acceptance of the v1.6-r2 design and does not authorize Core
implementation, migration, merge, release, deployment, Desktop, VIS timelock,
wallet, or Vision Exchange production work.

## Bound objects

| Item | Value |
| --- | --- |
| Carrier commit | `3647c468a56490b96c614331eef2be9eb0a04827` |
| Carrier tree | `381623173139bfc3dfd64ab723ba91dea7c2ae0e` |
| Frozen census evidence commit | `acb6195bddf8703fb9c02fb225d894f77b7d09cc` |
| Frozen census evidence tree | `329502d9e4797e0c98aa871980361336453faa05` |
| Frozen operator-response SHA-256 | `e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549` |
| Final-review package manifest SHA-256 | `9a662baf821cf664b844f843b96c80744c0f3eccd25dde437298ebab1711c454` |
| Canonical census without signatures SHA-256 | `40633e8ef1d1bd257d844e9791ed6eae7a9225d839034fe1c1ef69e5093c29a7` |
| Domain-separated census digest | `a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d` |
| Final owner-signed record | 9,550 bytes; SHA-256 `1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546` |
| Reviewer-overlay public manifest SHA-256 | `1691ff0905ff1f565e9782221d5b3a6b43719012e60fb750e8cd693d6f3f5e97` |
| Imported reviewer overlay | `evidence/strict-height-census-v1/final-independent-reviewer-overlay-v1` |

The 9,550-byte owner-signed record was not edited. The reviewer overlay is a
separate, dated evidence layer bound to its hash and the same census digest.

## Complete signature threshold

| Role | Raw Ed25519 public key | Stable key ID | Signature status |
| --- | --- | --- | --- |
| Owner/operator and repository owner | `7b4dd59bec4eac06c8ae0efbd59111b1c2232ce166db9a4c3a67756f32835b0b` | `1c8d80fab64c62b3be40406f139f0be065eabbc5328daeca9da8076072759528` | **VERIFIED** |
| Independent reviewer | `1e396c3bc4cf97ee896abd1a5628c870f84a8daff8ca51252c6b647adf464be3` | `ae0e91c9e076eca72196da867b7dcc763ab5b1efa6476ddf1935ca0a4211295d` | **VERIFIED** |

The independent-reviewer signature is raw 64-byte detached Ed25519:

```text
68dbceed3211baebcd0a50b1dcaf2549f22266ddd7a91e06fbcba35cddd5bfa18bb424a5f46227ec18e48685205d6f08a8bed94e44d0db1b0cfeb335ec231405
```

Its input is the raw 32-byte domain-separated census digest shown above. The
reviewer key ID reproduced exactly as:

```text
lowercase_hex(SHA256("VISION-STRICT-ED25519-KEY-ID-V1\0" || public_key_raw_32))
```

No private key, seed, password, or signing-device secret was imported or
recorded.

## Owner import verification

The imported overlay contained 13 manifest-accounted artifacts plus
`PUBLIC_REVIEW_SHA256SUMS.txt`: 14 files total, all read-only, with zero missing,
extra, mismatched, or reparse-point files. The source and imported copies were
byte-identical.

The owner-controlled verification used:

- PowerShell `7.6.4`;
- Git `2.55.0.windows.2`;
- Python `3.12.13`; and
- cryptography `50.0.0`.

Results:

```text
OVERLAY MANIFEST PASS: 13 entries + manifest; 14 read-only files
RESULT: REVIEWER OVERLAY PASS
RESULT: 32 PASS / 0 FAIL
```

The independent reviewer separately recorded the prior census evidence result
as `39 PASS / 0 FAIL` and independently verified both owner signatures with
OpenSSL `3.5.7`.

## Preserved facts and limitation

Closure does not change the sole-owner testimony, the legacy-testnet
classification, or the conclusion that no real user value was identified. The
following limitation remains unchanged and accepted as non-blocking:

```text
the identified offline USB legacy copy was not mounted, hashed, or independently enumerated
```

Contrary future evidence reopens lineage review. The census must also be
repeated at the later implementation/release freeze as required by ADR 0016;
this closeout does not pre-approve that future census or any downstream gate.
