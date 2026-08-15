# Vision Early Chain Comparison

Status: forensic investigation only
Date: 2026-08-15
No consensus, checkpoint, database, Desktop, or Exchange runtime change is authorized by this document.

## Result

The two legacy databases are not competing modern Vision-Core histories. They
are two obsolete Vision Node test-network artifacts:

- **Old Vision Node test lineage:** 37,015 stored blocks, heights 0–37,014.
  The owner/operator identified it as the test network used before Vision-Core
  was rebuilt.
- **Constellation v3 test lineage:** 270 stored blocks, heights 0–269. Its
  first ten records are a deliberately synthesized quarantine prefix for a
  Constellation testnet.

They contain the same asserted `pow_hash` at height 0, but they do **not**
contain the same serialized genesis block. Their complete block records already
differ at height 0. Their hash ancestry first differs at height 1.

The rebuilt Vision-Core repository locks the same textual genesis hash, but no
approved post-genesis production Vision-Core lineage was found. Qualification,
soak, replay, and WAN dry-run databases are test evidence, not historical
authority. Therefore there are no authoritative Vision-Core blocks 1–10 to add
to this comparison.

## Method

The original legacy databases were not opened by the research tool. Each was
copied first. `vision-lineage-dump` read exact `blk:` values from the copies,
parsed their stored JSON, hashed the exact stored bytes with SHA-256, and
recorded all header and transaction fields. The complete extracted JSON is:

- [old Vision Node blocks 0–10](evidence/preserved-old-vision-node-blocks-0-10.json)
- [Constellation v3 blocks 0–10](evidence/constellation-v3-blocks-0-10.json)

## Block identifiers and ancestry

### Old Vision Node pre-rebuild test lineage

| Height | Block hash | Parent hash | Timestamp | Nonce | Difficulty | Miner | Tx count | Historical cumulative work |
| ---: | --- | --- | ---: | ---: | ---: | --- | ---: | ---: |
| 0 | `d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13` | `0000000000000000000000000000000000000000000000000000000000000000` | 0 | 0 | 1 | `network_miner` | 0 | 2 |
| 1 | `0261af95fe0da8300092ceeb4aa18e28c64dcdc98a596d9bbbed92240c1b2f3d` | `d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13` | 1768261562 | 5 | 1 | `0x8864064538345277d0e874b9daaab3b2257f12f8` | 0 | 4 |
| 2 | `1b5283454e43fc616cdfa20914f52571df062b8ead257dc1e06f008d2a206f09` | `0261af95fe0da8300092ceeb4aa18e28c64dcdc98a596d9bbbed92240c1b2f3d` | 1768272152 | 4 | 1 | `0x348022569cb65d6fa0bea886af715c09313cb7bb` | 0 | 6 |
| 3 | `a5c43dd5c94ecf086090e564e60b4c148ec43e773f2d1cb99bb1015e9a950165` | `1b5283454e43fc616cdfa20914f52571df062b8ead257dc1e06f008d2a206f09` | 1768272162 | 4 | 1 | `0x46c68a88894d96670cba54360bb85f53209b01bc` | 0 | 8 |
| 4 | `d1ee321a9e077ea68a7b2c5afff9e9b027621774456e6e849b30f211d390be59` | `a5c43dd5c94ecf086090e564e60b4c148ec43e773f2d1cb99bb1015e9a950165` | 1768272168 | 0 | 1 | `0x46c68a88894d96670cba54360bb85f53209b01bc` | 0 | 10 |
| 5 | `a1fd0c89ef3e0ae20f3c2e73f1588a6f479b167973bdcdd854f0817ae624a363` | `d1ee321a9e077ea68a7b2c5afff9e9b027621774456e6e849b30f211d390be59` | 1768272172 | 0 | 1 | `0x46c68a88894d96670cba54360bb85f53209b01bc` | 0 | 12 |
| 6 | `ca2bd2d9a182495533cd87caf14fe0d2bc248c8ade3591c37bbc562e48b24be7` | `a1fd0c89ef3e0ae20f3c2e73f1588a6f479b167973bdcdd854f0817ae624a363` | 1768272176 | 4 | 1 | `0x46c68a88894d96670cba54360bb85f53209b01bc` | 0 | 14 |
| 7 | `cfaa8f39a396a7c94957fe87577422f548405d887a3c48591fc8c478561de2bf` | `ca2bd2d9a182495533cd87caf14fe0d2bc248c8ade3591c37bbc562e48b24be7` | 1768272180 | 4 | 1 | `0x46c68a88894d96670cba54360bb85f53209b01bc` | 0 | 16 |
| 8 | `1f5e86e7bc1681de405d2448899d9a91b70dafea8ba0729b221204bf9e37b22f` | `cfaa8f39a396a7c94957fe87577422f548405d887a3c48591fc8c478561de2bf` | 1768272184 | 4 | 1 | `0x46c68a88894d96670cba54360bb85f53209b01bc` | 0 | 18 |
| 9 | `7b621572c2693fd77326134c396fc426fa00cc62b04f8abd3beaf052ad0e2a4e` | `1f5e86e7bc1681de405d2448899d9a91b70dafea8ba0729b221204bf9e37b22f` | 1768272190 | 0 | 1 | `0x46c68a88894d96670cba54360bb85f53209b01bc` | 0 | 20 |
| 10 | `755e377f33d99101f121d4ea3694027401bd391f221c2359d4191140d131d6e0` | `7b621572c2693fd77326134c396fc426fa00cc62b04f8abd3beaf052ad0e2a4e` | 1768272194 | 0 | 1 | `0xf7162199bd526f7c068320c088d279cee117fee6` | 0 | 22 |

