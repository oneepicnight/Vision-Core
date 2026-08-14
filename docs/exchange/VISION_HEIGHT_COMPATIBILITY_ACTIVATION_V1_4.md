# Vision Exchange v1.4 — Core Height Compatibility and Activation

- Status: completed investigation; activation proposal remains unapproved
- Date: 2026-08-14, America/New_York
- Issue: `VIS-HEIGHT-01`
- Historical compatibility: **PASS for the located preserved 37,015-block legacy history**
- Network compatibility: **MIXED IMPLEMENTATIONS; DEPLOYED POPULATION UNPROVEN**
- Recommended activation shape: **checkpoint-anchored protocol epoch**
- Consensus implementation: **NO-GO pending owner decision and independent review**
- Height-dependent Exchange implementation: **NO-GO**

## Executive result

The located preserved Vision mainnet history is compatible with continuous
parent-relative height. A read-only scan of a copied database reconstructed the
canonical chain from its tip through parent hashes and found 37,015 blocks from
header number 0 through 37,014 with no skipped, repeated, backward, mismatched,
or disconnected height.

That is a major positive result: adopting
`child.number == parent.number + 1` would not invalidate that preserved chain.
It is not, by itself, permission to change consensus. Relevant Vision node
implementations accept different block sets, and no authoritative inventory of
currently deployed nodes or current network tips is available locally.

Activation must not depend on the candidate's untrusted number. The best
reviewable design found in v1.4 is a new protocol epoch activated by ancestry
from an exact, owner-approved checkpoint hash. The checkpoint—not an asserted
height—identifies the boundary. Every child and descendant after it must derive
its number from its verified parent. The same release must isolate validators
that still accept malformed height and must prevent a reorganization across the
checkpoint.

No activation checkpoint, protocol number, rollout date, or implementation is
authorized by this document.

## Scope and method

This work was deliberately limited to documentation and read-only research.
It did not modify Core, Desktop, Exchange runtime behavior, a release branch,
or any chain database.

The investigation used:

1. copied legacy sled databases, never the live originals;
2. a disposable scanner outside the repository;
3. parent-hash traversal from stored tip to genesis;
4. numeric-index and header-number cross-checks;
5. static inspection of tagged Vision Node and rebuilt Vision-Core sources;
6. string inspection of locally preserved candidate binaries; and
7. the v1.3 controlled consensus probes for rebuilt Core.

The historical scanner establishes structure and continuity. It does not claim
to be a second full implementation of every legacy PoW, transaction, reward,
or state rule. A release migration must perform full consensus replay or an
independently approved equivalent.

## Preserved-history compatibility

### Strongest preserved evidence located

The strongest local history evidence is the copied source database from:

```text
C:\Vision\vision-node\vision node\backup_old_chain_20260126_195907\vision_data_7070
```

The source database file was 40,370,176 bytes with SHA-256:

```text
EF8CA2DFA32AF53B364E8D7FAF3F5E6117ACBEA1785B146CA3358250590C437B
```

Its genesis equals the configured Vision genesis:

```text
d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13
```

### Scan result

| Check | Result |
| --- | --- |
| Canonical records | 37,015 |
| Stored range | 0 through 37,014 |
| Stored tip metadata | 37,014 |
| Contiguous `blk:<height>` keys | PASS |
| Header number equals key | PASS |
| Adjacent parent hash equals prior block hash | PASS |
| Adjacent child number equals parent number plus one | PASS |
| Tip-to-genesis parent-hash walk | 37,015 blocks; reached genesis |
| Parent-walk violations | 0 |

Selected checkpoint evidence:

| Number | Block hash |
| ---: | --- |
| 0 | `d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13` |
| 1 | `0261af95fe0da8300092ceeb4aa18e28c64dcdc98a596d9bbbed92240c1b2f3d` |
| 9 | `7b621572c2693fd77326134c396fc426fa00cc62b04f8abd3beaf052ad0e2a4e` |
| 348 | `019464bf9631b52b8e61d7adf11abe419b2e4edc4aaa887c3b0c4c632e2cb01c` |
| 20,856 | `018bb3c23bbe8d1e0e656a5562fac5d16f5c56c18eb19201d25f2c64d624ab82` |
| 28,703 | `799f9f8fb6e0b2b508677cc173ba734a6b607bd21d89e5306632f6702f4bf724` |
| 37,014 | `0282ab8628fb41d40017734b5857673c62fc6f4b4b583330532bf091a3d5507b` |

