# 0014: Vision Block-Height Characterization

- Status: Proposed
- Scope: current consensus characterization and future upgrade gate
- Finding: Outcome C

## Context

The native VIS swap proposal needs a consensus deadline separating claim from
refund. Review issue `VIS-HEIGHT-01` asked whether canonical block height is
independently guaranteed to advance by exactly one from the parent.

Static tracing and controlled adversarial tests on the current release baseline
and current `origin/main` prove that it is not. A valid nonzero candidate may
assert a skipped, repeated, or backward number and become canonical either by
direct tip extension or higher-work reorganization. Persistence, lookup, reward,
PoW epoch, and restart code assume the missing invariant.

## Proposed decision

1. Record current behavior as Outcome C: producer-asserted nonzero block numbers
   are not parent-relative consensus height.
2. Do not permit height-dependent VIS assets, Exchange settlement, or production
   value movement under the current rule.
3. Do not quietly add a continuity assertion on the Exchange branch or Desktop
   release path.
4. Treat any validity tightening as a consensus change requiring canonical
   history analysis, deployment compatibility analysis, explicit activation,
   downgrade/rollback design, independent review, and release authorization.
5. Keep the choice between preserving current behavior and adopting continuous
   parent-relative height unresolved until that work is complete.
6. Preserve Vision Exchange v1.2 as a reviewable specification, but leave
   `VIS-HEIGHT-01` blocking implementation.

## Consequences

- The consensus characteristic is no longer unknown; the implementation gate
  remains closed because the known behavior is unsafe for height timelocks.
- Ordinary local miners still construct `parent + 1`, but that does not protect
  the network from a modified producer or a higher-work malformed branch.
- Existing released software accepts a broader block set than a continuous
  height rule would accept, so a fix may require coordinated activation.
- Available local data contains only genesis and cannot establish compatibility
  for all deployed history.
- No Core runtime code, persisted release state, Desktop code, or production
  Exchange path is changed by this record.

## Evidence

- [Consensus Time/Height Characterization v1.3](../exchange/VISION_CONSENSUS_TIME_HEIGHT_CHARACTERIZATION_V1_3.md)
- [Native VIS Swap Primitive Specification](0013_native_vis_swap_primitive_specification.md)
- [Consensus Change Policy](../CONSENSUS_CHANGE_POLICY.md)