### Constellation v3 synthetic test lineage

| Height | Block hash | Parent hash | Timestamp | Nonce | Difficulty | Miner | Tx count | Historical cumulative work |
| ---: | --- | --- | ---: | ---: | ---: | --- | ---: | ---: |
| 0 | `d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13` | `0000000000000000000000000000000000000000000000000000000000000000` | 1700000000 | 0 | 1 | absent | 1 | 2 |
| 1 | `ad9345709e08ab6efbfa0849f5b1e2253f48f4a88a8db872ff087346401e2052` | `d6469ec95f56b56be4921ef40b9795902c96f2ad26582ef8db8fac46f4a7aa13` | 1700000060 | 0 | 1 | absent | 1 | 4 |
| 2 | `aff9baa526f1c429e5129c97959519bb2375c08f5e1eba93c8bc4c49639dce45` | `ad9345709e08ab6efbfa0849f5b1e2253f48f4a88a8db872ff087346401e2052` | 1700000120 | 0 | 1 | absent | 1 | 6 |
| 3 | `ce07f8d59cceaec2cab87fd6fa1a26c75a9f37fb1faa06c9649cab35df4c6d3b` | `aff9baa526f1c429e5129c97959519bb2375c08f5e1eba93c8bc4c49639dce45` | 1700000180 | 0 | 1 | absent | 1 | 8 |
| 4 | `0cb2ff3986ea62f86610ef7c22d65890c4827d88dff8c8c0ebe73af5d81e9b2c` | `ce07f8d59cceaec2cab87fd6fa1a26c75a9f37fb1faa06c9649cab35df4c6d3b` | 1700000240 | 0 | 1 | absent | 1 | 10 |
| 5 | `5b1ec5d4d6fe6b8e5cd155cf8fda47aeeefbaf92994ba56ca783804ea7181508` | `0cb2ff3986ea62f86610ef7c22d65890c4827d88dff8c8c0ebe73af5d81e9b2c` | 1700000300 | 0 | 1 | absent | 1 | 12 |
| 6 | `8c92b0931195f519e222a3a9c15a3d3c717046e8962db8fa5d55c6c1f23b8026` | `5b1ec5d4d6fe6b8e5cd155cf8fda47aeeefbaf92994ba56ca783804ea7181508` | 1700000360 | 0 | 1 | absent | 1 | 14 |
| 7 | `37b58f1193092904404ebabda9e51ab414949100e53da1238c8b7abb4f23087f` | `8c92b0931195f519e222a3a9c15a3d3c717046e8962db8fa5d55c6c1f23b8026` | 1700000420 | 0 | 1 | absent | 1 | 16 |
| 8 | `717fec45fc9317a643312c305e65c2873e3a244dcf7bbc7268464106ccf54730` | `37b58f1193092904404ebabda9e51ab414949100e53da1238c8b7abb4f23087f` | 1700000480 | 0 | 1 | absent | 1 | 18 |
| 9 | `e5bddd1e4081d8021937c3bf04a3abb95d2e449770672e6c5c17235ee142a945` | `717fec45fc9317a643312c305e65c2873e3a244dcf7bbc7268464106ccf54730` | 1700000540 | 0 | 1 | absent | 1 | 20 |
| 10 | `1ea6ee7631534124874e51227bda0158538d86583e5ba6c1e39184607c0aca97` | `e5bddd1e4081d8021937c3bf04a3abb95d2e449770672e6c5c17235ee142a945` | 1765799496 | 3 | 1 | absent in this schema | 0 | 22 |

The cumulative-work column applies the inspected legacy comparison formula
`1 << min(difficulty, 120)`. It is not an assertion that the synthetic prefix
passed normal PoW admission.

## Consensus-relevant record differences

| Property | Old Vision Node test lineage | Constellation synthetic prefix (0–9) |
| --- | --- | --- |
| Genesis timestamp | `0` | `1700000000` |
| Genesis miner | `network_miner` | field absent |
| Base fee | `1000000000` | `0` |
| State roots | Genesis zero; non-genesis roots change | all zero |
| Transaction roots | zero because blocks 0–10 contain no txs | stored zero despite one synthetic tx in each block 0–9 |
| Receipt roots | zero | zero |
| Transactions | none | one `BOOTSTRAP_DEAD/system/bootstrap_coinbase` record per block 0–9 |
| Timestamp pattern | actual recorded times | exactly `1700000000 + 60 × height` |
| PoW construction | stored mined-looking nonces/hashes | hashes supplied to a builder; nonce fixed at zero |
| Persistence path | normal historical database | `persist_block_only` called directly by bootstrap builder |

