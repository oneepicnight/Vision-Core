# Vision-Core v1.6 Census Owner-Signing Handoff

## Status

**APPROVED FOR OWNER SIGNING; KEY REGISTRATION AND SIGNATURES PENDING.**

Independent review of commit
`acb6195bddf8703fb9c02fb225d894f77b7d09cc`, tree
`329502d9e4797e0c98aa871980361336453faa05`, returned 39 pass and zero fail.
The USB limitation was accepted as non-blocking provided it remains explicit.

This handoff does not close `SH16-005` or authorize implementation.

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

## Owner input required

Before a signature can be assembled, supply through the approved offline
key-registration process:

- the Ed25519 public key;
- its stable key ID;
- the approved signature serialization/encoding; and
- the detached operator signature over the frozen response hash.

Never place a private key, seed, password, or signing-device secret in this
repository or conversation. No agent may manufacture an owner signature or
silently choose a release-authority key.

## Byte check before signing

On Windows, verify the exact file before giving it to the signer:

```powershell
$p = 'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json'
$b = [System.IO.File]::ReadAllBytes($p)
if ($b[-1] -ne 0x0a -or $b -contains 0x0d) { throw 'Reject non-canonical line endings' }
(Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash.ToLowerInvariant()
```

The output must equal the frozen SHA-256 above. This check is read-only.

## Sequence after operator signature

1. Verify the registered key ID, exact response bytes, response hash, and
   detached operator signature.
2. Add the verified operator signature state and registered owner key ID to a
   final canonical LF census record while preserving the USB limitation.
3. Set the closure time and final conclusion only after every factual field is
   frozen.
4. Compute
   `SHA256("VISION_STRICT_NETWORK_CENSUS_V1\x00" || canonical_json_without_signatures)`.
5. Obtain the repository-owner signature over that domain-separated digest.
6. Give the exact canonical bytes, public keys/key IDs, signatures, hashes, and
   transcript to the independent reviewer.
7. The reviewer verifies all signatures and adds the required independent
   reviewer signature. Only a successful verification may recommend closing
   `SH16-005`.

Core implementation, database migration, merge, release, deployment, VIS
timelocks, and Vision Exchange production remain **NO-GO** throughout this
sequence.
