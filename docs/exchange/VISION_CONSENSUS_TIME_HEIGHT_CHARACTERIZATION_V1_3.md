# Vision Exchange v1.3 — Consensus Time/Height Characterization

- Status: completed investigation; no implementation authority
- Date: 2026-08-14, America/New_York
- Finding: **Outcome C — arbitrary nonzero child heights can become canonical**
- Issue: `VIS-HEIGHT-01`
- Production decision: **NO-GO** for height-dependent assets and Exchange code

## Executive result

Vision consensus does not currently enforce:

```text
child.header.number == parent.header.number + 1
```

A block producer that satisfies the other ordinary block rules can choose a
nonzero asserted height unrelated to its parent's height. Such a block can
extend the current canonical tip directly. A malformed-height side branch can
also become canonical when it has strictly more cumulative work.

This is not merely an accepted-or-stored edge case. Controlled tests reproduced
canonical sequences equivalent to `[0, 2]`, `[0, 1, 1]`, and `[0, 100, 1]`.
The result was independently reproduced against both the Desktop release
baseline and current `origin/main`.

The answer to `VIS-HEIGHT-01` is therefore:

> Current Vision consensus treats the header number as a producer-asserted
> value, subject to genesis special handling and internal self-consistency, but
> not parent-relative continuity. A valid-PoW block producer can influence the
> canonical height trusted by future height-locked assets.

No Core rule was changed. All temporary characterization probes were removed.

## Baselines and isolation

| Purpose | Worktree | Git state tested |
| --- | --- | --- |
| Current Desktop/Core release baseline | `C:\Vision\Vision-Core-height-characterization` | branch `investigate/vis-height-01`, commit `6a065df8206b50874029a27ee2b54dffae5e3cdd` |
| Current development baseline | `C:\Vision\Vision-Core-height-characterization-main` | detached commit `890c98a02c7147e166805fe52002d22d1fcd81f9` (`origin/main`) |
| Exchange documentation | `C:\Vision\Vision-Exchange-v1-design` | branch `design/vision-exchange-v1` |

The release Core and Desktop worktrees were not used for experiments and were
not edited. The probes existed only as temporary unit tests in the isolated
worktrees. They created temporary sled databases and no public-network traffic.

## End-to-end block path

### Local mining

The ordinary local job builder derives its candidate number as
`tip.header.number + 1`. The mining manager then submits the finished block to
the same consensus entry point, `apply_block`, used elsewhere.

This is a construction convention, not a consensus invariant. A modified local
producer can submit a differently numbered block if all remaining rules pass.

### Remote receive, synchronization, bootstrap, and orphan promotion

Remote synchronization decodes blocks and calls `apply_block` with the source
peer. Runtime block handling, bootstrap replay, and orphan promotion also enter
`apply_block`. No caller establishes a durable parent-height invariant before
that call, and `apply_block` does not establish one.

The source-peer parameter affects diagnostics and orphan attribution, not the
validity rule. Consequently, local and remote blocks receive the same missing
height-continuity check.

## What consensus currently enforces

| Property | Current rule | Height consequence |
| --- | --- | --- |
| Genesis | `header.number == 0` must hash to the configured genesis and genesis must not already be applied | A non-genesis child asserted as zero is rejected as a genesis mismatch |
| Parent relationship | Parent hash must identify a canonical or stored side block; reorg replay checks hash ancestry | Parent existence is enforced, but the child's number need not relate to the parent's number |
| Timestamp | Child timestamp must be strictly greater than the parent's and no more than the configured future allowance | Time monotonicity does not imply height monotonicity |
| Difficulty | Candidate difficulty must equal the value calculated from the parent ancestry and candidate timestamp, and meet the floor | Correct difficulty does not bind the asserted number to chain position |
| VisionX proof of work | PoW is revalidated; the candidate's asserted number selects the VisionX epoch | A producer must do valid work, but may select a different epoch by selecting a different asserted number |
| Coinbase | Coinbase arguments must encode the same number as the header | This proves internal self-consistency only, not `parent + 1` |
| State root | Transactions and reward are replayed; the reward function receives the asserted number | A producer can construct the matching state root for a malformed number where the arithmetic completes |
| Cumulative work | `candidate_work = parent_work + candidate.difficulty` | Height is not an input to fork-choice weight |
| Canonical extension | A valid block whose parent hash is the current tip is persisted and pushed canonical | Direct canonicalization does not compare parent and child numbers |
| Competing children | Equal-work side branch remains side-chain; first-seen canonical tip wins | A malformed competing child is stored and remains eligible |
| Reorganization | A strictly higher-work side branch is replayed by parent hashes and may replace canonical state at any depth | Reorg replay validates ancestry/state, but not number continuity |

