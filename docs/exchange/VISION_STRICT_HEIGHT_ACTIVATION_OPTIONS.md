# Vision Strict-Height Activation Options

Status: architecture analysis only; no activation is selected or implemented
Issue: `VIS-HEIGHT-01`

## Decision context

The modern authoritative identity is the rebuilt Vision-Core genesis/network,
not either old Vision Node test lineage. No approved post-genesis production
Core history was found. This makes a pre-launch consensus epoch the preferred
shape, but owner approval and independent review remain mandatory.

The required rule is:

```text
non_genesis_child.header.number == checked_add(parent.header.number, 1)
```

Overflow must reject. Wrapping or saturating arithmetic is not a consensus
definition.

## The circularity problem

The following activation predicate is invalid:

```text
if candidate.header.number >= H:
    enforce(candidate.header.number == parent.header.number + 1)
```

Before strict height exists, the candidate controls `candidate.header.number`.
An attacker can choose whether the new rule applies. A local “current height”
derived from corrupted height indexes has the same problem after restart.

Activation must be derived from trusted identity and verified ancestry, not the
field being repaired.

## Option 1 — Pre-launch protocol epoch from locked genesis (recommended)

Define a new reviewed Vision-Core consensus/network epoch before any
authoritative value-bearing post-genesis chain is launched:

```text
network identity = hash(
    exact genesis hash,
    economics identity,
    PoW/VisionX identity,
    canonical encoding version,
    strict-height epoch identifier
)

genesis.number = 0
first child parent_hash = exact genesis hash
first child number = 1
every later child number = checked_add(parent.number, 1)
```

Activation does not depend on candidate height. Every block after genesis is in
the strict epoch because the binary/network identity says so.

Required properties:

- exact protocol-version and chain-identity bump;
- old validators rejected before block exchange;
- all ingestion paths call the same parent-relative rule;
- local mining derives height from the selected parent;
- bootstrap, orphan promotion, side-chain storage, reorg, snapshot, restart,
  and file import cannot bypass validation;
- test databases are rejected or explicitly reindexed as test fixtures;
- no old Vision Node database is opened as a Core database.

Advantages: no historical production blocks to grandfather; no checkpoint
governance beyond genesis; easiest independent model.

Risk: this remains a consensus/network launch decision. The current Core
genesis hash alone is insufficient if old test networks reused that textual
identifier; the new epoch must bind the full modern identity.

## Option 2 — Exact checkpoint ancestry for a retained Core chain

Use only if the owner intentionally promotes an existing Core dry-run/test
chain into authoritative history after independent review.

Let `A` be an exact approved block hash whose ancestry to the locked Core
genesis has been independently replayed:

```text
legacy region: exact approved ancestry through A
first strict block: parent_hash == A
later strict block: parent is already marked as a strict descendant of A
strict rule: child.number == checked_add(parent.number, 1)
```

The node must prohibit any post-activation canonical chain that removes `A`.
Without checkpoint finality, a heavier fork can avoid the activation ancestor
and remain in the permissive epoch.

This option also requires a new network/protocol epoch. Handshake versioning
isolates peers but is not itself a block-validity predicate.

No candidate `A` is selected. In particular, the old Vision Node tip, the
Constellation checkpoint, the public-seed dry-run tip, and a soak-run tip are
not authorized anchors.

## Option 3 — New genesis/network

Create a genuinely new genesis and network identity with strict height from
its first child. This is technically clean but is a larger governance decision
than Option 1 if preserving the current Core genesis matters. Any balance or
state migration would be a separately specified, independently reviewed state
transition—not a database copy.

## Options rejected

| Signal | Decision | Reason |
| --- | --- | --- |
| Candidate height threshold | Reject | Circular; attacker selects rule set. |
| Local indexed height | Reject | Index may already be corrupted by malformed heights. |
| Timestamp or wall clock | Reject | Miner/clock influenced and fork-dependent. |
| Cumulative-work threshold alone | Reject as preferred design | Branches cross at different blocks; persistence/reconstruction is complex. |
| Handshake protocol only | Insufficient | Does not govern local mining, storage, snapshots, imports, or old databases. |
| Software version string | Reject | Packaging metadata is not verified chain ancestry. |
| Folder/database name | Reject | Operator-controlled label with no consensus meaning. |
| Old block-9 checkpoint | Reject | Synthetic Constellation testnet prefix. |
| Old 37,015-block tip | Reject | Obsolete pre-rebuild Vision Node test network. |

## Validation coverage required before implementation

Every approved design must test:

1. direct extension with repeated, skipped, backward, zero, and `u64::MAX`
   heights;
2. side branches and higher-work reorganizations containing the same cases;
3. competing children where one is malformed;
4. orphan-before-parent arrival;
5. local mining, remote block receipt, bootstrap, snapshot, file import, and
   restart paths;
6. exact activation ancestor present, missing, replaced, or on a side branch;
7. attempted reorganization across a finalized activation anchor;
8. mixed old/new peers and downgrade after activation;
9. database indexes inconsistent with verified ancestry;
10. `checked_add` overflow and malformed genesis/non-genesis number zero;
11. long-run multi-node convergence, restart, snapshot, and recovery; and
12. independent implementation or reviewer reproduction.

## Recommendation

**Recommend Option 1 for review:** a pre-launch Vision-Core protocol epoch bound
to the exact modern genesis/network identity, with strict height from the first
non-genesis authoritative block.

Do not select a height or historical checkpoint. First obtain owner approval,
freeze complete identity vectors, run the independent review plan, and define
database refusal/reindex behavior.

Consensus implementation remains **NO-GO**.
