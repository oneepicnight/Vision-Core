# Vision Lineage Independent Review Plan

Purpose: require a second reviewer to challenge, not merely confirm, the v1.5
conclusion. No reviewer action may modify production code or an original
database.

## Conclusions to challenge

The reviewer must attempt to falsify each claim independently:

1. The 37,015-block database is an obsolete pre-rebuild Vision Node test
   network.
2. The `e5bddd...` checkpoint is a synthetic Constellation testnet prefix.
3. Complete stored records differ at height 0; block-hash ancestry differs at
   height 1.
4. No approved post-genesis production Vision-Core lineage is established by
   available evidence.
5. Modern authority should be the rebuilt Vision-Core genesis/network identity,
   not either old test chain.
6. A pre-launch strict-height epoch would not invalidate legitimate modern
   production history.

The reviewer should report disagreement even if it delays Exchange.

## Reviewer independence

Use:

- a separate machine or clean VM where possible;
- a fresh clone at exact commits/tags;
- independently copied database evidence;
- an independently written parser or the original Vision Node/Core types;
- no mutable files from the first investigator except hashed evidence inputs;
- no private keys or wallet secrets; and
- no network publication, mining, or production peer contact.

The first investigator's `vision-lineage-dump` may be used only after one major
result is reproduced without it.

## Evidence intake

Before opening a database:

1. verify the manifest paths, sizes, and SHA-256 hashes;
2. record OS, architecture, toolchain, sled version, timezone, and commands;
3. make a new copy and verify the copy's pre-open hash;
4. preserve original filesystem timestamps and access controls;
5. confirm no Vision/vision-core process is running; and
6. record that sled may alter the copy's physical file after opening.

Reject or quarantine any evidence whose original hash does not match.

## Challenge track A — early blocks

Independently extract blocks 0–10 from both old databases and compare:

- exact stored bytes and SHA-256;
- asserted block hash and recomputed hash where defined;
- parent hash, number, timestamp, difficulty, nonce, miner, roots, base fee,
  weight, transaction count, transaction bytes, and transaction identifiers;
- canonical cumulative work under the exact historical rule; and
- database key versus header number.

Required falsification tests:

- prove or disprove that serialized block 0 is identical;
- prove or disprove that height 1 is the first hash-ancestry split;
- recompute at least one synthetic-prefix transaction identifier;
- test whether each supplied checkpoint `pow_hash` is derivable under normal
  v3 admission or merely injected; and
- check whether a schema difference is being mistaken for absence of a field.

## Challenge track B — checkpoint Git history

Run `git log -S` and `git log -G` across all refs, tags, and renamed paths.
Identify:

- first introducing commit, author, date, message, and parent;
- all modifications or reverts;
- every constant with the same value;
- testnet/mainnet/development labels in adjacent docs/config/logs;
- the builder and persistence call used for heights 0–9; and
- whether any release artifact differs from source at the same tag.

Search archived binaries for the hash and bootstrap diagnostic strings. Do not
use a folder name or tag age as authority proof.

## Challenge track C — 37,015-block old test lineage

On a copy, verify every canonical record:

- numeric key continuity;
- header/key agreement;
- parent linkage to exact genesis;
- sequential height;
- block hash and PoW under exact v1.0.4 semantics;
- difficulty target;
- transaction/root consistency;
- state/reward replay to the extent historical tooling supports it;
- cumulative work; and
- timestamp rules, specifically the four backward timestamp transitions.

Explain any block the original Vision Node accepts only because startup trusts
stored state instead of replaying admission. “The old node opens the database”
is not automatically equivalent to full consensus revalidation.

## Challenge track D — operator testimony and provenance

Interview the owner/operator separately. Ask for:

- purpose and dates of both old networks;
- whether either was announced to users as production;
- machines/operators that participated;
- why the v1.0.4→v1.0.5 backup was retained;
- whether balances had economic or only test significance;
- when the Vision-Core rebuild became the intended protocol; and
- whether any Core chain was ever declared persistent production history.

Seek independent corroboration in release announcements, screenshots, logs,
peer records, mining records, and wallet history. Redact secrets. Treat memory
as testimony, not a cryptographic fact.

The authority conclusion must be reopened if credible evidence shows users
were promised durable production ownership on either old chain.

## Challenge track E — Vision-Core deployment census

Inventory every known Core operator and machine. For each retained database,
record:

- exact Core commit/binary hash;
- network/protocol/genesis identity;
- purpose: unit/integration, qualification, soak, WAN dry run, alpha, or
  production;
- canonical tip hash and parent walk;
- whether it ever communicated over WAN;
- whether users relied on balances/transactions; and
- whether an explicit governance decision made it persistent.

A public IP, the string `mainnet`, or height 3,055 does not by itself make a
dry-run chain authoritative.

## Challenge track F — strict-height compatibility

Using the recommended authoritative identity:

1. identify every approved historical post-genesis block, if any;
2. check every edge against `checked_add(parent.number, 1)`;
3. distinguish test chains from production history;
4. reproduce `[0,2]`, `[0,1,1]`, and `[0,100,1]` against unmodified current
   consensus fixtures;
5. test direct extension, side chain, higher-work reorg, storage, restart,
   bootstrap, and mining paths; and
6. verify the proposed activation predicate cannot be selected by a candidate's
   own number.

If any approved production block exists, the pre-launch conclusion is invalid
and checkpoint-based analysis must be repeated from that exact lineage.

## Required reviewer outputs

The second reviewer must provide:

- signed or hashed evidence manifest;
- exact commands and tool commits;
- independent 0–10 comparison;
- full-chain validation summary and first failure, if any;
- Git checkpoint provenance;
- Core deployment census;
- authority decision with confidence;
- dissenting interpretations;
- activation recommendation; and
- explicit statements that consensus implementation and production Exchange
  remain unauthorized.

## Acceptance criteria

Independent review passes only if:

- original evidence hashes match;
- the first divergence is independently reproduced;
- checkpoint synthesis is reproduced from source or rejected with stronger
  evidence;
- the old test-network classification is corroborated beyond folder names;
- no candidate chain is selected merely for length or code age;
- all known Core deployments are classified;
- strict-height compatibility is evaluated against the chosen authority; and
- unresolved contradictions are reported rather than averaged away.

Any unresolved evidence of user reliance, production declaration, or a current
Core canonical chain changes the authority outcome to **NO DECISION** until
resolved.
