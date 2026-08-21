# Vision-Core v1.6 Census Execution Status

## Disposition

**COMPLETE SIGNATURE THRESHOLD VERIFIED; `SH16-005` CLOSED, NOT WAIVED.**

The read-only local discovery and sole-owner/operator testimony now account for
the known Vision software, databases, source repositories, historical public
endpoint, and one offline USB copy. The owner states that every chain was a
development, test, qualification, or soak artifact; none represented real user
value; and the wallet never acquired send capability.

This resolves the prior operator-roster and unknown-classification questions as
testimony. Independent review of census commit `acb6195` reproduced 39 checks
with zero failure and accepted the unmounted USB as an explicit non-blocking
limitation. The dedicated release-authority public key is registered, and the
operator and repository-owner signatures verify. A distinct independent
reviewer reproduced the final signature checks at 32/32 and the prior census
evidence at 39/39, issued an approval disposition, and added a valid detached
Ed25519 reviewer signature. Owner-controlled import verification reproduced
the overlay manifest, reviewer signature, and unchanged owner-signed record.
`SH16-005` is therefore closed without weakening or waiver.

This package did not itself authorize owner acceptance. A later separate owner
disposition accepted the exact r2 design. Neither action authorizes
implementation, migration, merge, release, deployment, VIS timelocks, wallet
exposure, or Vision Exchange production.

## Exact context

| Item | Value |
| --- | --- |
| Census branch | `research/vision-core-strict-height-v1-6-census` |
| Census base | `63fe7cd7dab083e087d6996f984a2d48ad9df036` |
| Reviewed design commit | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` |
| Reviewed design tree | `21bf475c5e02de3fe147f5f6f228c4e8d784fb01` |
| Source baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Local inventory time | `2026-08-15T18:36:21.3737146Z` |
| Owner testimony date | `2026-08-15` |
| Owner/operator roster | one: `repository-owner-primary` |
| Database engines invoked | 0 |
| Runtime/Cargo/database mutations | none |
| Owner-signing worktree base | `3647c468a56490b96c614331eef2be9eb0a04827` |
| Registered release-authority key ID | `1c8d80fab64c62b3be40406f139f0be065eabbc5328daeca9da8076072759528` |
| Canonical census digest | `a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d` |
| Final owner-signed record SHA-256 | `1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546` |
| Independent reviewer key ID | `ae0e91c9e076eca72196da867b7dcc763ab5b1efa6476ddf1935ca0a4211295d` |
| Reviewer-overlay manifest SHA-256 | `1691ff0905ff1f565e9782221d5b3a6b43719012e60fb750e8cd693d6f3f5e97` |
| Census signature-gate close time | `2026-08-21T14:29:05Z` |

## Local host discovery

The inventory searched `C:\Vision` and the complete current user profile on the
only mounted filesystem volume. It enumerated filesystem metadata and hashed
retained files. It did not initialize sled, run Vision-Core, run Vision Node,
or inspect database keys.

| Evidence | Result |
| --- | ---: |
| Vision-Core-style `chain.db` directories | 4,110 |
| Strict `store-v2.sled` directories | 0 |
| Legacy database files under known Vision Node locations | 45 |
| Retained Vision executables | 248 |
| Active Vision-Core/Vision Node processes | 0 |
| Active node TCP listeners | 0 |
| Vision services | 0 |
| Vision scheduled tasks | 0 |
| Retained Vision-labeled firewall rules | 84 |

One Vision Desktop test executable was observed during the preliminary host
check. It had no listening socket and exited independently before the frozen
inventory. It was concurrent Desktop work, not a node, and was not stopped or
modified.

## Owner classification

The original discovery manifests remain immutable. Owner-classified derivative
manifests apply the testimony to every discovered database path.

| Family | Count | Owner classification | User value |
| --- | ---: | --- | --- |
| Release Core `data/chain.db` | 1 | `MODERN_CORE_GENESIS_ONLY` | no |
| All other local Core stores | 4,109 | `MODERN_CORE_QUALIFICATION_OR_SOAK` | no |
| Legacy Vision Node files outside Constellation | 40 | `OLD_VISION_NODE_TESTNET` | no |
| Constellation v3 archive files | 5 | `CONSTELLATION_SYNTHETIC_TESTNET` | no |

The owner is the sole reported software custodian, operator, miner, tester, and
archivist. No other user, peer operator, distributor, or value-bearing network
was identified. The detailed statement is preserved in
`VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_TESTIMONY.md`.

## External, repository, and network evidence

The owner identified one offline USB containing a duplicate of legacy Vision
Node. It was not mounted, hashed, or independently enumerated and remains a
declared review limitation.

The legacy source remote `https://github.com/oneepicnight/Vision-Node.git` was
queried read-only. `HEAD`, `main`, and `v1.0.4` resolved to
`bd373a0ea8bc6ff9bf54078f8325d811efa940ea`. The retrieved refs are frozen in
`VISION_NODE_GITHUB_REFS_20260815.txt`.

