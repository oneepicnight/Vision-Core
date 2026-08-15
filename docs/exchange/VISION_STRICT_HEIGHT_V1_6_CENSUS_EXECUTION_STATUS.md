# Vision-Core v1.6 Census Execution Status

## Disposition

**LOCAL DISCOVERY COMPLETE; SIGNED CENSUS PENDING AND BLOCKING.**

The local filesystem and host-state phase has been executed without opening a
database. It does not satisfy `SH16-005`: the repository owner has not supplied
the authoritative operator roster, external/offline locations have not been
attested, 50 discovered database locations remain
`UNSUPPORTED_OR_UNKNOWN`, the other path-based classifications remain
provisional, and no required signature exists.

This package does not authorize owner acceptance, implementation, migration,
merge, release, deployment, VIS timelocks, wallet exposure, or Vision Exchange
production.

## Exact context

| Item | Value |
| --- | --- |
| Census branch | `research/vision-core-strict-height-v1-6-census` |
| Census base | `63fe7cd7dab083e087d6996f984a2d48ad9df036` |
| Reviewed design commit | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` |
| Reviewed design tree | `21bf475c5e02de3fe147f5f6f228c4e8d784fb01` |
| Source baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Local inventory time | `2026-08-15T18:36:21.3737146Z` |
| Database engines invoked | 0 |
| Runtime/Cargo/database mutations | none |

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

## Database classification state

The classification in the CSV manifests is deliberately provisional. Path
names are discovery evidence, not operator testimony or chain identity.

| Family | Count | Provisional classification |
| --- | ---: | --- |
| Named temporary, validation, replay, diagnostic, soak, or evidence Core stores | 4,098 | `MODERN_CORE_QUALIFICATION_OR_SOAK` |
| Release Core `data/chain.db` | 1 | `MODERN_CORE_GENESIS_ONLY`, supported by the prior copy-only metadata scan |
| Alpha/ambiguous Core paths, including `$USER_PROFILE\--help\chain.db` | 11 | `UNSUPPORTED_OR_UNKNOWN` |
| Preserved 37,015-block database | 1 | `OLD_VISION_NODE_TESTNET`, supported by prior forensic evidence and owner testimony |
| Files under the Constellation v3 archive | 5 | `CONSTELLATION_SYNTHETIC_TESTNET` |
| Other legacy Vision Node database and auxiliary-store files | 39 | `UNSUPPORTED_OR_UNKNOWN` pending owner/operator classification |

The 50 `UNSUPPORTED_OR_UNKNOWN` items prevent a closed census until their
custodian confirms purpose, network identity, and whether they ever
represented user value. The remaining path-based classifications also require
operator attestation. No database was opened to force a classification.

## Network history evidence

No node is currently listening on this machine. Historical evidence identifies
a public Vision-Core WAN dry run that advertised `66.227.245.188:auto`, used
HTTP port `17070`, mined a qualification chain, and identified source commit
`c141bb83cc307fedd6d73ee8fd86af6185799e5d`. Its provenance file has SHA-256
`e81a2363715c5acb4ff230cbccefd0345027923532fc3cc2411a4808e22062e2`.

Local records classify that activity as an Internet dry run, not authoritative
production. The operator must still attest that it held no user value, identify
every other public endpoint or peer operator, and state whether the endpoint,
port-forward, DNS, VM, or backup remains reachable.

## Evidence manifests

All paths below are relative to `docs/exchange/evidence/strict-height-census-v1`.

| File | SHA-256 |
| --- | --- |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_CHAIN_DATABASES.csv` | `e3006db3a1fd8a1e2208ae01296470a563394b5ceb456a9149dfa222e0a1433d` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_STRICT_STORES.csv` | `f1945cd6c19e56b3c1c78943ef5ec18116907a4ca1efc40a57d48ab1db7adfc5` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_LEGACY_DATABASES.csv` | `035f48cbbd300a8c0053ccd4f7e3a8f667e74137de0633ded5681bb03c684da3` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_BINARIES.csv` | `316c6e6caa4fef1bace1064859536de8ec9282e96112cbe161e0496105f83223` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_SUMMARY.json` | `7300be1f263d68996788fafb2926f08f01f205442c4b7c7c2a87cbb3d15a1929` |
| `VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_OUTPUT_SHA256.csv` | `945ce67221da3f3dbd6765c317588b5a6a99e95313bd812d9811ac9f39b4a4ba` |

The reproducible non-production tool is
`docs/exchange/review/strict_height_local_census_inventory.ps1`.

## Blocking external inputs

The following are mandatory before a canonical census can close:

1. The repository owner supplies the complete operator/custodian roster.
2. Every responding operator submits an inventory, negative-search statement,
   or inability-to-search statement covering their systems and media.
3. The owner classifies the 11 ambiguous Core paths and 39 legacy files, or
   authorizes copy-only follow-up forensics where testimony is insufficient.
4. The owner identifies every laptop, VM, removable disk, backup, cloud volume,
   archive, public endpoint, DNS record, and recipient outside the searched
   local roots.
5. The historical public seed and every peer or joining machine are accounted
   for, including whether any chain ever represented user value.
6. Owner/operator Ed25519 key IDs and detached signatures are supplied through
   an approved offline signing process.
7. A distinct independent reviewer verifies completeness and signs the closed
   canonical manifest.

## Current gate

| Gate | Status |
| --- | --- |
| Local host discovery | **COMPLETE** |
| Local artifact hashes | **COMPLETE** |
| Database engine opened by census | **NO** |
| Operator roster and external scope | **PENDING** |
| Unknown item resolution | **PENDING** |
| Owner/operator signatures | **PENDING** |
| Independent completeness review/signature | **PENDING** |
| `SH16-005` | **OPEN; NOT WAIVED** |
| Post-review owner acceptance | **BLOCKED** |
| Consensus implementation | **NO-GO** |
| Vision Exchange production | **NO-GO** |
