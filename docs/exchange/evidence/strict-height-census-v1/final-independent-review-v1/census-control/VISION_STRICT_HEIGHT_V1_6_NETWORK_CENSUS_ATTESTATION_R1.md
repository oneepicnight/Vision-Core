# Vision-Core v1.6-r1 — Network and Database Census Attestation

- Status: mandatory owner/operator gate; unexecuted template
- Finding addressed: `SH16-005`
- First execution: before post-review owner acceptance
- Repeat execution: at frozen implementation/release candidate
- Runtime or database authority: none

The design premise that modern Vision-Core has no authoritative post-genesis
production history must be tested against people and systems outside the local
repository. This attestation makes that premise a falsifiable gate. An empty,
unsigned, partially answered, or memory-only census is a blocking result.

## Required census scope

The repository owner identifies every person known to have operated, mined,
tested, archived, distributed, or received Vision software or chain data. Each
identified operator must search, as applicable:

- active and retired nodes, VMs, containers, services, and scheduled jobs;
- fixed disks, removable media, backup systems, cloud volumes, and archives;
- Core, Vision Node, and Constellation data directories;
- bootstrap/checkpoint files, peers/seeds, logs, screenshots, release packages,
  binaries, repositories, branches, tags, and deployment notes; and
- public endpoints, DNS, firewall/NAT rules, monitoring, and mining records.

Secrets are never included. Private keys, seed phrases, credentials, and
unrelated personal data remain redacted at source.

## Canonical attestation record

The final artifact is canonical UTF-8 JSON using the canonicalization rules in
the r1 migration protocol. It contains:

```text
attestation_type = "vision-strict-network-census-v1"
census_id
opened_at_utc
closed_at_utc
design_commit
source_baseline_commit
protocol = 5
consensus_diagnostic_version = 4
ruleset_id = "vision-mainnet-consensus-v4-strict-height-v1"
repository_owner_key_id
operators[]
repositories[]
binaries[]
network_endpoints[]
databases[]
archives[]
unreachable_or_nonresponding_people[]
unknown_items[]
conclusion
limitations[]
prior_attestation_hash_or_null
signatures[]
```

Every item records custodian/operator, physical or logical location, discovery
method, last-known purpose, network identity if known, SHA-256 hash when safe
and available, classification, and evidence reference. A database record also
states implementation family, format/schema, genesis hash, tip hash, claimed
height, whether it has ever represented user value, and whether it was opened.

No database is opened merely to complete this census. Any later inspection is
a separately logged, copy-only forensic or migration action.

## Required operator response

Each identified operator returns and signs one of:

1. a complete inventory of found Vision materials;
2. a negative search attestation listing systems and media searched; or
3. an inability-to-search statement identifying the unavailable scope.

Silence is not a negative response. A person who cannot be reached is listed
under `unreachable_or_nonresponding_people`, and the owner explains whether
that gap prevents the production-history conclusion.

## Classification

Every found chain/database is classified as exactly one of:

- `FRESH_OR_EMPTY`;
- `MODERN_CORE_GENESIS_ONLY`;
- `MODERN_CORE_QUALIFICATION_OR_SOAK`;
- `OLD_VISION_NODE_TESTNET`;
- `CONSTELLATION_SYNTHETIC_TESTNET`;
- `MALFORMED_RESEARCH_FIXTURE`;
- `POSSIBLE_PRODUCTION_HISTORY`;
- `UNSUPPORTED_OR_UNKNOWN`.

`POSSIBLE_PRODUCTION_HISTORY`, `UNSUPPORTED_OR_UNKNOWN`, or any unexplained
non-genesis modern Core lineage blocks acceptance. It triggers evidence
preservation and a new authoritative-lineage investigation; it is never
silently reclassified to keep strict height on schedule.

## Signature threshold

The closed census requires:

- the repository owner/release-authority signature;
- a signature from every responding operator over their own response hash; and
- an independent reviewer signature confirming the manifest is complete with
  respect to the supplied operator list and limitations.

Signature input is:

```text
SHA256("VISION_STRICT_NETWORK_CENSUS_V1\x00" || canonical_json_without_signatures)
```

Keys are Ed25519 and identified in the record. Signature validity proves the
recorded statement, not that an operator found every lost copy; limitations
remain explicit.

## Pass/fail decision

The gate passes only when the repository owner and independent reviewer both
conclude that the searched evidence supports no authoritative post-genesis
modern Core production lineage, no unexplained material item remains, and all
known gaps are non-blocking with stated reasons.

The gate fails on any possible production history, unknown database identity,
unresolved operator gap material to network history, signature failure, or
artifact mismatch. Failure preserves **NO-GO** for implementation acceptance,
release, deployment, VIS timelocks, and Exchange production.

This template is deliberately not pre-signed or marked complete. Its existence
does not satisfy the census gate.