The colocated 22,431,627-byte imported snapshot identifies itself as network
`mainnet`, node version 104, height 37,012, and the same genesis. Its SHA-256 is
`6E9093766B48F5DC5636B7D9973AF455CF1074554B8F576AECA48BC564895AA3`.

There is an important lineage conflict. Tagged legacy `v1.0.4` and the current
legacy source snapshot bake a different height-9 bootstrap checkpoint:

```text
tagged/source checkpoint: e5bddd1e4081d8021937c3bf04a3abb95d2e449770672e6c5c17235ee142a945
preserved chain height 9:  7b621572c2693fd77326134c396fc426fa00cc62b04f8abd3beaf052ad0e2a4e
```

They share genesis but are different post-genesis lineages. The snapshot's
`node_version: 104` does not prove that the Git tag or locally preserved binary
created it. This prevents v1.4 from declaring either lineage authoritative.
The owner must reconcile release artifact, bootstrap checkpoint, and deployed
chain provenance before selecting any activation anchor.

An earlier v1.0.3 database contains 20,857 sequential blocks through 20,856.
Its selected hashes match the preserved chain exactly, establishing that it is
an earlier prefix rather than an unrelated sample.

A separate 349-block database is internally continuous but diverges at block 1
and is not treated as evidence for the preserved chain. A v1.0.4-labelled
database contains only genesis and stale or differently encoded height
metadata; it is unsuitable for activation evidence. Rebuilt Core databases
located during v1.3 contain only genesis.

### What this clears—and what it does not

This clears the narrow historical question for the located preserved chain:
there is no observed canonical block that would be rejected solely by a strict
parent-height rule.

It does not prove:

- that 37,014 is the current public-network tip;
- which same-genesis lineage is authoritative, given the tagged checkpoint
  mismatch;
- that every node database or retained side branch is clean;
- that the legacy history imports into rebuilt Core's different storage and
  block encoding;
- that every historical block passes a fresh full consensus replay; or
- that a stricter validator can safely coexist with old validators.

## Implementation compatibility

### Legacy Vision Node line

Tagged legacy releases `v1.0.0` through `v1.0.4.10` have mixed validation:

- their ordinary direct-tip acceptance path does not compare the candidate
  number to its parent's number;
- their reorganization path explicitly checks the fork sequence against
  `ancestor_height + 1 + branch_offset`; and
- their local producers construct sequential heights.

Therefore an otherwise valid malformed direct extension may be accepted by
those releases, while the equivalent malformed reorg branch is rejected.

The current untracked Vision Node source snapshot identifies itself as v1.0.6
and includes both an ingestion precondition and a defense-in-depth acceptance
check requiring `child == parent + 1`. Two locally preserved executables under
the `v1.0.5-fresh` and `v1.0.6-hotfix11-fresh` folders contain the strict-rule
diagnostic strings, but the files are byte-for-byte identical:

```text
SHA-256 11284BD336DCC58FC65D7E8F891727CBE2623C5564F89E1FB96082B3DB0F7B1D
```

Folder names therefore do not establish two independent releases. The source
snapshot has no Git provenance in the repository, and v1.4 did not dynamically
execute these binaries against adversarial blocks. Their exact deployment
status remains unproven.

Legacy protocol 2 also enforces an exact node-build string in the inspected
handshake, so differently labelled legacy releases are intended to partition.

### Rebuilt Vision-Core line

The tagged rebuilt releases and current development line behave as follows:

