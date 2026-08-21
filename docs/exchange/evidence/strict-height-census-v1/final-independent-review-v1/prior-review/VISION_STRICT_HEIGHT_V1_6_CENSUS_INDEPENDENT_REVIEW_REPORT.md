# Vision-Core v1.6 Census Independent Review Report

## Disposition

**APPROVE CENSUS FOR OWNER SIGNING**

The census evidence at commit
`acb6195bddf8703fb9c02fb225d894f77b7d09cc`, tree
`329502d9e4797e0c98aa871980361336453faa05`, is internally consistent and
sufficient to proceed to the owner/operator signing sequence. No reviewed item
requires `POSSIBLE_PRODUCTION_HISTORY` or `UNSUPPORTED_OR_UNKNOWN` at this
stage. The unmounted USB is accepted as a declared, non-blocking limitation.

This is a pre-signing approval only. `SH16-005` remains **OPEN** because the
owner key ID, operator signature, repository-owner census signature, and
independent reviewer signature do not yet exist. Core implementation,
migration, merge, release, deployment, VIS timelocks, and Vision Exchange
production remain **NO-GO**.

## Review identity and boundaries

| Item | Verified value |
| --- | --- |
| Census branch | `research/vision-core-strict-height-v1-6-census` |
| Census commit | `acb6195bddf8703fb9c02fb225d894f77b7d09cc` |
| Census tree | `329502d9e4797e0c98aa871980361336453faa05` |
| Reviewed r2 design | `06445a841f8273e48c7921f8a7ba0f146c6c80b4` |
| Runtime baseline | `890c98a02c7147e166805fe52002d22d1fcd81f9` |
| Frozen owner payload SHA-256 | `e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549` |
| Unsigned draft SHA-256 | `86d970422a6f75dda61b1225e94cf696f1c26f65eb3e56c4367749626e553f5e` |
| Runtime/Cargo delta | none |
| Database opens by review | zero |
| Remote writes | zero |

The review inspected frozen evidence only. It did not run Vision-Core or
Vision Node, initialize sled, inspect database keys, mount the USB, modify a
database, sign for the owner, modify a runtime, or alter a remote.

## Required review questions

### 1. Is the operator/custodian roster complete?

**Supported as the complete known roster, subject to signature.** The owner
identifies `repository-owner-primary` as the sole repository owner, release
authority, operator, miner, tester, distributor/custodian, and archivist. The
owner explicitly reports no other operator, distributor, recipient, or
custodian. The local evidence, historical endpoint provenance, repository
lineage, and offline-copy description identify no second person or independent
host.

This conclusion is necessarily scoped to known people and supplied evidence;
it is not metaphysical proof that no lost copy exists. That is the reason the
owner response, limitations, and reviewer conclusion must be signed. Public
availability of a source repository does not by itself identify an additional
operator or a value-bearing network.

### 2. Do the manifests account for known databases, binaries, repositories, and the endpoint?

**Yes.** The original and classified manifests reconcile one-to-one:

| Evidence family | Original | Classified | Unique path match |
| --- | ---: | ---: | --- |
| Core `chain.db` directories | 4,110 | 4,110 | 4,110/4,110 |
| Legacy database files | 45 | 45 | 45/45 |
| Strict `store-v2.sled` directories | 0 | N/A | zero found |
| Vision executables | 248 | N/A | 248 inventoried and hashed |

The local scan covered `C:\Vision` and the complete current user profile on the
only mounted filesystem volume. The owner testimony supplies the external
scope: one unmounted USB legacy duplicate and the public Vision-Node source
repository. The retained WAN provenance accounts for the historical public IP
on the same laptop. No active node process, listener, service, or scheduled
task was reported in the frozen census summary.

### 3. Is the no-user-value conclusion established?

**Supported; not contradicted.** All 4,155 owner-classified database rows state
that they were not opened by the census and did not represent user value. The
owner states that the wallet never became send-capable, no Vision chain was
used for real user value, and no modern Core post-genesis lineage was offered
as authoritative production history.

The testimony is corroborated by:

- the one genesis-only release Core store;
- qualification, alpha, replay, diagnostic, soak, temporary, and WAN dry-run
  path history for the remaining Core stores;
- prior v1.5 forensic separation of the old 37,015-block Vision Node testnet
  and the Constellation synthetic testnet;
- the retained WAN dry-run provenance and non-production status history; and
- the absence of any contradictory operator, unknown-item, or user-value row.

The decisive historical statement still needs the owner's cryptographic
signature. Until then the classification is review-supported testimony, not a
closed attestation.

### 4. Does any item require a blocking classification?

**No on the supplied evidence.** The raw filesystem heuristic appropriately
left 11 Core paths and 39 legacy files as `UNSUPPORTED_OR_UNKNOWN`. The owner
classified those items in derivative manifests while preserving every original
row and path. The resolution is credible when combined with the path context,
prior forensics, sole-owner history, and no-value testimony.

