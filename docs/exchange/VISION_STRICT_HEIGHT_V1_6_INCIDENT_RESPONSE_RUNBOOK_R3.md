# Vision-Core v1.6-r3 — Strict-Network Incident Response Runbook

- Status: revised after r3 independent **REVISE AND RE-REVIEW**; no deployment
  authority
- Closes: `SH16-003`
- Also addresses: `SH16-R1-011`
- Corrects: `SH16-R2-013`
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
- startup evidence policy ID, canonical evidence root and final handle/volume
  identity, launch/node/store bindings, minimum pre-copy free bytes, minimum
  post-copy reserve bytes, maximum retained attempt count/allocated bytes,
  allocation unit and reviewed allocation-accounting adapter, evidence-metadata
  and filesystem-overhead budgets, reviewed rename/directory-durability adapter,
  and retention/supersession authority;
- authenticated primary and secondary communication channels;
- launch window; and
- owner signature.

The startup evidence fields must satisfy the canonical/distinct path,
non-aliasing/non-nesting, separate-volume, capacity, attempt-state,
interruption, and retention rules in
`VISION_STRICT_HEIGHT_V1_6_DOWNGRADE_PREVENTION_R3.md`. An unsigned local path
or capacity override is invalid. Changing any frozen evidence field requires an
owner-signed manifest amendment before `STAGED`; it cannot rescue an in-progress
or failed startup-copy attempt.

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
hash, creation/expiry times, and IC public-key identity. Expired, replayed,
skipped-sequence, or wrong-launch directives fail.

The signed bytes, not the transport, carry authority. Delivery thresholds are:

- a valid `HALT_DECLARED` or `EVIDENCE_FREEZE` directive received through
  either one of the two manifest-configured authenticated channels is
  sufficient for immediate safety action;
- `ACTIVATE`, `RECOVERY_CANDIDATE`, `RETURN_TO_STAGED`,
  `RESUME_AUTHORIZED`, cohort amendment, or any action that enables service or
  changes recovery direction requires the identical directive hash to arrive
  through both configured channels; and
- conflicting hashes, a missing second confirmation for an enable/recovery
  directive, or channel identity failure keeps nodes halted and triggers key/
  channel investigation.

Operators record receipt channel, time, directive hash, and verification
result. A later second copy of a halt directive must match the first; mismatch
is a new halt trigger. The launch manifest must configure two independent
channels before `STAGED`.

The first post-evidence direction directive (`RECOVERY_CANDIDATE` or
`LAUNCH_ABORTED`) requires both the IC signature and an owner/release-key
countersignature over the same domain-separated directive digest above. The
canonical directive contains both key IDs but excludes signature bytes from the
digest. `RESET_OR_NEW_NETWORK_PENDING` additionally requires the separate
governance decision defined below. A halt or evidence-freeze directive never
waits for the owner countersignature.

An operator may always perform an immediate local safety halt without a
directive. Resume always requires a valid IC directive.

If the IC key is suspected compromised, operators accept only local halt and
an owner-signed `REVOKE_IC`/replacement manifest amendment; no directive from
the suspect IC can resume or amend the cohort. If the owner/release key is
suspected compromised, the launch identity has no in-runbook recovery: all
nodes remain halted until a separately reviewed governance/key-recovery
decision establishes new authority. Availability never overrides this rule.

## Network state machine

Only these network-level transitions are allowed:

```text
DESIGN -> STAGED
STAGED -> PARTIAL_LAUNCH
PARTIAL_LAUNCH -> ACTIVE

STAGED -> HALT_DECLARED
PARTIAL_LAUNCH -> HALT_DECLARED
ACTIVE -> HALT_DECLARED

HALT_DECLARED -> EVIDENCE_FROZEN
EVIDENCE_FROZEN -> RECOVERY_CANDIDATE
EVIDENCE_FROZEN -> LAUNCH_ABORTED              [pre-active origin only]
EVIDENCE_FROZEN -> RESET_OR_NEW_NETWORK_PENDING
RECOVERY_CANDIDATE -> REQUALIFYING
REQUALIFYING -> STAGED                          [pre-active origin only]
REQUALIFYING -> RESUME_AUTHORIZED               [ACTIVE origin only]
RESUME_AUTHORIZED -> ACTIVE
```