| Rebuilt tag | Peeled commit | Wire protocol | Parent-height rule |
| --- | --- | ---: | --- |
| `vision-core-consensus-v1.0.0` | `dbf45955b4087d6617d2f9c0ad589117ff92e71d` | 2 | absent |
| `vision-core-consensus-v1.0.1` | `7bf9843960ebd6e83d07e4a9eda62843739e74c5` | 2 | absent |
| `vision-core-consensus-v1.0.2` | `95ecd8c3822f9769eadf7954918113be9196cc23` | 2 | absent |
| `vision-core-consensus-v1.0.3` | `6a065df8206b50874029a27ee2b54dffae5e3cdd` | 4 | absent |
| `vision-core-consensus-v1.0.4` | `b874d73cbdf60657334b62c867ed7f18b80a186b` | 4 | absent |
| current `origin/main` | `890c98a02c7147e166805fe52002d22d1fcd81f9` | 4 | absent |

v1.3 dynamically proved on the v1.0.3 release baseline and current
`origin/main` that malformed direct extensions and higher-work reorg branches
can become canonical.

Current rebuilt Core rejects any peer whose wire protocol is not exactly 4.
Its P2P messages and handshake fields also differ from the legacy protocol-2
implementation. No legacy decoder or compatibility bridge was found. The
current rebuilt network should therefore not form an accepted P2P session with
legacy protocol-2 Vision Node software.

Protocol separation limits ordinary gossip exposure; it is not a consensus
activation rule. Blocks also enter through local mining, bootstrap, storage,
and other non-session paths. An old node may continue a conflicting chain, and
an out-of-band block still requires deterministic validity rules.

## Activation candidates

| Candidate | Circular? | Reorg behavior | Assessment |
| --- | --- | --- | --- |
| Candidate says `number >= H` | **Yes** | Producer can select the rule set | Reject |
| Candidate timestamp or local wall clock | Not height-circular, but miner/clock influenced | Boundary can differ across forks or nodes | Reject |
| Handshake protocol version only | No | Does not bind stored, local, or imported blocks | Necessary isolation, insufficient activation |
| Header/block version | No usable field exists today | Current `BLOCK_VERSION` is a local hashing constant; changing it alters historical hashes | Not a drop-in boundary |
| Canonical vector position | Locally derived | Can disagree during reorg or corrupted restart | Reject as wire consensus predicate |
| Parent cumulative-work threshold | Not height-circular if reconstructed exactly | Different branches cross at different blocks; current persistence complicates proof | Researchable, not preferred |
| Exact checkpoint ancestry | **No** | Deterministic if reorg across checkpoint is prohibited | Recommended for review |
| New genesis/network | No | Clean break with no legacy ambiguity | Safest clean-room option; abandons direct continuity |

## Recommended review profile: checkpoint-anchored protocol epoch

This is a proposal, not an accepted decision.

### Boundary definition

An owner-approved block hash `A` identifies the last legacy block. Activation
is determined from verified ancestry, never from the candidate's number:

```text
legacy block set: exact approved ancestors through A
first strict block: parent_hash == A
later strict block: parent is already a strict descendant of A
strict rule: child.number == checked_add(parent.number, 1)
```

`checked_add` must reject overflow; saturating or wrapping arithmetic is not a
consensus definition.

The release must bind `A`, its expected genesis ancestry, economics and PoW
identity, and the new validation epoch into immutable reviewed release data.
The hashes listed in this report are evidence candidates only. None is selected
as `A` because the authoritative current chain and deployed population have not
yet been established.

### Checkpoint and reorg rule

Once `A` is activated, a candidate canonical chain must contain `A` at the
approved ancestry position. Reorganizations may occur only among descendants
of `A`; a higher-work fork that excludes or rewrites `A` must be rejected.

Without this finality rule, an attacker could present a heavier legacy-valid
branch that avoids the activation ancestor and keeps producer-asserted height.
Checkpoint finality is itself a consensus and governance choice requiring owner
approval.

### Network epoch

The strict release should use a new, exact P2P protocol epoch and reject old
peers before exchanging chain data. A protocol bump prevents routine mixed-rule
gossip, but the checkpoint ancestry rule remains the authority for block
validity.

Cold start and bootstrap must prove the checkpoint ancestry before accepting a
post-activation tip. A configured peer, snapshot, file import, local miner, or
orphan promotion must not bypass the rule.