## Adversarial characterization matrix

The probes generated internally consistent blocks with the expected parent,
timestamp, difficulty, PoW, coinbase number, reward, and state root. Only the
parent-relative number was adversarial.

| Parent | Candidate | Accepted? | Stored? | Can become canonical? | Observed consequence |
| ---: | ---: | --- | --- | --- | --- |
| 100 | 101 | Yes | Yes | Yes | Ordinary intended sequence |
| 0 | 2 | Yes | Yes | **Yes, direct extension** | Canonical vector `[0, 2]`; height index 1 is absent |
| 1 | 1 | Yes | Yes | **Yes, direct extension** | Canonical vector `[0, 1, 1]`; index 1 is overwritten |
| 100 | 1 | Yes | Yes | **Yes, including by reorg** | Higher-work malformed branch produced `[0, 100, 1]` |
| nonzero parent | 0 | No | No | No | Rejected by the genesis special case |
| 0 | `u64::MAX` | Build-dependent path | In optimized build, yes | **Yes in optimized build** | Debug arithmetic panics in reward calculation; optimized probe canonicalized the block |

### Release-baseline probe results

The following controlled cases passed as characterization assertions:

- skipped height canonicalizes and makes restart report a missing height index;
- repeated height canonicalizes, overwrites the index, and breaks hash lookup;
- malformed-height side branch reorganizes canonical state;
- height-zero child is rejected as genesis; and
- `u64::MAX` reaches the reward-shift panic in debug and canonicalizes under the
  optimized arithmetic behavior when given the matching state root.

### Current `origin/main` reproduction

The current development commit reproduced both direct malformed canonical
extension and malformed-height reorganization. It also exposed a follow-on
panic: after `[0, 2]`, resolving the asserted-height-2 canonical parent indexes
past the two-element canonical vector.

Focused existing tests for timestamp monotonicity, future timestamp rejection,
difficulty rejection, cumulative work, orphan storage, equal-work tie behavior,
higher-work reorg, deep reorg, and locally mined submission all passed. This
confirms that the result is specifically compatible with the surrounding rules
rather than bypassing them.

## Accepted, stored, and canonical are distinct

An unknown-parent block is stored as an orphan before full validation. A
known-parent malformed-height block that passes the remaining rules is fully
accepted. If it names the canonical tip as parent it becomes canonical
immediately. If it names another known parent it is stored as a side block and
can later become canonical through strictly greater cumulative work.

This meets Outcome C. Outcome A and Outcome B are ruled out by dynamic evidence.

## Persistence and recovery effects

Canonical persistence uses the asserted number in three places:

```text
height:{header.number} -> block hash
meta:tip_height        -> header.number
meta:tip_hash          -> block hash
```

Startup then iterates every integer from zero through `meta:tip_height`, loads
the corresponding index entry, and appends the referenced block. It does not
revalidate block-number continuity or parent linkage during this load.

Therefore:

- a forward skip leaves a missing index and can make restart fail;
- a repeated or backward number overwrites an existing height index and can
  reload a shortened, parent-disconnected canonical sequence;
- canonical hash lookup records `hash -> asserted number` but reads the vector
  at that numeric index, producing wrong-block results or out-of-range panics;