`HALT_DECLARED` records immutable `origin_state` (`STAGED`, `PARTIAL_LAUNCH`,
or `ACTIVE`) and `recovery_target = UNDECIDED`. `EVIDENCE_FREEZE` repeats both.
Only after evidence is frozen may the first direction directive bind
`recovery_target` to `STAGED`, `ACTIVE`, `LAUNCH_ABORTED`, or
`RESET_OR_NEW_NETWORK_PENDING`. Every later directive repeats the bound origin
and target and continues the same launch-ID sequence and prior-hash chain. A
premature, changed, or mismatched origin/target is invalid.

For a pre-active origin, recovery always returns to `STAGED`; all readiness and
partial-launch work is repeated. It never uses `RESUME_AUTHORIZED`. For an
`ACTIVE` origin, recovery cannot return to `STAGED`; it must pass through
`RESUME_AUTHORIZED`. `LAUNCH_ABORTED` is terminal for that launch ID. A later
attempt starts a new `DESIGN` instance with a new owner-signed launch manifest,
new launch ID, and a new directive chain rooted at sequence zero.

An immediate local operator halt is a per-node safety condition, not an
unrecorded network-state transition. The operator signs a `LOCAL_HALT_RECORD`
containing the observed network state and trigger, performs the halt sequence,
and requests `HALT_DECLARED`. If the IC or both channels are unavailable, the
node remains locally halted indefinitely; nobody may infer authorization to
resume.

There is no transition from any halted strict state to protocol 4.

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

### Pre-active halt, abort, and recovery

The same objective triggers and halt sequence apply in `STAGED` and
`PARTIAL_LAUNCH`. Because production service is disabled, the evidence set may
record a genesis-only chain and no admitted transactions, but it still includes
every manifest, readiness record, diagnostic frame, store identity, process,
directive, and local-halt record.

After `EVIDENCE_FROZEN`, the owner and IC must choose exactly one signed target:

- `LAUNCH_ABORTED`: retain evidence and terminate that launch ID; or
- `RECOVERY_CANDIDATE`: correct the defect, enter `REQUALIFYING`, and issue a
  two-channel-confirmed `RETURN_TO_STAGED` only after all invalidated gates and
  operator attestations pass.

Returning to `STAGED` resets all per-launch readiness acknowledgements and
requires the missing-node, local-halt, signed-halt, evidence-freeze, recovery,
and partial-launch rehearsal to run again. The directive sequence never resets
within the same launch ID.

## Objective network-wide halt triggers

In `STAGED`, `PARTIAL_LAUNCH`, or `ACTIVE`, any one trigger requires immediate
local halt and an IC network-wide `HALT_DECLARED` directive:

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
10. incident, owner, operator, release, or migration signing keys are suspected compromised.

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
safety gate, not a new consensus quorum rule. These criteria apply only when
the recorded incident origin is `ACTIVE`.

For a `STAGED` or `PARTIAL_LAUNCH` origin, the same evidence, artifact,
database, protocol, rehearsal, and unanimous-operator requirements authorize
`RETURN_TO_STAGED`, not `RESUME_AUTHORIZED`. The launch must then repeat
`STAGED -> PARTIAL_LAUNCH -> ACTIVE` under the continuing directive chain.

## Mandatory rehearsal

Before launch, the four-node closed topology must execute:

- partial launch with one missing operator;
- immediate local safety halt while the network record remains
  `PARTIAL_LAUNCH`;
- signed `PARTIAL_LAUNCH -> HALT_DECLARED -> EVIDENCE_FROZEN`;
- both `EVIDENCE_FROZEN -> LAUNCH_ABORTED` and the separately reset rehearsal
  of `EVIDENCE_FROZEN -> RECOVERY_CANDIDATE -> REQUALIFYING -> STAGED`;
- strict-node accept/reject disagreement fixture;
- protocol isolation failure fixture;
- one lost database restored and fresh-synced;
- interrupted migration;
- evidence export and custody verification;
- corrected candidate distribution simulation;
- repeated partial launch, activation, an `ACTIVE` halt/recovery, unanimous
  resume, and subsequent restart convergence;
- one-channel halt/evidence-freeze delivery; and
- two-channel matching recovery/return/activation/resume delivery plus
  conflicting/missing-channel rejection.

No public network or value-bearing asset participates.

This runbook authorizes no admin interface, launch, deployment, or incident
action. Those require separately reviewed implementation and owner approval.