### Existing chain and new-chain variants

There are two legitimate deployment shapes:

1. **Preserve an authoritative existing chain.** Freeze and independently
   verify a current checkpoint, replay its ancestry, activate strict height on
   its first child, and exclude old validators.
2. **Start a new network identity.** Enforce strict height from the first child
   of the new genesis and migrate balances through a separately reviewed state
   transition. This is cleaner but is a materially larger owner decision.

The available evidence does not authorize choosing between them.

## Height semantics after activation

Even after strict activation, height measures canonical chain progression—not
wall-clock time. A timelock specification must still define:

- which activated-chain height is observed;
- confirmation and reorg margins;
- behavior during chain stalls;
- whether a reorg can move a transaction back across a deadline;
- the minimum activation maturity before time-locked assets are enabled; and
- refusal behavior when a node cannot prove checkpoint ancestry.

No VIS lock may rely on pre-activation producer-asserted height.

## Required owner decisions

1. Which chain and implementation line is authoritative for future Vision
   consensus, and how is the height-9 checkpoint mismatch resolved?
2. What is the independently observed current canonical tip and node-version
   population?
3. Will Vision adopt checkpoint finality, and which exact block becomes the
   activation anchor?
4. What new P2P/consensus identity distinguishes strict validators?
5. Are older validators required to halt, upgrade, or move to a legacy network?
6. What database schema, preflight, backup, rollback, and reindex procedure is
   approved?
7. What independent implementation or review reproduces history and activation
   behavior?
8. How long after activation must the chain mature before height timelocks may
   hold value?

## Gate result

| Workstream | v1.4 result |
| --- | --- |
| Vision Exchange product thesis | **GO** |
| Exchange architecture research | **GO** |
| Located preserved lineage vs strict height | **PASS; authority unresolved** |
| Implementation compatibility | **MIXED; rollout required** |
| Checkpoint-anchored activation design | **GO for owner and independent review** |
| Consensus implementation | **NO-GO** |
| Height-dependent VIS primitive | **NO-GO** |
| Production Exchange/value movement | **NO-GO** |

`VIS-HEIGHT-01` remains blocking. v1.4 removes historical-chain incompatibility
as the immediate blocker for the located preserved history, but activation,
deployment, migration, and independent review are still unresolved.

## Source evidence map

Line references for rebuilt Core use `origin/main` commit
`890c98a02c7147e166805fe52002d22d1fcd81f9`:

- exact protocol-4 handshake: `src/p2p/protocol.rs:161`;
- all P2P messages require a protocol bump when changed:
  `src/p2p/messages.rs:7`;
- acceptance entry and missing parent-height rule:
  `src/chain/accept.rs:416`;
- direct canonical extension: `src/chain/accept.rs:625`;
- persisted hash, height index, and tip metadata:
  `src/chain/storage.rs:18` and `:26`;
- startup's numeric-height iteration: `src/chain/storage.rs:117`;
- bootstrap block ingestion: `src/node/bootstrap.rs:275`;
- local mining submission: `src/miner/manager.rs:138`; and
- `BLOCK_VERSION` as a local header-hash constant rather than a serialized
  header field: `src/types/header.rs:1` and `:10`.

Legacy evidence:

- tags `v1.0.0` through `v1.0.4.10`: no direct acceptance check in
  `src/chain/accept.rs`, with fork-sequence checks in `src/p2p/reorg.rs`;
- current source snapshot strict precondition and acceptance check:
  `C:\Vision\vision-node\vision node\src\chain\accept.rs`; and
- current legacy protocol and exact build range:
  `C:\Vision\vision-node\vision node\src\vision_constants.rs` and
  `src\p2p\connection.rs`.

Related records:

- [v1.3 consensus characterization](VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md)
- [v1.4 migration and reindex specification](VISION_HEIGHT_MIGRATION_REINDEX_V1_4.md)
- [v1.4 adversarial test plan](VISION_HEIGHT_V1_4_ADVERSARIAL_TEST_PLAN.md)
- [ADR 0015](../DECISIONS/0015_vision_height_compatibility_activation.md)
