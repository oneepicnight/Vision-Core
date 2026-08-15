# Vision Core v1.5 — Authoritative Lineage Forensic Report

Status: investigation complete; consensus implementation remains prohibited
Investigation date: 2026-08-14–15, America/New_York

## Executive decision

**Authority decision: OTHER — rebuilt Vision-Core genesis/network identity.**
**Confidence: HIGH.**

Modern Vision should not call either legacy database its authoritative chain:

- The 37,015-block database is an obsolete Vision Node test network used before
  the Vision-Core rebuild. This classification comes from the owner/operator
  who created and operated it and is consistent with its v1.0.4 backup and
  migration records.
- The `e5bddd...` block-9 checkpoint belongs to a different Constellation v3
  testnet. Its height-0–9 prefix was deliberately synthesized and directly
  persisted to quarantine incompatible test builds.
- Vision-Core is the rebuilt protocol implementation. Its retained databases
  are genesis-only repository/runtime data or explicitly named qualification,
  replay, soak, multi-node, adversarial, and WAN dry-run artifacts. No approved
  post-genesis production Vision-Core lineage was found.

The authoritative modern boundary is therefore the locked Vision-Core genesis
and protocol identity, not a post-genesis legacy tip. This is an identity
decision, not an authorization to launch a network or change consensus.

## Required gate summary

| Gate | Result |
| --- | --- |
| Old Vision Node 37,015-block archive | Structurally continuous obsolete test lineage |
| Constellation block-9 checkpoint | Synthetic obsolete testnet prefix |
| First complete-record divergence | Height 0 |
| First hash-ancestry divergence | Height 1 |
| Modern authoritative lineage | Rebuilt Vision-Core genesis/network identity |
| Vision-Core production post-genesis history | None established by available evidence |
| Legacy Vision Node database import into Core | UNKNOWN / NOT TESTED |
| Strict-height historical compatibility | **GO for compatibility only** |
| Consensus implementation | **NO-GO** |
| Vision Exchange production | **NO-GO FOR PRODUCTION** |

## Scope and safety

The investigation did not modify Vision-Core consensus, block validation,
checkpoints, a blockchain database, Vision Desktop, or Exchange runtime code.
It did not push, merge, tag, release, publish, or contact a live network.

The active research worktree was created from Vision-Core at
`c17c6678b1525f77a5db2e8bb64dcac0aae67eb0` on
`research/vision-core-lineage-v1-5`. Historical databases were copied before
opening. Forensic utilities were kept outside product repositories.

## Evidence classes

Conclusions use the requested classes:

- **PROVEN:** directly established by source, stored bytes, cryptographic
  hashes, Git history, or reproducible scan.
- **STRONGLY SUPPORTED:** multiple independent records agree, but an exhaustive
  external census was unavailable.
- **POSSIBLE:** consistent explanation without enough evidence to prefer it.
- **UNKNOWN:** evidence does not resolve the question.

Owner/operator statements are identified as testimony rather than silently
treated as machine-derived facts.

## Repository context

| Repository/worktree | Branch or state | Commit | Status during investigation |
| --- | --- | --- | --- |
| v1.5 Vision-Core research | `research/vision-core-lineage-v1-5` | `c17c6678b1525f77a5db2e8bb64dcac0aae67eb0` | clean before documentation; research docs only afterward |
| release Vision-Core | `desktop-private-api-bind` | `6a065df8206b50874029a27ee2b54dffae5e3cdd` | pre-existing `settings.rs`, `main.rs`, and `data/` changes; untouched |
| v1.4 Core research | `research/vision-core-height-v1-4` | `c17c6678b1525f77a5db2e8bb64dcac0aae67eb0` | clean and untouched |
| Vision Desktop | `feat/frozen-core-artifact-admission` | `a0a5c7f6cfc2caf7a58c7e81ca850323f5ca29ab` | clean and untouched |
| Vision Exchange design | `design/vision-exchange-v1` | `399716bdb24dc7e55aa75ba2006f74979b14c929` | clean and untouched |
| detached legacy source | detached `v1.0.4` | `bd373a0ea8bc6ff9bf54078f8325d811efa940ea` | read-only source reference |

