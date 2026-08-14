# Vision Native Swap v1.2 - Candidate Vectors and Adversarial Matrix

- Status: normative candidate for independent reproduction
- Runtime implementation authority: none
- Source specification: `VISION_NATIVE_SWAP_PRIMITIVE_V1_2.md`
- Generated: 2026-08-14

## 1. Vector rules

All hexadecimal strings represent exact raw bytes in display order. Integers
are unsigned little-endian. Hash outputs use lowercase hexadecimal. Decoders
must reject any alternate length, trailing byte, unsupported version, or
unsupported hash algorithm.

These vectors freeze the candidate format for review. They become normative
only after two independent implementations reproduce them and reviewers accept
the specification. They do not authorize consensus code.

During drafting, the displayed hashes and lengths were reproduced with
separate Rust and Python BLAKE3/SHA-256 libraries. That mechanical cross-check
passed; it does not replace independent reviewer reproduction.

## 2. Shared inputs

| Field | Value |
| --- | --- |
| genesis hash text | `d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13` |
| network ID text | `mainnet` |
| chain domain | `6f5896205c04b68ca10a2cbbac160aa289d93cd4d121ba958ca55262d518287d` |
| owner key | byte `44` repeated 32 times |
| owner nonce | `7` |
| swap context | byte `22` repeated 32 times |
| beneficiary key | byte `33` repeated 32 times |
| amount | `125000000000000` raw units |
| amount LE | `00d098d4af7100000000000000000000` |
| secret | `000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f` |
| SHA-256 hashlock | `630dcd2966c4336691125448bbb25b4ff412a49c732db2c8abc1b8581bd710dd` |
| refund height | `100000` |
| refund height LE | `a086010000000000` |
| created height | `90000` |

The chain-domain preimage is the 64 ASCII bytes of the lowercase genesis hash
followed immediately by the seven ASCII bytes of `mainnet`. Its hex encoding
is:

```text
643634363965633935663536623536626534393231656634306239373935393032633936663261643236353832656638646238666163343666346137616131336d61696e6e6574
```

## 3. Lock arguments and identity

The exact 154-byte `swap::lock` argument vector is:

```text
016f5896205c04b68ca10a2cbbac160aa289d93cd4d121ba958ca55262d518287d2222222222222222222222222222222222222222222222222222222222222222333333333333333333333333333333333333333333333333333333333333333300d098d4af710000000000000000000001630dcd2966c4336691125448bbb25b4ff412a49c732db2c8abc1b8581bd710dda086010000000000
```

The exact lock-ID preimage is 249 bytes:

```text
566973696f6e2053776170204c6f636b204944207631006f5896205c04b68ca10a2cbbac160aa289d93cd4d121ba958ca55262d518287d44444444444444444444444444444444444444444444444444444444444444440700000000000000016f5896205c04b68ca10a2cbbac160aa289d93cd4d121ba958ca55262d518287d2222222222222222222222222222222222222222222222222222222222222222333333333333333333333333333333333333333333333333333333333333333300d098d4af710000000000000000000001630dcd2966c4336691125448bbb25b4ff412a49c732db2c8abc1b8581bd710dda086010000000000
```

Expected BLAKE3 lock ID:

```text
023a898dccdae7d3e89f7ce4c001a5c4549eed9ea8e25b79fbf7ddd85a9e5886
```

Changing only outer transaction `tip`, `fee_limit`, or signature must retain
this lock ID. Changing any argument byte, owner byte, or owner nonce must
change it.

## 4. Claim and refund arguments

The exact 97-byte `swap::claim` argument vector is:

```text
016f5896205c04b68ca10a2cbbac160aa289d93cd4d121ba958ca55262d518287d023a898dccdae7d3e89f7ce4c001a5c4549eed9ea8e25b79fbf7ddd85a9e5886000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f
```

The exact 65-byte `swap::refund` argument vector is:

```text
016f5896205c04b68ca10a2cbbac160aa289d93cd4d121ba958ca55262d518287d023a898dccdae7d3e89f7ce4c001a5c4549eed9ea8e25b79fbf7ddd85a9e5886
```

Neither vector carries a destination. Consensus obtains the beneficiary or
owner from the active lock. The transaction submitter pays its own ordinary
chain fee and cannot redirect principal.

## 5. Candidate state-root v2 vector

This state contains zero normalized balances, zero normalized nonces, and the
single active lock above. Its `created_height` is `90000`. The canonical vector
is 228 bytes:

