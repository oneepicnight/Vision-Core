# Vision Lineage Evidence Manifest

Investigation: Vision Core v1.5 authoritative lineage
Evidence freeze date: 2026-08-15, America/New_York

## Safety and custody

The original database files were hashed before analysis and were never opened
by the custom sled tool. Copies were made into the workspace and verified
against the original hash before opening. Sled may rewrite or compact a copied
database file when it is opened even if the application issues no explicit
writes; post-open physical hashes of copies are therefore not evidence hashes.
The original hashes below are the evidence identities.

No private key, seed phrase, password, or authentication token is included.
Public miner/account addresses are retained only where needed to characterize
public chain records.

## Repository and worktree identities

### Vision-Core research worktree

```text
Path:   C:\Users\bighe\Documents\Codex\2026-08-14\referenced-chatgpt-conversation-this-is-an\work\Vision-Core-authoritative-lineage-v1.5
Branch: research/vision-core-lineage-v1-5
Base:   c17c6678b1525f77a5db2e8bb64dcac0aae67eb0
```

The worktree was clean before reports were added. No runtime source was
modified.

### Release Vision-Core worktree

```text
Path:   C:\Vision\vision-core\vision-core
Branch: desktop-private-api-bind
HEAD:   6a065df8206b50874029a27ee2b54dffae5e3cdd
```

Pre-existing status, recorded before investigation:

```text
 M src/config/settings.rs
 M src/main.rs
?? data/
```

These paths were not modified by v1.5.

### Other protected repositories

```text
Vision Desktop
  C:\Vision\Vision-Desktop
  feat/frozen-core-artifact-admission
  a0a5c7f6cfc2caf7a58c7e81ca850323f5ca29ab
  clean and untouched

Vision Exchange design
  C:\Vision\Vision-Exchange-v1-design
  design/vision-exchange-v1
  399716bdb24dc7e55aa75ba2006f74979b14c929
  clean and untouched

Vision-Core v1.4 research
  C:\Vision\Vision-Core-height-compatibility-v1.4
  research/vision-core-height-v1-4
  c17c6678b1525f77a5db2e8bb64dcac0aae67eb0
  clean and untouched
```

### Legacy source identity

The historical material under
`C:\Vision\vision-node\vision node` is a filesystem archive, not a Git
repository. Legacy Git history is retained inside the Vision-Core repository.

```text
Tag v1.0.4 peeled commit:
  bd373a0ea8bc6ff9bf54078f8325d811efa940ea
  2026-01-16T19:27:37-05:00
  Vision Dev <devnull@example.com>
  CRITICAL FIX: Reduce MIN_PEERS_FOR_SYNC from 3 to 1

Checkpoint-introduction commit:
  e6f7227f6f2f6681c89d6054934e5d17590a5c48
  2025-12-26T20:49:12-05:00
  Vision Dev <devnull@example.com>
  Crypto upgrade: ed25519-dalek 2.1, curve25519-dalek 4.1, API migrations complete
```

`git log -S` found the checkpoint value only in the introduction commit in the
inspected history. Relevant v1.0.4 Git blobs:

| Path | Git blob |
| --- | --- |
| `src/vision_constants.rs` | `dfe234497bfaac4d62413b7ef9655cceb95c4ee5` |
| `src/chain/accept.rs` | `36eec304fa65cf5dc50a0badeb6b0043f1fe8b31` |
| `src/consensus_pow/encoding.rs` | `f51b6b5c012852439ca169c6704c3ce895e41dd6` |
| `src/pow/visionx.rs` | `4c83123f1686c2c6c51abcf65cfee57f60f150f3` |
| `docs/Documents and Settings/BOOTSTRAP_CHECKPOINT_IMPLEMENTATION.md` at introduction commit | `78df9949ce6c8e070ad55a61f7441330414625b5` |

## Original database evidence