The tagged rebuilt release `vision-core-consensus-v1.0.4` resolves to
`b874d73cbdf60657334b62c867ed7f18b80a186b`. The inspected promoted development
baseline was `890c98a02c7147e166805fe52002d22d1fcd81f9`.

## The old 37,015-block Vision Node test lineage

### Identity and provenance

Source database:

```text
C:\Vision\vision-node\vision node\backup_old_chain_20260126_195907\vision_data_7070
```

The database file is 40,370,176 bytes with SHA-256:

```text
EF8CA2DFA32AF53B364E8D7FAF3F5E6117ACBEA1785B146CA3358250590C437B
```

The directory name matches the timestamped backup destination produced by
`migrate-balances.ps1`. That script labels its source a v1.0.4 chain and its
destination a fresh v1.0.5 chain. `BALANCE_MIGRATION_GUIDE.md` describes a hard
reset that discards transaction history and migrates balances. The retained
snapshot identifies itself as `mainnet`, node version 104, but those labels are
self-asserted legacy metadata and do not override the owner's test-network
classification.

The copied migration JSON contains 279 public account entries and 1,182,080
LAND after decimal conversion, corroborating mining/state activity. It also
records `chain_height: 0`, which conflicts with the database tip and guide's
37,014 example. That field is reported as an exporter/provenance anomaly, not
used as authority evidence.

**PROVEN by owner/operator testimony (2026-08-14):** this was the old test
network used before Vision-Core was rebuilt. The operator also stated that the
original Vision Node can validate it. The investigation does not convert that
second statement into a Core-compatibility claim.

### Full structural result

| Check | Result |
| --- | --- |
| Stored canonical records | 37,015 |
| Stored range | 0–37,014 |
| Genesis identifier | `d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13` |
| Block 9 | `7b621572c2693fd77326134c396fc426fa00cc62b04f8abd3beaf052ad0e2a4e` |
| Tip | `0282ab8628fb41d40017734b5857673c62fc6f4b4b583330532bf091a3d5507b` |
| Missing numeric keys | 0 |
| Key/header-number mismatches | 0 |
| Parent-link mismatches | 0 |
| Parent-relative height mismatches | 0 |
| Total stored transactions | 0 |
| Distinct non-empty miner addresses | 281 |
| Historical cumulative-work calculation | `9312567020540468950454026893709677192` |

Four child timestamps move backward relative to the immediately preceding
block: 29,097 by 3 seconds; 29,168 by 10 seconds; 29,176 by 10 seconds; and
29,192 by 4 seconds. They do not break parent linkage or sequential height.
All four remain above the median of the preceding 11 timestamps, satisfying
both the historical route's `timestamp < median` rejection boundary and the
stricter `timestamp <= median` boundary implemented by the contemporaneous
consensus helper.

The exact scan is [preserved-old-vision-node-full-structural-scan.json](evidence/preserved-old-vision-node-full-structural-scan.json).

### PoW and transaction validation

The research verifier compiles the exact v1.0.4 `src/pow/visionx.rs`, recreates
the v1.0.4 `VPOW` message, epoch seed (`mainnet`, zero genesis seed), target,
and digest comparison, and runs against a verified database copy. Genesis is a
locked identity vector rather than a VisionX-mined block.

The complete replay checked all 37,014 non-genesis records. It found **zero
stored-hash mismatches and zero target failures** using the exact v1.0.4
parameter fingerprint
`v=1 dataset_mb=256 scratch_mb=32 mix_iters=65536 reads_per_iter=4 write_every=4 epoch_blocks=32`.
The replay completed in 1,260,404 milliseconds (approximately 21 minutes).

There are no stored user transactions to replay in this lineage; mining rewards
are reflected through changing state roots and miner fields. A complete
independent state-transition replay was not performed. Therefore structural and
PoW findings do not certify every historical state root or reward calculation.

## The Constellation v3 checkpoint lineage

The archived database contains 270 continuous records and block 9 equals:

```text
e5bddd1e4081d8021937c3bf04a3abb95d2e449770672e6c5c17235ee142a945
```

