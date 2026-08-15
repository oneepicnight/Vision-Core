# Vision-Core v1.6-r1 — Strict-Network Incident Response Runbook

- Status: corrected design for independent re-review; no deployment authority
- Closes: `SH16-003`
- Governing principle: after strict-network operation begins, halt or correct
  forward; never downgrade into the broad validator

## Authority model

The Vision repository owner is the default Incident Commander (IC). Before any
closed launch, the owner signs `STRICT_LAUNCH_MANIFEST.json`, which may delegate
IC authority to one named individual/public key and names every mandatory node
operator/public key. No unsigned or verbal delegation is valid.

The offline owner/release key and online operational IC key must be distinct
for launch. Owner-signed manifest amendment can revoke and replace an IC key.
The IC cannot replace itself or the owner key.

The launch manifest freezes:

- launch ID and state;
- IC and operator Ed25519 public keys;
- mandatory node IDs and roles;
- exact binary, source, configuration, genesis, protocol, ruleset, schema, and
  migration report hashes;
- authenticated primary and secondary communication channels;
- launch window; and
- owner signature.

The IC cannot change consensus, select a winning disputed chain, reset the
network, or authorize a new genesis. Those require a new owner-approved ADR and
release decision.

## Authenticated directives

Halt, evidence-freeze, recovery, cohort-amendment, and resume directives are
canonical JSON signed by the IC key over:

```text
SHA256("VISION-STRICT-INCIDENT-V1\0" || canonical_directive_bytes)
```

Each directive contains launch ID, monotonically increasing sequence, action,
reason code, affected node/network scope, evidence deadline, prior directive
hash, creation/expiry times, and IC public-key identity. Operators verify the
signature and sequence through two configured communication channels before
execution. Expired, replayed, skipped-sequence, or wrong-launch directives fail.

An operator may always perform an immediate local safety halt without a
directive. Resume always requires a valid IC directive.

If the IC key is suspected compromised, operators accept only local halt and
an owner-signed `REVOKE_IC`/replacement manifest amendment; no directive from
the suspect IC can resume or amend the cohort. If the owner/release key is
suspected compromised, the launch identity has no in-runbook recovery: all
nodes remain halted until a separately reviewed governance/key-recovery
decision establishes new authority. Availability never overrides this rule.

## Network state machine

Only these transitions are allowed:

```text
DESIGN
  -> STAGED
  -> PARTIAL_LAUNCH
  -> ACTIVE
  -> HALT_DECLARED
  -> EVIDENCE_FROZEN
  -> RECOVERY_CANDIDATE
  -> REQUALIFYING
  -> RESUME_AUTHORIZED
  -> ACTIVE

EVIDENCE_FROZEN -> RESET_OR_NEW_NETWORK_PENDING
```

There is no transition from a halted strict state to protocol 4.

### STAGED

All mandatory operators verify the launch manifest, binary/config hashes,
strict root, migration/restore reports, and protocol isolation. Mining and
transaction admission remain disabled.

### PARTIAL_LAUNCH

Nodes may establish protocol-5 diagnostic sessions, but mining, block relay,
transaction admission, and production readiness remain disabled. Every
mandatory node must report exact genesis-only tip, state root, ruleset, schema,
binary, and config through a signed readiness record.

ACTIVE requires all mandatory nodes, not a majority. A missing operator may be
removed only by an owner-signed cohort amendment before activation.

### ACTIVE

The IC issues `ACTIVATE` only after unanimous readiness and closed-topology
rehearsal evidence. Operators enable mining/relay in the declared sequence and
confirm the directive hash. The launch manifest and activation directive become
permanent evidence.

## Objective network-wide halt triggers

Any one trigger requires immediate local halt and an IC network-wide
`HALT_DECLARED` directive:

1. two strict nodes produce different accept/reject results for the same block;
2. strict nodes report different canonical tip/state/work after receiving the
   same available history outside an expected live propagation interval;
3. protocol-4/2 block data is exchanged after a connection was considered
   compatible;
4. a malformed-height block reaches side/canonical persistence or work;
5. restart/reindex changes tip, state root, cumulative work, or strict identity;
6. active-store signature/schema/ruleset integrity fails;
7. a non-manifest binary/config joins or mines;
8. downgrade residue is detected;
9. an authoritative pre-strict production history is discovered; or
10. release/migration signing keys are suspected compromised.

Availability loss by one node does not redefine consensus. It triggers local
recovery unless it prevents the remaining cohort from proving common state.

