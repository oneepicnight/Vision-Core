# Vision-Core v1.6-r1 — Independent Review Response

- Reviewed commit: `ddb5c8ebb32fe4f6e2e2ee544bf15c2c9985a377`
- Review disposition: **REVISE AND RE-REVIEW**
- Corrected design status: proposed for independent re-review
- Runtime changes: none
- Implementation: **NO-GO**

## Reproduced evidence accepted

The revision accepts the independent reproduction of `[0,2]`, `[0,1,1]`, the
higher-work reorganization to `[0,100,1]`, the index-resolution panic, and the
debug extreme-height arithmetic panic. It also accepts the 15 passing
independent model vectors. The optimized `0 -> u64::MAX` result remains
unclaimed because the bounded review run did not complete.

The original review artifacts are preserved under `docs/exchange/review/`.

## Finding disposition

| Finding | Prior severity/status | r1 correction | Re-review status |
| --- | --- | --- | --- |
| `SH16-001` | HIGH / blocking | Concrete copy-before-open protocol, schema 2, signed reports, quarantine, BUILDING/COMPLETE/ACTIVE state machine, atomic pointer, interruption and restore rules. | **READY FOR RE-REVIEW** |
| `SH16-002` | HIGH / blocking | Separate strict root/path/config/package, schema sentinel, legacy-residue detection, exact recovery and downgrade tests. | **READY FOR RE-REVIEW** |
| `SH16-003` | HIGH / blocking | Signed authority/launch manifest, executable state machine, objective halt triggers, ordered halt, evidence custody, recovery paths, unanimous resume, rehearsal. | **READY FOR RE-REVIEW** |
| `SH16-004` | MEDIUM | Exact maximum height `269_107_199`; terminal tip; checked/bounded downstream audit and vectors required. | **READY FOR RE-REVIEW** |
| `SH16-005` | MEDIUM | Owner declaration retained; signed operator/network census required before post-review owner acceptance and repeated at release freeze. | **OPEN GATE; NOT WAIVED** |
| `SH16-006` | LOW | Protocol `5`, consensus diagnostic version `4`, immutable ruleset mapping frozen for review. | **READY FOR RE-REVIEW** |
| `SH16-007` | LOW | Exact disposition normalized to `APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE`. | **CLOSED IN DESIGN** |
| `SH16-008` | Informational | Core rule, location, fork choice, and no-checkpoint properties preserved. | **PRESERVED** |
| `SH16-009` | Informational | Exchange gates retained verbatim. | **PRESERVED** |

## Maximum-height correction

The strict ruleset adds:

```text
MAX_BLOCK_HEIGHT = HALVING_INTERVAL * 128 - 1
                 = 269_107_199
```

This is the last height whose current `u128` reward shift count is at most 127.
A block at the maximum is a valid terminal tip if every other rule passes. No
child is valid. Mining stops cleanly and APIs report `terminal_height=true`.

Implementation authorization requires a complete audit of every height-derived
addition, range, shift, epoch, allocation, `usize` conversion, snapshot,
reorg, persistence, API, and mining calculation. Debug and release vectors
must agree at `MAX-1`, `MAX`, and attempted `MAX+1`.

## Census gate

Available owner evidence says modern Core is being prepared for release and
has no authoritative post-genesis production history; known post-genesis Core
data is qualification, soak, replay, adversarial, or failed WAN dry-run data.
This remains locally supported rather than exhaustive.

Before post-review owner acceptance, complete the signed
[network and database census attestation](VISION_STRICT_HEIGHT_V1_6_NETWORK_CENSUS_ATTESTATION_R1.md),
naming every known operator, public seed, online/offline database, purpose,
tip, software identity, and production-obligation status. The owner must sign
an explicit supported-history declaration. Repeat the census at
implementation/release freeze.

Contrary evidence immediately invalidates strict-from-genesis activation and
returns the design to lineage analysis.

## Re-review request

The independent reviewer should review only the corrected documentation branch
and return exactly one:

- **APPROVE DESIGN FOR POST-REVIEW OWNER ACCEPTANCE**;
- **REVISE AND RE-REVIEW**; or
- **REJECT DESIGN**.

Approval does not authorize implementation. Core implementation, release-Core
merge, deployment, VIS timelocks, and production Exchange remain **NO-GO**.