The checkpoint was introduced by commit
`e6f7227f6f2f6681c89d6054934e5d17590a5c48` on 2025-12-26 with commit message
“Crypto upgrade: ed25519-dalek 2.1, curve25519-dalek 4.1, API migrations
complete.” `git log -S` found no earlier or later value in the inspected
history. Source comments label the prefix as generated on 2025-12-09; the Git
commit is the first tracked introduction and was made on 2025-12-26.

The accompanying bootstrap documentation explicitly describes old testnet
nodes from different builds and a hardcoded ten-block prefix. The archived
`create_dead_bootstrap_block`/`bootstrap_with_embedded_prefix` implementation:

1. constructs heights 0–9 locally;
2. sets timestamp to `1700000000 + height × 60`;
3. sets difficulty 1 and nonce 0;
4. injects the supplied checkpoint hash;
5. uses zero state, transaction, and receipt roots;
6. adds a synthetic `BOOTSTRAP_DEAD` unspendable transaction; and
7. writes the record through `persist_block_only` instead of ordinary PoW
   admission.

**Cause: PROVEN — synthetic Constellation testnet bootstrap prefix.**

## Exact divergence

The databases reuse the asserted genesis hash, but their serialized height-0
records have different SHA-256 hashes:

- old Vision Node test lineage: `4687a5d6...3547c08`
- Constellation lineage: `97951bdf...96bcbc2`

Height 0 differs in timestamp, miner, base fee, and transaction content. The
child identifiers at height 1 are `0261af...` and `ad9345...`.

Therefore:

- **first complete-record divergence: height 0**;
- **first block-hash ancestry divergence: height 1**.

See [VISION_EARLY_CHAIN_COMPARISON.md](VISION_EARLY_CHAIN_COMPARISON.md) for
the complete 0–10 comparison and exact serialization evidence.

## Search of historical explanations

| Hypothesis | Classification | Finding |
| --- | --- | --- |
| Early/development/test chains | **PROVEN** | Both legacy lineages are test-network artifacts, by source and owner testimony respectively. |
| Production restart | **POSSIBLE historically, irrelevant to modern authority** | Reset/migration guides describe fresh chains, but no evidence makes either old test lineage modern Core production history. |
| Stale checkpoint | **PROVEN in later legacy context** | The synthetic test checkpoint persisted into tagged legacy source after its testnet purpose. |
| Incorrectly generated checkpoint | Rejected as explanation | It was intentionally generated for the synthetic prefix. |
| Historical production fork | Rejected by available evidence | No evidence of two legitimate production networks; both are test lineages. |
| Changed mining behavior | **PROVEN difference** | Old lineage has mined-looking nonces/miners; synthetic prefix fixes nonce zero and injects hashes. |
| Changed transaction ordering/content | **PROVEN difference** | Old blocks 0–10 have no txs; synthetic blocks 0–9 each contain one generated `BOOTSTRAP_DEAD` tx. No competing ordering of shared transactions exists. |
| Changed block serialization/schema | **PROVEN difference** | Exact height-0 bytes differ; Constellation records omit the later miner field and use different base-fee/tx content. |
| Changed reward/miner address | **PROVEN difference** | Old lineage records miners and state changes; the synthetic prefix has zero-emission unspendable bootstrap txs and no miner field. |
| Changed timestamp behavior | **PROVEN difference** | Synthetic timestamps use a fixed formula; old lineage records run-time timestamps and four small backward steps. |
| Changed PoW implementation/admission | **PROVEN for the prefix** | Synthetic hashes are supplied and persisted without normal PoW admission. The old lineage uses v1.0.4 VisionX-compatible records. |
| Database reset/bootstrap change | **PROVEN historical behavior** | Reset and migration guides plus the synthetic bootstrap implementation document multiple clean starts. |
| Genesis migration | **POSSIBLE in older experiments, not the immediate cause** | Some reset documentation names alternate identities, but these two records reuse the same textual hash while changing full genesis content. |
| Checkpoint copied from another network | **PROVEN in substance** | The value came from the Constellation testnet prefix, not the old 37,015-block test chain. |

## Vision-Core network identity

Vision-Core is a separate rebuilt implementation with protocol-4 networking,
its own block encoding and sled key scheme. Available records classify it as an
operational-hardening project rather than generally production-ready. Its first
WAN dry run used a public seed that reached height 3,055, but the run was
explicitly a dry-run gate and failed synchronization for a joining node. Many
larger local databases are named soak, replay, qualification, adversarial, or
multi-node runs.