- `u64::MAX` can set optimized-build tip metadata to an impractical restart
  range; and
- API height, synchronization decisions, snapshot scheduling, reward/halving,
  VisionX epoch selection, and any future timelock inherit the asserted value.

## Historical and activation compatibility

The acceptance path has lacked a parent-height continuity rule since the
earliest `src/chain/accept.rs` history visible here, commit
`032a0f2da4712b24226d561b6b9f6463c2935ce3` dated 2026-07-05. The omission is
present on the tested release baseline, current `origin/main`, and inspected
tagged descendants `vision-core-alpha-rc2`,
`vision-core-consensus-v1.0.3`, and `vision-core-consensus-v1.0.4`.

The only available local untracked chain database contains genesis at
`height:0`; it provides no evidence of a historical malformed canonical block.
It is not an authoritative scan of every deployed node or preserved chain.
Existing-network compatibility is therefore **unresolved**, not proven safe.

Adding `child == parent + 1` changes which blocks existing software considers
valid. If deployment has progressed beyond a disposable private chain, the
change is a consensus validity tightening and must not be shipped as an
ordinary Exchange patch. Before selecting an activation plan, independently:

1. inventory every supported network and immutable release artifact;
2. scan canonical history and retained side blocks by parent hash, not only by
   numeric height indexes;
3. identify the deployed node/version population and upgrade expectations;
4. decide whether legacy history remains valid before an activation boundary;
5. specify activation, downgrade, rollback, snapshot, database, and sync rules;
6. reproduce the proposed rule in a second implementation or review harness;
   and
7. conduct an independent consensus and security review.

## Exchange and consensus gates

| Workstream | Decision after v1.3 |
| --- | --- |
| Vision Exchange product thesis | **GO** |
| Exchange/order-network architecture research | **GO** |
| Reserved-buyer BTC research profile | **GO for research; unproven** |
| Native VIS lock/claim/refund specification | **GO for review** |
| Height-dependent VIS primitive implementation | **NO-GO** |
| Current Core height behavior for timelocks | **UNSAFE TO RELY ON** |
| Quiet Core fix on Exchange branch | **PROHIBITED** |
| Production Exchange or value movement | **NO-GO** |

`VIS-HEIGHT-01` is characterized but not cleared. The finding is now known:
Outcome C. Clearing the implementation gate requires a separately authorized,
reviewed, compatibility-safe consensus decision and upgrade—not merely this
investigation.

## Recommended next gate

Proceed with a consensus ADR and compatibility investigation only. Do not yet
select or implement a fix. The next decision must answer:

> Will Vision preserve the current producer-asserted height characteristic, or
> adopt parent-relative continuous height through an explicitly activated
> consensus upgrade after canonical-history and deployment compatibility are
> independently established?

Until that decision is accepted and implemented through the consensus release
process, no Vision asset should use block height as a security deadline.

## Source evidence map

Line numbers refer to `origin/main` commit
`890c98a02c7147e166805fe52002d22d1fcd81f9`:

- consensus entry: `src/chain/accept.rs:416`;
- parent membership and resolution: `src/chain/accept.rs:479` and `:501`;
- timestamp rules: `src/chain/accept.rs:505` and `:513`;
- difficulty and PoW: `src/chain/accept.rs:526` and `:543`;
- coinbase/header self-consistency: `src/chain/accept.rs:558`;
- canonical direct-extension and higher-work lanes:
  `src/chain/accept.rs:625` and `:664`;
- local construction and submission: `src/miner/job.rs:133` and
  `src/miner/manager.rs:138`;
- remote sync submission: `src/p2p/sync.rs:318`;
- orphan re-entry: `src/chain/orphan.rs:22`;
- persistence and restart iteration: `src/chain/storage.rs:26`, `:124`, and
  `:130`;
- declared-but-unenforced vector invariant and lookups:
  `src/chain/state.rs:20`, `:145`, and `:151`; and
- reorg branch construction/persistence: `src/chain/reorg.rs:237` and `:265`.
