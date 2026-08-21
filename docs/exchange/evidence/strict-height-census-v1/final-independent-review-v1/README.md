# Vision-Core v1.6 Final Census Independent-Review Package

## Status

This is immutable review input for a fresh independent reviewer. The
owner/operator and repository-owner signatures are present and independently
verified by the assembler-side read-only tool. The independent reviewer
disposition and signature are absent. `SH16-005` remains **OPEN** and every
downstream implementation, migration, merge, release, deployment, Desktop,
timelock, and Exchange action remains **NO-GO**.

Do not edit files in this directory. Copy reviewer outputs to a separate
location. Any input change must fail the package manifest.

On Windows, use a byte-identical copy at a short path if the repository's deep
path exceeds the legacy path limit. Reverify `PACKAGE_MANIFEST.json` after the
copy and before review.

## Layout

- `owner-signing-v1/`: exact canonical bytes, keys, signatures, transcripts,
  and the owner-signed manifest;
- `census-evidence/`: frozen local and owner-classified census evidence;
- `census-control/`: accepted attestation, testimony, status, and review rules;
- `prior-review/`: the 39/39 pre-signing independent review and verifier; and
- `tools/`: the public assembler used to create the owner-signing package.

The root verifier and final review instructions are:

- `VISION_STRICT_HEIGHT_V1_6_FINAL_SIGNATURES_INDEPENDENT_VERIFICATION.py`;
- `VISION_STRICT_HEIGHT_V1_6_FINAL_SIGNATURE_REVIEW_INSTRUCTIONS.md`.

`PACKAGE_MANIFEST.json` accounts for every package file except itself using
exact relative paths, byte counts, and SHA-256 hashes.

## Required first checks

From this directory, independently verify the package manifest without writing
to the package, then run:

```text
python VISION_STRICT_HEIGHT_V1_6_FINAL_SIGNATURES_INDEPENDENT_VERIFICATION.py --package-dir owner-signing-v1
```

The expected result is `32 PASS / 0 FAIL`. This is not the reviewer
disposition. Follow the final review instructions and the accepted census
independent-review instructions before producing any reviewer signature.