Those runs prove substantial Core behavior. They do not establish a production
historical chain. The repository's ordinary `data/chain.db` and wallet
qualification databases located here are genesis-only.

The ordinary release worktree database was independently copied and scanned:
it contains one `height:` key, one `block:` key, tip height `0`, and the locked
genesis hash. See
[release-core-database-meta.json](evidence/release-core-database-meta.json).

**STRONGLY SUPPORTED:** no approved post-genesis production Vision-Core lineage
exists in the available local evidence. An external census of every machine or
operator was not performed, so the report does not claim metaphysical proof
that no unobserved Core node exists.

## Authority recommendation

**Network-identity classification: Outcome D.** The apparent conflict is
between two obsolete test networks, while modern authority belongs to the
separately rebuilt Vision-Core identity. It is neither one stale competitor
against one production chain (Outcome A) nor two legitimate production forks
(Outcome B).

### Which lineage should modern Vision call Vision?

**OTHER — the rebuilt Vision-Core genesis/network identity. Confidence: HIGH.**

Rationale:

1. The owner explicitly identifies the 37,015-block chain as an obsolete
   pre-rebuild test network.
2. Source proves the alternate checkpoint is another synthetic testnet.
3. Modern engineering and release records identify Vision-Core as the rebuilt
   authoritative protocol implementation.
4. No approved Core production history requires preservation.
5. Choosing either old tip would import test history and legacy encoding into a
   rebuild without evidence that users relied on it as modern production state.

This recommendation preserves historical truth by archiving both old networks
under their actual identities. It does not erase them or call their technical
history invalid; it declines to promote test history into modern authority.

## Strict-height compatibility

Question: would enforcing
`child.height == parent.height + 1` invalidate any legitimate historical
canonical block of the recommended authoritative modern lineage?

**NO. Compatibility result: GO.**

No approved post-genesis production Vision-Core block was identified. The rule
can therefore be defined as part of a new reviewed protocol epoch before the
first authoritative value-bearing chain is launched. Existing Core test chains
are disposable evidence and must not silently become activation anchors.

The obsolete 37,015-block test lineage also has zero sequential-height
violations, but that fact is no longer the basis for modern compatibility.

## Activation and database consequences

The cleanest technically reviewable architecture is a new Vision-Core protocol
epoch bound to:

- exact genesis hash and economics/PoW identity;
- an explicit consensus/protocol version independent of block height;
- strict parent-relative height from the first non-genesis block;
- fail-closed database/network identity; and
- a pre-launch reindex/validation rule for any retained Core test database.

Activation must never use `candidate.height >= H`; that is circular because the
candidate controls the field whose trust is being introduced. If a real Core
chain is intentionally retained before activation, the alternative is exact
checkpoint-hash ancestry plus checkpoint finality and a new protocol epoch.
No checkpoint is selected here.

Details are in:

- [VISION_STRICT_HEIGHT_ACTIVATION_OPTIONS.md](VISION_STRICT_HEIGHT_ACTIVATION_OPTIONS.md)
- [VISION_HEIGHT_DATABASE_MIGRATION_ANALYSIS.md](VISION_HEIGHT_DATABASE_MIGRATION_ANALYSIS.md)

## Unresolved questions and limitations

- Vision-Core import/reproduction of the old Vision Node database is
  **UNKNOWN / NOT TESTED** and is outside this investigation's authorization.
- Full legacy reward/state-root replay was not independently reproduced.
- No census of remote or offline Core machines was available.
- Owner approval is still required for network epoch, activation, database
  policy, launch procedure, and any balance/state migration.
- The height rule fixes height integrity; it does not by itself make block
  height equivalent to elapsed wall-clock time for Exchange timelocks.

## Final gate statement

**Historical authority:** old test-network ambiguity resolved.
**Strict-height compatibility:** GO.
**Consensus implementation:** NO-GO pending separate authorization and independent review.
**Vision Exchange:** NO-GO FOR PRODUCTION until consensus and cross-chain atomicity gates are cleared.
