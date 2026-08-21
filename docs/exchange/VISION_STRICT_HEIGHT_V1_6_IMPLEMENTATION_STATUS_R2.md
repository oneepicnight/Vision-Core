# Vision-Core v1.6 — Authorized Implementation Status R2

- Status: **REVISED PARTIAL LOCAL CANDIDATE; QUALIFICATION OPEN; NO-GO**
- Date: `2026-08-21`
- Baseline: `65978a013ea96d4deaa186fd8f1cceba1adb08d0`
- Governing r5 design: `412a4f17e2eb6de23505e1bc16c66f986066ea34`
- R1 reviewed candidate: `8f21adde4bf0b2e19d245d0938776f20596b628f`
- R1 independent review: `e61ad3a5d948efbe7bce30a436ed752428807aba`
- R1 review tree: `5d23d51a1f56a592ec1da70639dea2337ca36c5c`
- Fail-closed correction: `524b5b655a436030d685a57e095c70776f79a3ff`
- Authority-binding commit: `b934f56f006ee3b650158013614f40e737c919ca`

## R1 finding disposition

| Finding | Severity | R2 disposition |
| --- | --- | --- |
| `SH16-IR1-001` | HIGH | **CORRECTED; RE-REVIEW REQUIRED.** Startup now propagates every canonical-loader error and rejects asymmetric tip metadata or orphaned legacy block, height-index, snapshot, snapshot-index, or genesis evidence. |
| `SH16-IR1-002` | MEDIUM | **OPEN — ENVIRONMENTALLY BLOCKED.** The suite completed within the extended window, but this Windows host has independently evidenced physical-memory errors and produced one corrupted in-memory VisionX dataset. A healthy-host qualification run is mandatory. |
| `SH16-IR1-003` | MEDIUM | **CORRECTED; RE-REVIEW REQUIRED.** The exact numbered boundaries, verbatim authorization, commit map, and raw SHA-256 manifest are now repository review inputs. |

No finding is self-approved by this record.

## `SH16-IR1-001` correction

`ChainState::open_with_genesis` no longer suppresses a `load_canon_chain`
error. The loader treats an empty database as empty itself and fails closed on
all detected persisted-chain evidence that lacks a complete, valid tip pair.

Focused results at `524b5b6`:

- `cargo test --release --locked open_with_genesis_rejects_ -- --test-threads=1`:
  5 passed, 0 failed.
- `cargo test --release --locked chain::storage::tests -- --test-threads=1`:
  11 passed, 0 failed.
- Scoped `git diff --check`: passed.

Only temporary sled test databases were opened. No operator or sealed database
was opened.

## `SH16-IR1-002` qualification evidence

The authoritative serial release command was allowed to run past both the
reviewer's 604-second cutoff and the repository's prior 814-second observation:

```powershell
cargo test --release --locked -- --test-threads=1
```

It completed in `248.46s` with `608 passed`, `1 failed`, and `1 ignored` out of
610 tests. The failure was
`p2p::sync::tests::live_sync_from_peer_catches_up_small_gap_after_restart_recovery`
during test-chain setup, again reporting a VisionX digest mismatch rather than
a strict-height rejection.

Read-only host and temporary uncommitted diagnostics then established:

- the host System event log contains 38 WHEA event `47` entries identifying
  corrected machine-check errors in memory, dated from `2026-07-04` through
  `2026-08-01`;
- the host has one 16 GiB physical-memory module;
- a temporary comparison caught an immutable cached 256 MiB VisionX dataset
  differing from a fresh deterministic rebuild at word `10,465,315`;
- cached value: `18308422213716164230`;
- fresh value: `18308422561608515206`;
- XOR difference: `0x0000005100000000` (three changed bits);
- fixed-key dataset rebuild and fixed-header digest checks otherwise reproduced
  stable values;
- all temporary VisionX and sync diagnostics were removed, and the final Git
  blob IDs for `src/pow/visionx.rs` and `src/p2p/sync.rs` match `HEAD` exactly.

This evidence makes the present host unsuitable for consensus qualification.
The candidate does not change VisionX, header encoding, PoW parameters, or the
dataset cache to conceal faulty memory. A Linux VM on the same physical host is
not independent healthy-hardware evidence because it uses the same RAM.

`SH16-IR1-002` remains open until the exact candidate passes the complete suite
on a host with no known memory-machine-check condition. This is not a waiver.

## `SH16-IR1-003` authority binding

The following frozen inputs were added:

- `VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_AUTHORITY_PLAN_V1.md`
- `VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_SCOPE_MAP_R2.md`
- `review/VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_R2_AUTHORITY_SHA256.txt`

The authority manifest verifies 2/2. Both inputs are LF UTF-8, contain no CR
bytes, and end in exactly one LF.

| File | SHA-256 |
| --- | --- |
| Authority plan | `14ad824bfbe82b7d08e315dc71408697ed18e0081b1940b48568fad6f8daf6a7` |
| Scope map | `de6da3efd20f0c46692f16760118fb4e7b7219d1c3b7447a1c15c159d4ca5801` |
| Authority manifest | `4894d478a633259cd594f524790b3de549bc982299d6ac30608da0ec4da7b40c` |

The scope map expressly marks boundaries 14–15 unauthorized and maps each
reviewed candidate commit to an authorized boundary or explicit stop. It does
not claim completion of every authorized boundary.

## Tool versions

- `rustc 1.97.1 (8bab26f4f 2026-07-14)`, LLVM `22.1.6`
- `cargo 1.97.1 (c980f4866 2026-06-30)`
- `git version 2.55.0.windows.2`
- PowerShell `7.6.4`

The test target continues to report 33 warnings. One ignored test remains
`node::bootstrap::tests::bootstrap_recovery_worker`. No warning was suppressed
and no ignored test was reclassified.

## Required independent re-review

1. Resolve the exact candidate commit and tree and verify ancestry from
   `65978a0`, design authority `412a4f17...`, correction `524b5b6`, and
   authority-binding commit `b934f56`.
2. Reproduce the authority manifest and compare the plan boundaries and owner
   authorization to the cited task record.
3. Reproduce the focused fail-closed tests and independently inspect every
   no-tip evidence prefix and asymmetric tip-metadata case.
4. On a separate host with healthy physical memory, run
   `cargo test --release --locked -- --test-threads=1` with a timeout of at
   least 1,200 seconds and record exact counts, duration, warnings, ignored
   tests, OS, filesystem, CPU, and memory-health limitations.
5. Re-run the three previously intermittent sync/restart tests individually
   and in the full suite. Any digest mismatch, timeout, or unexplained failure
   keeps `SH16-IR1-002` open.
6. Confirm no VisionX, header, economics, genesis, migration, database-open,
   API, release, or downstream delta was introduced by the R2 corrections.
7. Return a new report, findings ledger, exact commit/tree, commands, tools,
   limitations, and one disposition. Zero open findings are required before a
   later owner acceptance can be considered.

Migration, merge, release, deployment, Desktop, wallet, timelock, Exchange,
and every downstream action remain **NO-GO**.