```text
56535441544502000000000000000000000000000000000000000100000000000000023a898dccdae7d3e89f7ce4c001a5c4549eed9ea8e25b79fbf7ddd85a9e58860122222222222222222222222222222222222222222222222222222222222222224444444444444444444444444444444444444444444444444444444444444444333333333333333333333333333333333333333333333333333333333333333300d098d4af710000000000000000000001630dcd2966c4336691125448bbb25b4ff412a49c732db2c8abc1b8581bd710dda086010000000000905f010000000000
```

Expected BLAKE3 state root:

```text
2a07fcc4062457894483fd75f86224b3df580300f0570cc5813011651b3c61bd
```

An activation-transition vector with empty active locks is still required once
activation governance and exact migration rules are selected.

## 6. Height-boundary transition vectors

Assume the lock above was created at height `90000` with `T_vis = 100000`.
Assume every outer transaction signature, nonce, balance, and fee check passes.

| Containing height | Operation | Expected result |
| ---: | --- | --- |
| `90000` | create lock | accept; debit principal; add active record |
| `90000` | claim in same block | reject entire block; `h_created < h` fails |
| `90001` | correct claim | accept; remove lock; credit beneficiary |
| `99999` | correct claim | accept; last claimable height |
| `100000` | correct claim | reject without mutation |
| `99999` | refund | reject without mutation |
| `100000` | refund | accept; remove lock; credit owner |
| `100001` | refund | accept if lock remains active |

If a block contains two terminal spends for the same lock, sequential
execution makes the second lookup fail and the entire block is invalid under
the current all-or-nothing block validation model.

## 7. Adversarial validation matrix

Every rejection below must leave balances, nonces, active locks, cached root,
mempool contents outside the rejected candidate, and durable storage unchanged
unless the row explicitly describes policy-only eviction.

| Mutation or sequence | Expected answer |
| --- | --- |
| lock args are 153 or 155 bytes | reject exact-length decoding |
| lock amount is zero | reject |
| refund height is creation height plus one | reject; minimum is plus two |
| version is not `01` | reject before mutation |
| hash algorithm is not `01` | reject before mutation |
| chain domain differs by one bit | reject wrong network |
| owner lacks principal plus ordinary fee | reject without partial debit |
| lock ID already active | reject duplicate |
| lock transaction replays after claim | reject stale owner nonce |
| correct secret with unrelated submitter | accept; fixed beneficiary receives principal |
| secret differs by one bit | reject without removing lock |
| claim references another lock ID | reject missing lock or wrong condition |
| claim at creation height | reject |
| claim at timeout | reject |
| refund before timeout | reject |
| refund at timeout from unrelated submitter | accept; fixed owner receives principal |
| claim then claim in one block | reject block on second spend |
| claim then refund in one block | reject block on second spend |
| refund then claim in one block | reject block on second spend |
| fee replacement changes only tip | same candidate lock ID |
| fee replacement changes beneficiary | different candidate lock ID |
| same secret appears in two locks | both conditions become spendable after disclosure; wallet must forbid creation |
| claim block is reorganized out | restore lock and balances; preserve wallet knowledge that secret leaked |
| refund block is reorganized out | restore lock and balances; recompute eligibility at new height |
| active lock omitted from root vector | state-root mismatch rejects block |
| snapshot omits active lock | restore verification fails closed |
| old binary opens post-activation state | fail visibly; never discard locks |
| block header skips parent height | reject is required by `VIS-HEIGHT-01`; current behavior is not yet independently established |

## 8. Mempool policy vectors

With `h_next` equal to the next candidate block height:

- accept a correct claim only when `h_created < h_next < T_vis`;
- accept a refund only when `h_next >= T_vis`;
- do not retain future refunds;
- evict an aged claim once `h_next >= T_vis`;
- retain at most one pending terminal spend per lock; and
- replace that spend only through the specified higher-tip policy.

Mempool answers are non-consensus policy. Every block must independently apply
the consensus height and active-lock predicates.

## 9. Reproduction gate

Independent reviewers must reproduce, without copying generator code:

1. chain-domain preimage and BLAKE3 output;
2. SHA-256 preimage condition;
3. exact lock, claim, and refund argument lengths and bytes;
4. lock-ID preimage length and BLAKE3 output;
5. state-vector length, ordering, and BLAKE3 output;
6. every height boundary and no-partial-mutation result; and
7. reorg reconstruction from canonical blocks and a post-activation snapshot.

Any mismatch is a specification stop. The vectors must be revised explicitly;
implementations must not normalize or choose whichever interpretation passes.
