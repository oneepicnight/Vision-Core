# Vision-Core v1.6 Final Census Signature Independent Review

## Disposition

**APPROVE — COMPLETE SIGNATURE THRESHOLD MAY RECOMMEND CLOSURE OF `SH16-005`**

The immutable final-review package identified by SHA-256
`9a662baf821cf664b844f843b96c80744c0f3eccd25dde437298ebab1711c454`
passed the required final-signature and prior-evidence checks. The owner/operator
and repository-owner signatures are valid Ed25519 signatures over the specified
inputs. A separate independent-reviewer registration and raw 64-byte Ed25519
signature over the same domain-separated census digest accompany this report.

This report does not edit the 9,550-byte owner-signed record. It recommends
closure only after the owner imports this reviewer overlay, verifies its
manifest and signature, and records the threshold result. It does not itself
change repository or gate state.

## Review identity and reviewed objects

| Item | Value |
| --- | --- |
| Independent reviewer | `openai-codex-independent-reviewer-20260821` |
| Review date | `2026-08-21` |
| Repository carrier HEAD | `3647c468a56490b96c614331eef2be9eb0a04827` |
| Repository carrier tree | `381623173139bfc3dfd64ab723ba91dea7c2ae0e` |
| Frozen census evidence commit | `acb6195bddf8703fb9c02fb225d894f77b7d09cc` |
| Frozen census evidence tree | `329502d9e4797e0c98aa871980361336453faa05` |
| Approved r2 design | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` |
| Runtime baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Independent-review package manifest | `9a662baf821cf664b844f843b96c80744c0f3eccd25dde437298ebab1711c454` |
| Final owner-signed record | 9,550 bytes; `1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546` |
| Canonical JSON without signatures | 8,992 bytes; `40633e8ef1d1bd257d844e9791ed6eae7a9225d839034fe1c1ef69e5093c29a7` |
| Domain-separated census digest | `a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d` |

The final signing artifacts are uncommitted at the carrier HEAD. Their review
identity is therefore the immutable package manifest above, not an assertion
that they are contained in that Git tree.

## Reproduced validation

- Independent package inventory: 52 files, zero hash/size failures, zero
  inventory differences, zero reparse points, and zero writable files.
- Final signature verifier: **32 PASS / 0 FAIL**.
- Prior census evidence verifier: **39 PASS / 0 FAIL** using the exact LF bytes
  from the manifest-verified package.
- Independent OpenSSL verification: both owner/operator and repository-owner
  signatures verified successfully.
- The reviewer overlay verifier passes the public registration, key-ID
  derivation, SPKI/raw-key binding, record binding, and raw signature.

The first prior-evidence rerun from an ordinary Windows Git checkout produced
35 pass and four failures because Git converted the two canonical JSON files
to CRLF. This exactly reproduced the known byte-portability hazard. Replacing
only those two scratch-copy files with the immutable package's manifest-verified
LF bytes produced 39/39. The source repository and review package were not
modified.

## Required review questions

1. **Operator/custodian roster:** accepted as the complete known roster. The
   owner is the sole reported repository owner, operator, miner, tester,
   distributor/custodian, and archivist; no supplied evidence identifies a
   second person or host.
2. **Manifest completeness:** accepted. The evidence accounts for 4,110 Core
   database directories, 45 legacy files, 248 binaries, zero strict stores,
   the known repositories, and the historical public endpoint.
3. **No-real-user-value conclusion:** supported and now owner-signed. All 4,155
   classified database rows say the census did not open them and they never
   represented user value; no contrary item appears.
4. **Blocking classifications:** none. No owner-classified item remains
   `POSSIBLE_PRODUCTION_HISTORY` or `UNSUPPORTED_OR_UNKNOWN`.
5. **Unmounted USB:** accepted as a non-blocking declared limitation. The exact
   limitation remains: “the identified offline USB legacy copy was not
   mounted, hashed, or independently enumerated”. Contrary future USB evidence
   is an immediate stop condition and reopens lineage review.
6. **Hashes and counts:** reproduced by 32/32 final-signature checks and 39/39
   prior-evidence checks.
7. **Canonical bytes and signatures:** accepted. Canonical UTF-8/LF shape,
   key-ID derivation, raw/SPKI public-key binding, domain separation, and both
   detached owner signatures reproduce. OpenSSL independently agrees.
8. **`SH16-005` closure:** yes, without weakening or waiver, after this
   reviewer overlay is imported and independently reverified. The report and
   reviewer signature satisfy the previously missing independent-reviewer
   portion of the threshold.

## Frozen limitations

All three owner-signed limitations are accepted. The sentence saying a
distinct reviewer had not yet completed verification remains valid as a
description of the pre-review state frozen and signed by the owner. This
separate dated overlay records the later transition; silently editing the
owner-signed bytes is forbidden.

## Reviewer public identity and signature

| Item | Value |
| --- | --- |
| Raw Ed25519 public key | `1e396c3bc4cf97ee896abd1a5628c870f84a8daff8ca51252c6b647adf464be3` |
| Stable key ID | `ae0e91c9e076eca72196da867b7dcc763ab5b1efa6476ddf1935ca0a4211295d` |
| Signature encoding | raw 64-byte detached Ed25519 |
| Signature | `68dbceed3211baebcd0a50b1dcaf2549f22266ddd7a91e06fbcba35cddd5bfa18bb424a5f46227ec18e48685205d6f08a8bed94e44d0db1b0cfeb335ec231405` |
| Signature input | raw 32-byte digest `a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d` |

The reviewer key is single-purpose for this exact digest. It was generated in
process memory; private key material was never serialized or written and is no
longer available after process exit.

## Gate consequence

`SH16-005` remains mechanically open until the owner records closure, but its
complete evidence/signature threshold is now available and this review
recommends closure. No implementation, migration, merge, release, deployment,
Desktop, VIS timelock, or Vision Exchange production action is authorized by
this census review.