The owner confirms that historical public IP `66.227.245.188` was this laptop.
Local provenance classifies it as a temporary Core WAN dry run, not a distinct
operator or production network. No node is currently active or listening.

## Evidence manifests

All evidence paths below are relative to
`docs/exchange/evidence/strict-height-census-v1`.

| File | SHA-256 |
| --- | --- |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_CHAIN_DATABASES.csv` | `e3006db3a1fd8a1e2208ae01296470a563394b5ceb456a9149dfa222e0a1433d` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_STRICT_STORES.csv` | `f1945cd6c19e56b3c1c78943ef5ec18116907a4ca1efc40a57d48ab1db7adfc5` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_LEGACY_DATABASES.csv` | `035f48cbbd300a8c0053ccd4f7e3a8f667e74137de0633ded5681bb03c684da3` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_BINARIES.csv` | `316c6e6caa4fef1bace1064859536de8ec9282e96112cbe161e0496105f83223` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_SUMMARY.json` | `7300be1f263d68996788fafb2926f08f01f205442c4b7c7c2a87cbb3d15a1929` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_OUTPUT_SHA256.csv` | `945ce67221da3f3dbd6765c317588b5a6a99e95313bd812d9811ac9f39b4a4ba` |
| `VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_CORE_DATABASES.csv` | `1c2e133cfe5d7c35632da95150e850618702acacf7276c7e6c112881e20fd3bc` |
| `VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_LEGACY_DATABASES.csv` | `0301ba3cd02dd729e3a806ac7dc1a77a47d1b2b01d0d0be6628639783c38c8a6` |
| `VISION_NODE_GITHUB_REFS_20260815.txt` | `43512506fda2bc975df207408fa3615660392f8c110a96baadd16fe85fb6a866` |
| `VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json` | `e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549` |

The reproducible non-production tool is
`docs/exchange/review/strict_height_local_census_inventory.ps1`.

## Independent census review

The independent reviewer returned **APPROVE CENSUS FOR OWNER SIGNING** against
commit `acb6195bddf8703fb9c02fb225d894f77b7d09cc`, tree
`329502d9e4797e0c98aa871980361336453faa05`.

- Verification: 39 pass, 0 fail.
- Production/unknown classifications: none.
- USB limitation: accepted as non-blocking and required to remain explicit.
- Canonical owner-response hash: reproduced.
- CRLF hazard: signing altered Windows checkout bytes is forbidden.

The report and evidence are preserved under `docs/exchange/review` with their
reviewer-supplied hashes. JSON in the census evidence directory is now governed
by a scoped `text eol=lf` Git attribute. Every signer must still compare the
exact bytes to the frozen SHA-256 before signing.

## Completed closure sequence

The canonical operator response, key registration, detached owner signatures,
domain-separated census digest, independent-review disposition/signature, and
owner-controlled import verification are complete. The immutable owner-signed
record remains unchanged. The exact closure evidence is recorded in
`VISION_STRICT_HEIGHT_V1_6_CENSUS_SIGNATURE_GATE_CLOSEOUT.md` and the imported
reviewer overlay.

## Current gate

| Gate | Status |
| --- | --- |
| Local host discovery | **COMPLETE** |
| Local artifact hashes | **COMPLETE** |
| Database engine opened by census | **NO** |
| Sole-operator roster and external scope | **RECORDED BY OWNER** |
| Unknown item resolution | **RESOLVED BY OWNER TESTIMONY** |
| Independent evidence review | **39/39 PASS** |
| Offline USB enumeration/hash | **NOT PERFORMED; ACCEPTED NON-BLOCKING LIMITATION** |
| Owner/operator signature | **COMPLETE; VERIFIED** |
| Repository-owner census signature | **COMPLETE; VERIFIED** |
| Independent reviewer signature | **COMPLETE; VERIFIED** |
| `SH16-005` | **CLOSED; COMPLETE THRESHOLD; NOT WAIVED** |
| Post-review owner acceptance | **COMPLETE FOR EXACT R2 DESIGN; SEPARATE RECORD** |
| Consensus implementation | **NO-GO** |
| Vision Exchange production | **NO-GO** |