## Per-node halt sequence

Future strict tooling must expose local-only authenticated operations equivalent
to:

```text
vision-core-strict-admin halt --directive <signed-json>
vision-core-strict-admin evidence export --case <id>
vision-core-strict-admin status --machine
vision-core-strict-admin resume --directive <signed-json>
```

`halt` executes in this order:

1. set readiness false and reject new transaction/mutating API requests;
2. stop mining and invalidate outstanding jobs;
3. stop block relay, synchronization, and new P2P sessions;
4. flush and close the active store without changing canonical selection;
5. record last accepted tip, state root, cumulative work, peer/session summary,
   directive hash, and process/binary/config identities;
6. close existing P2P listeners/sessions; and
7. stop the process.

If graceful flush fails, terminate after preserving the error; never continue
mining or serving.

## Evidence freeze and custody

Each operator creates two verified offline copies of the stopped strict root,
plus logs, binary, config, launch/directive files, clock data, peer summaries,
and OS/process metadata. File manifests use relative path, size, and SHA-256.
The operator signs the manifest and sends only hashes/non-secret diagnostics to
the IC. Private keys and unrelated user secrets are excluded.

Missing nodes remain `UNKNOWN/UNSAFE`, not assumed healthy or halted. The IC
maintains a signed census table for every launch-manifest member.

## Recovery decision paths

### One lost or corrupt node database; remaining network agrees

The node remains offline. It may restore a signed strict backup and replay, or
fresh-sync from genesis using at least two agreeing strict peers. It must pass
full preflight/replay and match the cohort tip/state/work before rejoining.

### Migration interruption before ACTIVE

Discard the incomplete staging destination, preserve evidence, and restart with
a new migration ID. Source and sealed copy remain unchanged. No incident resume
is required because the store was never active.

### Strict-node disagreement after propagation

All nodes halt. No operator chooses a branch by vote, node count, advertised
work, or convenience. The review team identifies the first divergent block and
validator result. A corrected strict release must preserve the strict rule,
receive independent implementation review, and pass full qualification before
recovery can proceed.

### Protocol isolation failure

All strict nodes halt and preserve session/frame evidence. Keys/ports/seeds are
not changed to conceal the failure. Resume requires a corrected protocol-5
candidate and proof that both handshake directions reject every incompatible
peer before block exchange.

### Production history discovered after strict blocks exist

Halt. Do not merge, import, renumber, or select between histories operationally.
The owner must choose through a new public ADR among separately preserving the
histories, resetting the strict network, or launching a new genesis. The IC has
no unilateral authority.

### Network reset or new genesis

Requires a new owner-signed decision, independently reviewed migration/state
allocation, new network identity, new release, and explicit operator/user
communication. It is never an incident-command shortcut.

## Corrected-release qualification and distribution

A recovery candidate is accepted only when:

- its full commit/tree and binaries are immutable and signed;
- its source delta and incident fix are independently reviewed;
- all consensus, VisionX, persistence, restart, reorg, snapshot, P2P, and
  multi-node gates pass;
- it reproduces the incident fixture and fails safely;
- database compatibility/recovery is independently verified; and
- every operator verifies artifact/config hashes before installation.

No auto-update or unsigned binary is permitted.

## Resume criteria

The IC may issue `RESUME_AUTHORIZED` only after:

1. every mandatory node is accounted for or an owner-signed cohort amendment
   removes it;
2. every participating node runs the exact qualified binary/config/ruleset;
3. every database passes strict preflight and evidence custody is complete;
4. all nodes independently derive the same canonical tip hash, state root, and
   cumulative work from the same history;
5. protocol isolation tests pass in the recovery topology;
6. the complete four-node incident scenario is rehearsed from halt through
   restart and convergence; and
7. every operator signs a resume-readiness record referencing the recovery
   candidate and prior directive.

Resume requires unanimity of the signed launch cohort. This is an operational
safety gate, not a new consensus quorum rule.

## Mandatory rehearsal

Before launch, the four-node closed topology must execute:

- partial launch with one missing operator;
- immediate local safety halt;
- signed network-wide halt;
- strict-node accept/reject disagreement fixture;
- protocol isolation failure fixture;
- one lost database restored and fresh-synced;
- interrupted migration;
- evidence export and custody verification;
- corrected candidate distribution simulation; and
- unanimous resume and subsequent restart convergence.

No public network or value-bearing asset participates.

This runbook authorizes no admin interface, launch, deployment, or incident
action. Those require separately reviewed implementation and owner approval.