| Evidence | Path | Size | SHA-256 |
| --- | --- | ---: | --- |
| Old Vision Node test lineage | `C:\Vision\vision-node\vision node\backup_old_chain_20260126_195907\vision_data_7070\db` | 40,370,176 | `EF8CA2DFA32AF53B364E8D7FAF3F5E6117ACBEA1785B146CA3358250590C437B` |
| Colocated imported snapshot | `...\backup_old_chain_20260126_195907\vision_data_7070\vision_snapshot.bin.imported` | 22,431,627 | `6E9093766B48F5DC5636B7D9973AF455CF1074554B8F576AECA48BC564895AA3` |
| Colocated balance migration JSON | `...\backup_old_chain_20260126_195907\balances_migration.json` | 54,921 | `B759395440FCC093637B6BF37A160AFEA0F457557734304873EED7BB11638417` |
| Constellation v3 test lineage | `C:\Vision\vision-node\vision node\VisionNode-Constellation-v3.0.0-WIN64\vision_data_7070\db` | 1,572,864 | `8B77AFC61211CEC65A76C9D5319D2480A4FCFB2B85E38308C9DB4A3B7317D498` |

Workspace copies:

```text
work\forensics-v1.5\preserved-37015-db-copy
work\forensics-v1.5\constellation-v3-db-copy
```

Before either copy was opened, its `db` SHA-256 matched its original. The
Constellation copy's physical file later changed after sled opened it; this is
expected copy-local storage behavior and did not affect the original.

## Historical file hashes

| File | SHA-256 |
| --- | --- |
| `NETWORK_RESET_v1.0.1.md` | `AA3BC18026B48DF0A66EF3DCB0863D2EB5D33D6E518FBCD588132D595284CEE8` |
| `BALANCE_MIGRATION_GUIDE.md` | `F6B63BA8E13C63F500C840EED841E281E1DB9B5B1EAD003F08B62448F5C57B6B` |
| `migrate-balances.ps1` | `7DDC7ADDF4AFD6DC36604B17BD27893F1134BEB6814367D5899FFB965358A730` |
| `SAFETY_CHECKS_COMPLETE.md` | `D3F9C3F46C47515CC4579CE95983D3437A1B8A1225FE289AC5C04BF7009827E2` |
| `BACKUP_SEED_PEERS.txt` | `EEB2868BED8C05C8944673E4BF38A9BFB106D0AC77481083F64699DAA1E46371` |
| `FORT_KNOX_LOCKDOWN.md` | `1EF3C7AB47CFD6C1364862E5984E949F4FCF3BFD83098CA87958A0B07CBF2D78` |
| `PROTOCOL_VERSION_FIX_v3.0.0.md` | `AD24F5908E8BD20EFD5E01DF0071118348615210052E8BF2844F350AF0A054F7` |
| Constellation archived `src/main.rs` | `5CEDCCAB544D470094B3B6370E50BCE4AD52F6B3534AEB9587F80F7E78030CC2` |
| Constellation archived `src/vision_constants.rs` | `4D5655136E27E8ECAF62715404E7AC87E63D64A13334953C66DC1E9F2A648DB4` |
| Constellation `vision-node.exe` | `6BB8092ED036EC0958CC7F78EC4DAE3C1AA420AF74C7A27A240D3543FEE38686` |
| Core research `src/genesis/genesis.rs` | `7AFFA3D53F7B5535132682F8A74C990B5E044B54F251125D34AF3B3DA4BA6F7E` |
| Core research `src/chain/accept.rs` | `7963E7434193FED1A00B281F70C4FFFB108447C1DF46282F5279699BFE66B1BD` |
| Core research `src/chain/storage.rs` | `63A4A80289B25FFD9C6540753913836AE6A43EF7E9943503698F9D31C92B4451` |

## Generated evidence hashes

