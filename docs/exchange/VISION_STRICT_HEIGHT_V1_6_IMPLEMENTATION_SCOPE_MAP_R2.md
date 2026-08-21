# Vision-Core v1.6 — Implementation Scope Map R2

- Status: **REVIEW MAPPING; PARTIAL CANDIDATE; NO-GO**
- Baseline: `65978a013ea96d4deaa186fd8f1cceba1adb08d0`
- Governing design: `412a4f17e2eb6de23505e1bc16c66f986066ea34`
- Authority plan: `VISION_STRICT_HEIGHT_V1_6_IMPLEMENTATION_AUTHORITY_PLAN_V1.md`

This map binds each candidate commit to the numbered authority boundary or to
an explicit stop. A mapping means the commit is within that boundary; it does
not mean the full boundary is complete.

| Candidate commit | Authorized boundaries | Exact result or stop |
| --- | --- | --- |
| `cbe66b879e12e6253e38b920c1d75d9e31d90970` | 4, 5, 6, 7, 8 | Added the pure checked rule, acceptance ordering, reorg defense, checked mining height, and protocol-5 identity. Sync integration stopped where the existing acceptance path already supplies the gate. |
| `2c047cdf870618b449f6b0217027209afc7eebbc` | 3, 9, 16 | Added only the reviewed SHA-256 dependency and isolated canonical/signature/identity/incident primitives. Platform dependencies and live startup/service wiring stopped pending frozen contracts. |
| `acfb8ba5a75913f76078a9eefc8a21c8d309840f` | 13, partial | Hardened the existing legacy reader by authenticating canonical ancestry. No schema-2 namespace, quarantine writer, or semantic preflight was invented. |
| `dc9a6d1f7e2789ba6d72f79288b5bd77a2d58bea` | 4 and 17, partial | Added independent strict-height vectors and focused Windows/Ubuntu CI jobs. The complete 127-scenario, platform, fault-injection, and clean-clone qualification remains incomplete. |
| `626301f5cb41ac197a51e2629d1632846f2616bb` | 4, 5, 6 | Rejected above-maximum unknown-parent candidates before orphan storage. |
| `26ebdb255b81f162e3380d18299d621d0e7c7590` | 13, partial | Corrected legacy restart validation ordering so asserted metadata is compared only after ancestry proof. |
| `8f21adde4bf0b2e19d245d0938776f20596b628f` | 18, partial | Recorded the partial implementation and exact stop boundary. |
| `524b5b655a436030d685a57e095c70776f79a3ff` | 13, partial; review correction `SH16-IR1-001` | Makes asymmetric tip metadata and orphaned legacy chain evidence fatal during startup recovery. It does not add schema-2 or migration behavior. |

## Boundary disposition

| Boundary | Disposition at R2 |
| --- | --- |
| 1 | No dedicated implementation commit; historical behavior was inspected, but completion is not claimed. |
| 2 | Stopped; no internal library or dedicated executable boundary was introduced. |
| 3 | Partial; SHA-256 dependency only. Platform dependencies stopped. |
| 4–8 | Partial implementation present and subject to independent re-review. |
| 9 | Isolated primitives present; runtime wiring stopped. |
| 10–12 | Stopped pending frozen strict-root and platform-adapter contracts. |
| 13 | Partial legacy-reader hardening only; schema-2 reader/preflight stopped. |
| 14–15 | **UNAUTHORIZED; NOT IMPLEMENTED.** |
| 16 | Incident-state primitive only; readiness/admin runtime wiring stopped. |
| 17 | Partial vectors and CI only; complete qualification remains a gate. |
| 18 | Partial status and review records only. |

No candidate commit implements migration, opens an operator database, or
authorizes merge, release, deployment, or downstream work.
