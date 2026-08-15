# Vision-Core v1.6 Census Owner and Operator Worksheet

This worksheet collects the evidence required to replace the unsigned draft
with a closed canonical census. Do not include private keys, seed phrases,
passwords, authentication tokens, or unrelated personal information.

## Recorded owner response

The repository owner supplied a complete-inventory response on 2026-08-15 and
identified `repository-owner-primary` as the sole operator and custodian. The
frozen unsigned response payload is
`evidence/strict-height-census-v1/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json`.
Its SHA-256 is
`e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549`.

The factual worksheet questions below are answered in
`VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_TESTIMONY.md`. The remaining owner
action is key registration and detached signing. Independent review returned
39 pass and zero fail and accepted the declared unmounted-USB limitation as
non-blocking, provided it remains explicit in the signed record.

## Repository-owner response

1. List every person who has ever operated, mined, tested, archived,
   distributed, or received Vision Core, Vision Node, Constellation, or their
   chain data. Stable role IDs are sufficient; private contact data is not
   required in the repository.
2. Identify every current or retired computer, VM, container, service,
   removable disk, backup system, cloud volume, repository host, or archive
   that could contain Vision software or chain data.
3. Identify every historical public endpoint, DNS name, forwarded port, seed,
   peer operator, miner, or recipient. Confirm whether
   `66.227.245.188:auto`/HTTP `17070` was solely a temporary qualification dry
   run and whether it has been retired.
4. Confirm or correct these proposed statements:

   - all `vision-alpha-*`, `vision_*diagnostic*`, validation, replay, soak,
     settlement, and temporary Core stores were non-production engineering
     artifacts;
   - none represented user value;
   - `$USER_PROFILE\--help\chain.db` was an accidental/test artifact;
   - all materials under `C:\Vision\vision-node\vision node` were development
     or test-network materials; and
   - no post-genesis modern Vision-Core lineage was offered to users as the
     authoritative Vision network.

5. If any statement is false or uncertain, identify the exact item and stop
   the strict-height acceptance process for renewed lineage investigation.
6. Provide the repository-owner/release-authority Ed25519 public key and key ID
   through the approved key-registration channel. Never send the private key.

## Per-operator response

Each operator supplies exactly one response type:

- `COMPLETE_INVENTORY`;
- `NEGATIVE_SEARCH_ATTESTATION`; or
- `INABILITY_TO_SEARCH`.

For each operator record:

```text
operator_id:
role:
response_type:
systems_and_media_searched:
systems_or_media_unavailable:
repositories_found:
binaries_found:
network_endpoints_found:
databases_found:
archives_found:
unknown_items:
did_any_item_represent_user_value:
limitations:
operator_ed25519_key_id:
operator_response_sha256:
operator_signature:
```

Each found item must identify its custodian, logical location, discovery
method, last-known purpose, network identity, SHA-256 when safe and available,
classification, and evidence reference. Database records additionally require
implementation family, format/schema, genesis hash, tip hash, claimed height,
whether it ever represented user value, and confirmation that the census did
not open it.

## Required signing sequence

1. Resolve every operator and unknown item.
2. Assemble canonical UTF-8 JSON with lexicographically sorted keys, decimal
   integers, lowercase hexadecimal hashes, no insignificant whitespace, and a
   trailing newline.
3. Compute:

   ```text
   SHA256("VISION_STRICT_NETWORK_CENSUS_V1\x00" || canonical_json_without_signatures)
   ```

4. Obtain every responding operator signature over their response hash.
5. Obtain the repository-owner/release-authority signature over the census
   digest.
6. Send the complete evidence and canonical bytes to a distinct independent
   reviewer.
7. The reviewer verifies operator-list completeness, limitations, evidence
   hashes, canonicalization, and signatures before adding the reviewer
   signature.

An incomplete or unsigned response remains blocking. Do not mark it as a
negative search merely because no additional material is remembered.