No owner-classified row remains `POSSIBLE_PRODUCTION_HISTORY` or
`UNSUPPORTED_OR_UNKNOWN`. Labels containing `mainnet`, commit age, chain
length, or public reachability were not treated as proof of production
authority.

### 5. Is the USB limitation blocking?

**Non-blocking for owner signing.** The sole identified owner describes the USB
as a duplicate of legacy Vision Node test material, not a distinct modern Core
store or value-bearing lineage. Prior evidence already classifies the relevant
legacy lineage, and the final signed record will retain the fact that the USB
was not mounted, hashed, or independently enumerated.

The decision is conditional only in the fail-closed sense: if the USB is later
mounted and contains contrary material, or if its owner-described identity
changes, implementation must stop and lineage review must reopen. This does not
require mounting the device before the current signing sequence.

### 6. Do hashes and counts reproduce?

**Yes.** The independent verifier produced **39 PASS / 0 FAIL**. It reproduced:

- all 11 documented artifact hashes, including the payload and unsigned draft;
- all five rows of the local output hash-and-size manifest;
- the 4,110 Core and 45 legacy row totals and exact classifications;
- zero user-value rows, zero opened database rows, and zero blocking owner
  classifications;
- the WAN provenance hash
  `e81a2363715c5acb4ff230cbccefd0345027923532fc3cc2411a4808e22062e2`;
  and
- the independent read-only Vision-Node remote resolution of `HEAD`, `main`,
  and `v1.0.4` to
  `bd373a0ea8bc6ff9bf54078f8325d811efa940ea`.

### 7. Are canonical JSON and signatures correct?

**Canonical pre-signing JSON is correct; signatures cannot yet be verified.**
The exact supplied files and committed blobs:

- parse as JSON;
- are valid UTF-8 without BOM;
- use recursively lexicographic object-key ordering;
- contain no insignificant whitespace; and
- end in one LF newline, not CRLF.

The draft correctly records the pre-signing state: owner key ID `PENDING`, one
unsigned operator bound to the frozen response hash, an empty signatures array,
and conclusion `PENDING_SIGNATURES_AND_INDEPENDENT_REVIEW`.

A byte-portability hazard was independently demonstrated. With the global Git
setting `core.autocrlf=true`, a fresh Windows worktree converted the canonical
LF files to CRLF, changing their filesystem hashes. The committed blobs and
the supplied source worktree remain correct, so this is not a reason to revise
the census. It is a hard signing condition: every signer and verifier must hash
the exact canonical bytes first and reject a CRLF-altered copy. An explicit LF
Git attribute or equivalent byte-preserving handoff is recommended for the
final signed artifact.

### 8. Can `SH16-005` close without weakening its threshold?

**Not yet; yes after the full signature threshold is satisfied and verified.**
This review authorizes the next step—owner signing—without waiving any
requirement. `SH16-005` remains open until registered key IDs, valid
owner/operator signatures, the final domain-separated census signature, exact
canonical bytes, and the independent reviewer signature are all present and
verified.

## Signing handoff conditions

The next authorized sequence is:

1. Use only the owner-response bytes whose SHA-256 is
   `e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549`.
2. Register the owner Ed25519 public key and stable key ID through the approved
   channel; do not place private key material in the repository or transcript.
3. Obtain the operator signature binding the frozen response.
4. Assemble the final compact canonical LF census with the correct key IDs,
   signature state, limitations, close time, and conclusion.
5. Compute the specified domain-separated digest over canonical JSON without
   signatures and obtain the repository-owner signature.
6. Return the exact bytes, detached signatures, key IDs/public keys, and digest
   transcript for independent verification.
7. Only after successful verification may the independent reviewer sign and
   recommend closing `SH16-005`.

Any mismatch or newly contrary evidence changes the disposition to fail-closed
and preserves every downstream NO-GO.

## Final gate table

| Gate | Result after this review |
| --- | --- |
| Census evidence review | **PASS** |
| Owner signing authorization | **GO** |
| Owner/operator signatures | **PENDING** |
| Independent signature verification | **PENDING** |
| Independent reviewer signature | **PENDING** |
| `SH16-005` closure | **NO-GO / OPEN** |
| Post-review owner design acceptance | **BLOCKED BY `SH16-005`** |
| Core implementation or migration | **NO-GO** |
| Merge, release, or deployment | **NO-GO** |
| VIS timelocks | **NO-GO** |
| Vision Exchange production | **NO-GO** |

## Review artifacts

- `VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_VERIFICATION.ps1`
- `VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_VERIFICATION_EVIDENCE.md`
- `VISION_STRICT_HEIGHT_V1_6_CENSUS_REVIEW_FINDINGS.md`

These review artifacts are external to the supplied candidate. They make no
change to its commit, tree, runtime, database, or release state.
