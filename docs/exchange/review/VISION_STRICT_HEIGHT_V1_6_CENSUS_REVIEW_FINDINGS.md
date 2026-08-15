# Vision-Core v1.6 Census Independent Review Findings

- Candidate: `acb6195bddf8703fb9c02fb225d894f77b7d09cc`
- Tree: `329502d9e4797e0c98aa871980361336453faa05`
- Review date: 2026-08-15
- Disposition: **APPROVE CENSUS FOR OWNER SIGNING**
- `SH16-005`: **OPEN — blocked by pending key registration and signatures**

## Findings ledger

| ID | Severity | Result | Finding | Required action | Blocks owner signing? | Blocks `SH16-005`? |
| --- | --- | --- | --- | --- | --- | --- |
| `CEN-001` | Critical gate | PASS | Candidate identity and scope match the handoff; the delta is documentation/evidence only and has no runtime or Cargo change. | Preserve commit/tree identity through the signing handoff. | No | No |
| `CEN-002` | High | PASS | The classified manifests preserve a one-to-one path mapping from the original discovery: 4,110/4,110 Core directories and 45/45 legacy files, with no duplicate or missing path. | Preserve both original and derivative manifests. | No | No |
| `CEN-003` | High | PASS | Counts reproduce: one modern genesis-only Core store, 4,109 Core qualification/test stores, 40 old Vision Node testnet files, five Constellation synthetic testnet files, 248 binaries, and zero strict stores. | Bind the final census to the verified hashes. | No | No |
| `CEN-004` | High | PASS | All 4,155 database rows state `opened_by_census=false` and `represented_user_value=false`; no owner-classified row remains `POSSIBLE_PRODUCTION_HISTORY` or `UNSUPPORTED_OR_UNKNOWN`. | Owner signature must bind the frozen response and no-value statement. | No | Yes, until signed |
| `CEN-005` | High | PASS | `repository-owner-primary` is a credible complete known operator/custodian roster relative to the supplied evidence: the owner identifies themself as sole operator, miner, tester, distributor/custodian, and archivist; no contrary person or separate host appears in the evidence. | Register the stable owner key ID and obtain the required signatures. | No | Yes, until signed |
| `CEN-006` | Medium | PASS | The historical WAN endpoint is accounted for by retained provenance on the same laptop; its hash reproduces. Independent read-only resolution confirms Vision-Node `HEAD`, `main`, and `v1.0.4` at `bd373a0ea8bc6ff9bf54078f8325d811efa940ea`. | Preserve the provenance hash and retrieved ref evidence. | No | No |
| `CEN-007` | Medium | ACCEPTED LIMITATION | The unmounted USB is described by the sole owner as a duplicate of legacy Vision Node test material, not modern Core lineage or user value. Given the complete known roster, the prior legacy forensics, and the signed-testimony requirement, mounting it is not necessary before owner signing. | Keep the limitation verbatim in the final census. If the device is later mounted or its described identity changes, preserve it and reopen the lineage gate before implementation. | No | No, if retained and signed |
| `CEN-008` | Medium | PASS WITH BYTE-DISCIPLINE CONDITION | The exact supplied LF files and committed blobs are valid compact canonical UTF-8 JSON with recursively sorted keys and terminal LF. A fresh Windows checkout under `core.autocrlf=true` changes them to CRLF and changes their filesystem hashes. | Before every signature, verify exact bytes against the frozen digest. Reject CRLF-altered copies. Prefer an explicit LF Git attribute or equivalent byte-preserving handoff for the final signed artifact. | No; the canonical candidate bytes are correct | Yes if any signed-byte hash mismatches |
| `CEN-009` | Critical gate | OPEN AS DESIGNED | `repository_owner_key_id` is `PENDING`; the operator response is unsigned; the census signature array is empty; the conclusion remains `PENDING_SIGNATURES_AND_INDEPENDENT_REVIEW`. This is correct for pre-sign review but cannot satisfy the census threshold. | Complete key registration and owner/operator signatures, then return the exact signed canonical bytes for independent signature verification and reviewer signing. | No | **Yes** |
| `CEN-010` | Boundary | PRESERVED | No finding authorizes Core implementation, migration, merge, release, deployment, VIS timelocks, or Vision Exchange production. | Keep every downstream gate NO-GO until separately authorized. | No | N/A |

## Evidence behind owner-resolved classifications

The raw discovery intentionally failed closed on 11 Core paths and 39 legacy
files. The derivative manifests change only classification-related fields:

- the 11 Core paths are alpha or qualification-style paths, including paired
  alpha nodes and one command-line `--help` artifact;
- the 39 legacy files are all under the preserved Vision Node archive, with
  many explicit `test`, debug, repair, sync, hotfix, or archived-release path
  names;
- prior v1.5 evidence independently established that the 37,015-block Vision
  Node lineage and Constellation lineage are obsolete test networks, not
  modern Core production authority; and
- the owner testimony supplies the missing historical fact that none of the
  chains, including the WAN dry run, represented real user value.

Path names such as `mainnet` and historical chain length were not treated as
proof either way. The conclusion rests on the combined inventory, preserved
forensics, endpoint provenance, software capability history, and testimony
that must still be cryptographically signed.

## USB limitation decision

**Non-blocking for owner signing.** The USB does not need to be mounted before
signing this census because the only identified custodian has classified it as
a duplicate legacy Vision Node copy, the same owner states no Vision material
ever represented user value, and no evidence points to a separate modern Core
lineage or a second operator.

This is a limitation, not a claim that the physical bytes were independently
verified. It must remain visible in the final attestation. If future access to
the USB contradicts the signed description, that contrary evidence is an
immediate stop condition and reopens authoritative-lineage review.

## Gate consequence

The evidence review supports proceeding to the owner-signing sequence without
weakening the `SH16-005` threshold. It does **not** close `SH16-005` now. Closure
requires all of the following:

1. registered Ed25519 public key material and stable key IDs;
2. a valid owner/operator signature binding the frozen response hash;
3. a final canonical census with the correct conclusion, closure time,
   limitations, operator signature state, and owner signature;
4. recomputation of the domain-separated census digest over the exact canonical
   JSON without signatures;
5. independent verification of every detached signature and required signer;
6. an independent reviewer signature over the final reviewed record; and
7. preservation of the exact signed bytes, digests, public keys/key IDs, and
   verification transcript.

Any byte mismatch, signature failure, changed testimony, newly identified
operator, unexplained database, user-value evidence, or possible production
history fails closed.