| File | SHA-256 |
| --- | --- |
| `evidence/preserved-old-vision-node-blocks-0-10.json` | `5B3A478264E12D50564A402BBB2F17BC3DF228505F15FE1928E922185095D6B6` |
| `evidence/constellation-v3-blocks-0-10.json` | `122407DF8C0BC34360C96F84D4F3F1D4D9B3A37F943E903385AF68D7E9922B3F` |
| `evidence/preserved-old-vision-node-full-structural-scan.json` | `02C14DDF80F603738C9FF409971B54C7E37E25D18F26B504BE79BF6DDAEE57F9` |
| `evidence/constellation-v3-full-structural-scan.json` | `2CF2D829A232A1FFA2EC99ADF29DC97F13ECABD7881CDBB1CA535F181B632548` |
| `evidence/release-core-database-meta.json` | `5070D3401328DB7FB42D9A6EE77FD0125FC9932F49964DDF64D6D2C0DDB90A05` |
| `evidence/preserved-old-vision-node-v104-pow-scan.json` | `8F5F91107B793AD1C9BFD1201F03BCA5EF5FBBADBB3AF4EE7047D5BB1B47BDE8` |

## Core deployment/validation evidence

The local inventory found 759 `chain.db` directories: seven below `C:\Vision`
and 752 below the user profile. The large population is explained by retained
Core qualification, replay, soak, multi-node, adversarial, and diagnostic runs.
Path names and accompanying reports identify their purpose.

The first WAN dry-run provenance file is:

```text
C:\Users\bighe\vision-internet-soak\seed-public-dryrun-20260803T130614Z\provenance.txt
SHA-256 E81A2363715C5ACB4FF230CBCCEFD0345027923532FC3CC2411A4808E22062E2
source_commit c141bb83cc307fedd6d73ee8fd86af6185799e5d
```

`docs/CURRENT_STATUS.md` records that this seed reached height 3,055, while a
joining node remained at height 1 because the dry-run synchronization gate
failed. The same document says Vision-Core was not generally production-ready
or Internet-soak validated. This is why the database is test evidence, not an
authoritative production lineage.

The ordinary release worktree database was copied only after confirming no
`vision-core` process was running. The copy's pre-open sled files hashed to
`916D2AE9...DF0497F2` (`conf`) and `5AF34B4E...BE3F145` (`db`). Its metadata
scan found exactly one canonical height key, one stored block key, tip height
zero, and the locked genesis hash. See
[release-core-database-meta.json](evidence/release-core-database-meta.json).

## Operator testimony

Recorded in the active investigation conversation on 2026-08-14:

1. The 37,015-block database is the old Vision Node test network used before
   Vision-Core was rebuilt.
2. The original Vision Node can independently validate that database.
3. Vision-Core import/reproduction of that database has not been tested.

Items 1–3 are testimony and are labeled as such in the report. Item 1 is
corroborated by legacy backup/reset records. Item 3 is retained as
`UNKNOWN / NOT TESTED`; no import was attempted.

## Reproduction commands

Run only against copied databases. Adjust paths for the reviewer machine.

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath <original-db-file>
Copy-Item -Recurse -LiteralPath <original-db-dir> -Destination <copy-dir>
Get-FileHash -Algorithm SHA256 -LiteralPath <copy-dir>\db

cargo run --quiet -- dump old-testnet <copy-dir> 0 10
cargo run --quiet -- scan old-testnet <copy-dir>
cargo run --release --quiet -- pow-check old-testnet <copy-dir> 1
cargo run --release --quiet -- pow-scan old-testnet <copy-dir>

git log --all --format='%H %aI %an <%ae> %s' `
  -S'e5bddd1e4081d8021937c3bf04a3abb95d2e449770672e6c5c17235ee142a945' `
  -- src/vision_constants.rs
```

The research tool is documented at
`work/forensics-v1.5/lineage-dump/README.md`. Its PoW mode references the exact
detached v1.0.4 `src/pow/visionx.rs`; a reviewer must update that local absolute
path or vendor the Git blob named above.

## Limitations

- No external inventory of every offline or remote Core node was available.
- No legacy-to-Core import or migration was performed.
- No full independent reward/state-root replay was performed.
- Sled physical copy hashes are not stable after opening; original pre-open
  hashes are the evidence identities.
- Git commit age, tag names, `mainnet` strings, and chain length were never used
  alone as proof of authority.