Exact serialized-record SHA-256 at height 0:

- old Vision Node test lineage:
  `4687a5d63be07fae88b00ca6e92cd5bfbc127efb7b9ab2ce5087a22ee3547c08`
- Constellation test lineage:
  `97951bdf1c846312609cbf5f5c5672fc0b44ddb79927a8a8bce70ad2f96bcbc2`

The complete per-block serialization hashes, state roots, transaction roots,
receipt roots, base fees, exact JSON, and transaction hashes are retained in
the linked evidence files.

### Synthetic-prefix transaction evidence

The old 37,015-block lineage has no transactions in blocks 0–10. Constellation
blocks 0–9 each have one generated transaction; block 10 has none. The first
hash below is SHA-256 of the exact stored transaction JSON. The second clears
`sig`, serializes the historical JSON shape, and applies BLAKE3; it is retained
as a reproducible comparison identifier, not promoted here as a universal
cross-version transaction ID.

| Height | Stored transaction JSON SHA-256 | Historical signable BLAKE3 |
| ---: | --- | --- |
| 0 | `1bbecb01d1cbfaf4b77c3fcf07745fd9fa03930acb22190464dbc58b25842fc2` | `08eb6e3349ceafec2a4b284254aabd42f4ea915a7b25ae0aa09f7a59880daa9c` |
| 1 | `84e776ffde085cd404c1576a4729793da9189c3a77cfd8a7e8f2dd7bdecdeec0` | `db6e6526d338e3b9846aa125d4a0d28f228b7d39d86973ebde0e96843875c9e9` |
| 2 | `585068c6fd07fc23533772ebd053cb0eed054460fd393eb06f3f04eae891240f` | `44a5d4cf0d889e24b3137a884e1e90169656b8f011c1279a4fcb4e4f43cbd80b` |
| 3 | `035c0e5b96bb581a845120bbd710c6614aca19d61e5c4815c7480b31777dd442` | `c58c1b6a5bc73b212e0307b8a290f974849013903cae5cec89d9b5e93c253269` |
| 4 | `cee4d8e9946d25c4344bb4984d8668a195614a98c6f0898f27a3fc09590aa890` | `f96f16eeb72602c1e89b777fa9f8575680b1c24577086e1bb5d5c43169fba132` |
| 5 | `b83a9e921249d1ad559c3e40afd11ca953cf2c28daf5bce7b93ab5a31f0eec8a` | `ecee83edfcf7c728c6ea43d1c1df8466cc49e1c751d1e4eb605ac9107117fd6c` |
| 6 | `a620a961b59bb5241d305d29ba418747762f7e3298c6009819f9f128e5e9bb3a` | `ba2a64c02dcfc7dcb59a09b506fce2dad7e04940afb4d4c39e4d4334963a623f` |
| 7 | `83583edc2468ffb8a8bbc23f741634edadb0048c38f662169b37010a3e404976` | `cd12083a54c298c904290d710a9715b0d017553cea979ad5a3c71c39a7f09a36` |
| 8 | `df7a77a4840e010ba19fd5c8376182531944205e0c9735651899eba4aa18a8a9` | `8a9ed34a8c4e16fe6fd336e163635f471b2431fb2e26ac81ab398381edac2788` |
| 9 | `c2cb1e4f92842e3076447f5b6d06470e4ca61ff416403a3b06a4d9bd70ce1870` | `9883d90f3a22cc271264ad671614482c1ecc73636437eedfe27658684e183d6f` |

## First divergence

Two answers are required because the word “block” can mean either the stored
record or its asserted identifier:

1. **First complete-record divergence: height 0.** Timestamp, miner field,
   base fee, transaction list, and exact serialization differ.
2. **First hash-ancestry divergence: height 1.** Both records assert the same
   genesis `pow_hash`; their child hashes are `0261af...` and `ad9345...`.

Accordingly, the earlier statement that the databases “share the same genesis
block” is too broad. They share a textual genesis identifier, not the same
serialized genesis record.

## Why the checkpoint differs

**PROVEN:** the `e5bddd...` prefix was synthesized for a Constellation testnet.
The archived builder constructs heights 0–9 with deterministic timestamps,
fixed nonce zero, zero roots, synthetic unspendable transactions, and supplied
hashes, then persists them directly. The implementation documents the purpose
as quarantining nodes from incompatible old testnet builds.

**PROVEN by owner/operator testimony:** the 37,015-block database is another
old Vision Node test network from before the Vision-Core rebuild.

Thus the mismatch is not a production fork. It is the collision of two old
test-network histories that reused a genesis identifier.
