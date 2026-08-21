# Vision-Core v1.6 Census Independent Review Instructions

Execution result: **APPROVE CENSUS FOR OWNER SIGNING**, 39 pass and zero fail,
recorded in `review/VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_REVIEW_REPORT.md`.

## Role and authority

Act as a distinct independent reviewer of the strict-height network/database
census. Review evidence only. Do not modify Core runtime or consensus code,
Cargo files, databases, Desktop, Exchange runtime, checkpoints, remotes, tags,
or release branches. Do not sign for the owner or invent missing evidence.

The reviewed strict-height design is commit
`06445a841f8273e48c7921f8a7ba0f146c6c80b4`. This census work does not reopen
that design review; it tests the historical premise required by `SH16-005`.

## Questions the review must answer

1. Is `repository-owner-primary` credibly the complete operator/custodian
   roster, given the owner testimony and discovered evidence?
2. Do the manifests account for all known local Core and legacy databases,
   binaries, repositories, and the historical public endpoint?
3. Is the conclusion that no chain ever represented real user value supported,
   contradicted, or not established?
4. Does any item require `POSSIBLE_PRODUCTION_HISTORY` or
   `UNSUPPORTED_OR_UNKNOWN` classification?
5. Is the unmounted, unhashed USB described as a duplicate legacy Vision Node
   copy a non-blocking declared limitation, or must it be mounted and examined?
6. Do all recorded evidence hashes and counts reproduce?
7. Are the canonical JSON shape, key ordering, trailing newline, key IDs, and
   detached signatures correct?
8. Can `SH16-005` close without weakening or waiving its threshold?

## Required evidence

Review at minimum:

- `VISION_STRICT_HEIGHT_V1_6_CENSUS_EXECUTION_STATUS.md`;
- `VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_TESTIMONY.md`;
- `VISION_STRICT_HEIGHT_V1_6_NETWORK_CENSUS_ATTESTATION_R1.md`;
- `evidence/strict-height-census-v1/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json`;
- `evidence/strict-height-census-v1/VISION_STRICT_HEIGHT_V1_6_CENSUS_UNSIGNED_DRAFT.json`;
- both original and owner-classified Core/legacy CSV manifests;
- the strict-store, binary, summary, and output-hash manifests; and
- `evidence/strict-height-census-v1/VISION_NODE_GITHUB_REFS_20260815.txt`.

The frozen owner-response payload SHA-256 is
`e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549`.
The current unsigned census draft SHA-256 is
`86d970422a6f75dda61b1225e94cf696f1c26f65eb3e56c4367749626e553f5e`.
The latter is not a final signing digest and must change when registered key
IDs and signatures are added.

## Mandatory reproduction

Independently verify:

- 4,110 owner-classified Core rows: one `MODERN_CORE_GENESIS_ONLY` and
  4,109 `MODERN_CORE_QUALIFICATION_OR_SOAK`;
- 45 owner-classified legacy rows: 40 `OLD_VISION_NODE_TESTNET` and five
  `CONSTELLATION_SYNTHETIC_TESTNET`;
- zero rows marked as representing user value;
- zero databases opened by the census;
- all documented SHA-256 hashes;
- JSON parsing, recursively lexicographic object keys, UTF-8 encoding, and
  trailing newline; and
- read-only resolution of the Vision-Node remote if network access and
  authorization permit it.

Do not open an original database to satisfy the review. Any database inspection
requires a separately authorized, copy-only forensic procedure.

## Required disposition

Return exactly one disposition:

- `APPROVE CENSUS FOR OWNER SIGNING`;
- `REVISE AND RE-REVIEW`; or
- `FAIL — POSSIBLE PRODUCTION HISTORY`.

List every finding with severity, evidence, required correction, and whether it
blocks `SH16-005`. Explicitly state the USB-limitation decision. Approval before
valid owner/operator signatures means only that the evidence is ready for the
signing sequence; it does not close the census.

After signatures are supplied, verify the exact signed canonical bytes and
signature threshold before adding the independent reviewer signature. Only then
may the report recommend closing `SH16-005`.

Regardless of review outcome, consensus implementation, migration, merge,
release, deployment, VIS timelocks, and Vision Exchange production remain
**NO-GO** until separately authorized.
