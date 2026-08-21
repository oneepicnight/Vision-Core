# Vision-Core v1.6 Census Independent Verification Evidence

- Review date: 2026-08-15
- Review mode: evidence-only, read-only
- Candidate commit: `acb6195bddf8703fb9c02fb225d894f77b7d09cc`
- Candidate tree: `329502d9e4797e0c98aa871980361336453faa05`
- Reviewed design commit: `06445a841f8273e48c7921f8a7ba0f146c6c80b4`
- Runtime baseline: `890c98a02c7147e166805fe52002d22d1fcd81f9`
- Verification result: **39 PASS / 0 FAIL**
- Database engines opened: **0**
- Remote mutations: **0**

## Local verification

The independent verifier was run against the exact supplied census worktree:

```powershell
& .\VISION_STRICT_HEIGHT_V1_6_CENSUS_INDEPENDENT_VERIFICATION.ps1 `
  -RepositoryRoot 'C:\Users\bighe\Documents\Codex\2026-08-14\referenced-chatgpt-conversation-this-is-an\work\Vision-Core-strict-height-v1.6-census'
```

Result:

```text
PASS | candidate commit | acb6195bddf8703fb9c02fb225d894f77b7d09cc
PASS | candidate tree | 329502d9e4797e0c98aa871980361336453faa05
PASS | runtime and Cargo delta | none
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_LOCAL_CHAIN_DATABASES.csv | e3006db3a1fd8a1e2208ae01296470a563394b5ceb456a9149dfa222e0a1433d
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_LOCAL_STRICT_STORES.csv | f1945cd6c19e56b3c1c78943ef5ec18116907a4ca1efc40a57d48ab1db7adfc5
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_LOCAL_LEGACY_DATABASES.csv | 035f48cbbd300a8c0053ccd4f7e3a8f667e74137de0633ded5681bb03c684da3
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_LOCAL_BINARIES.csv | 316c6e6caa4fef1bace1064859536de8ec9282e96112cbe161e0496105f83223
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_SUMMARY.json | 7300be1f263d68996788fafb2926f08f01f205442c4b7c7c2a87cbb3d15a1929
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_LOCAL_CENSUS_OUTPUT_SHA256.csv | 945ce67221da3f3dbd6765c317588b5a6a99e95313bd812d9811ac9f39b4a4ba
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_CORE_DATABASES.csv | 1c2e133cfe5d7c35632da95150e850618702acacf7276c7e6c112881e20fd3bc
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_OWNER_CLASSIFIED_LEGACY_DATABASES.csv | 0301ba3cd02dd729e3a806ac7dc1a77a47d1b2b01d0d0be6628639783c38c8a6
PASS | SHA-256 VISION_NODE_GITHUB_REFS_20260815.txt | 43512506fda2bc975df207408fa3615660392f8c110a96baadd16fe85fb6a866
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json | e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549
PASS | SHA-256 VISION_STRICT_HEIGHT_V1_6_CENSUS_UNSIGNED_DRAFT.json | 86d970422a6f75dda61b1225e94cf696f1c26f65eb3e56c4367749626e553f5e
PASS | local output hash manifest | 5/5 hash and size rows
PASS | owner-classified Core rows | 4110
PASS | Core genesis-only classification | 1
PASS | Core qualification classification | 4109
PASS | owner-classified legacy rows | 45
PASS | legacy Vision Node classification | 40
PASS | Constellation classification | 5
PASS | binary rows | 248
PASS | strict-store rows | 0
PASS | databases opened by census | 0/4155
PASS | rows representing user value | 0/4155
PASS | blocking owner classifications | 0
PASS | Core location bijection | 4110/4110 unique paths preserved
PASS | legacy location bijection | 45/45 unique paths preserved
PASS | provisional Core ambiguities | 11, all owner-resolved
PASS | provisional legacy ambiguities | 39, all owner-resolved
PASS | local census inactive state | 0 opens, processes, listeners, services, and tasks
PASS | canonical JSON VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json | UTF-8, no BOM, sorted keys, compact, terminal LF
PASS | canonical JSON VISION_STRICT_HEIGHT_V1_6_CENSUS_UNSIGNED_DRAFT.json | UTF-8, no BOM, sorted keys, compact, terminal LF
PASS | operator payload semantics | sole operator, complete inventory, no value, no unknowns
PASS | draft identity tuple | design, baseline, protocol, diagnostic, ruleset match
PASS | draft operator binding | one operator bound to frozen payload hash
PASS | pre-signing state | key ID and signatures intentionally pending
PASS | draft blocking-gap arrays | both empty
PASS | WAN dry-run provenance SHA-256 | e81a2363715c5acb4ff230cbccefd0345027923532fc3cc2411a4808e22062e2
SUMMARY | PASS=39 | FAIL=0
```

## Independent remote resolution

The following read-only command was run on 2026-08-15:

```powershell
git ls-remote https://github.com/oneepicnight/Vision-Node.git `
  HEAD refs/heads/main refs/tags/v1.0.4 'refs/tags/v1.0.4^{}'
```

Result:

```text
bd373a0ea8bc6ff9bf54078f8325d811efa940ea  HEAD
bd373a0ea8bc6ff9bf54078f8325d811efa940ea  refs/heads/main
bd373a0ea8bc6ff9bf54078f8325d811efa940ea  refs/tags/v1.0.4
```

No remote write was attempted. The tag is lightweight, so no separate peeled
tag line was returned.

## Canonical-byte checkout observation

The supplied census worktree and the committed Git blobs use LF canonical JSON
bytes and reproduce the declared hashes. A fresh Windows review worktree under
the machine-wide `core.autocrlf=true` setting checked the same blobs out with
CRLF and therefore produced different filesystem hashes:

| File | Canonical/Git blob SHA-256 | CRLF checkout SHA-256 |
| --- | --- | --- |
| owner response payload | `e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549` | `a1fbdb19c7831ff9a221b26b2a66472a4f8ea7a03ea6bd9ae48817f98d9bc517` |
| unsigned census draft | `86d970422a6f75dda61b1225e94cf696f1c26f65eb3e56c4367749626e553f5e` | `b90b788bf5e5e45fc033a0be7e4e82cca55f01ea982dce3c7bfa310b43b7d46f` |

This does not invalidate the candidate: both committed blobs and the exact
supplied worktree are correct. It does require the signing sequence to reject
any checkout whose byte hash differs from the frozen digest. The current
execution status already makes this pre-sign hash verification mandatory.

## Scope audit

At final review time, the supplied census worktree, the r2 design worktree, the
r2 review-closeout worktree, and the isolated independent-review worktree were
all clean. The census delta contains no `src`, `Cargo.toml`, or `Cargo.lock`
change. No database, Core runtime, Desktop runtime, Exchange runtime, release
branch, tag, or remote was modified by this review.
