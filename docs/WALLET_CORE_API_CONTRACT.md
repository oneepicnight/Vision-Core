# Vision Desktop Wallet Core API Contract

This document defines the private-loopback compatibility boundary consumed by
Vision Desktop. It does not change consensus, protocol, transaction execution,
transaction serialization, mining, P2P, or persistence behavior.

## Listener and process ownership

Vision-Core listens on literal IPv4 loopback. `VISION_HTTP_PORT` selects a
nonzero port; omission uses `7070`. Invalid explicit values fail startup. The
supervised `vision-core.exe` process owns and serves the socket directly.
Vision Desktop qualifies the connected endpoint using
`windows_tcp_owner_pid_v1`.

## Desktop manifest blocks

The existing strict block remains:

```json
{
  "wallet_core_api": {
    "contract": "vision-wallet-read-v1",
    "bind_host": "127.0.0.1",
    "peer_binding": "windows_tcp_owner_pid_v1",
    "fee_policy": {
      "tip_raw": 0,
      "charged_base_raw": 1,
      "fee_limit_raw": 201
    }
  }
}
```

The separately versioned top-level extension is:

```json
{
  "wallet_core_contract": {
    "schema": "vision-wallet-core-contract-v1",
    "status_version": "3",
    "routes": {
      "status": "GET /status",
      "balance": "GET /balance/:address",
      "nonce": "GET /nonce/:address",
      "transaction": "GET /transaction/:txid",
      "submission": "POST /transactions"
    },
    "identifier_encoding": "lowercase_hex_32_bytes",
    "submission": {
      "accepted_status": 200,
      "rejected_status": 422,
      "malformed_status": 400,
      "replacement_allowed_for_desktop": false,
      "definitive_non_mutating_rejection_codes": []
    },
    "transaction": {
      "unsigned_encoding": "bincode-1.3.3-sig-cleared",
      "identifier": "blake3-lowercase-hex",
      "signature": "ed25519-lowercase-hex"
    }
  }
}
```

`wallet_core_api` rejects unknown fields and must not receive fields from the
extension. The empty definitive-rejection allowlist is intentional: duplicate
identifier, duplicate sender/nonce, and stale-nonce responses require exact
signed-envelope lookup before Desktop classifies prior acceptance.

## Identifier errors

Addresses and transaction identifiers are exactly 64 lowercase hexadecimal
characters. Invalid values return HTTP `400` and are never echoed.

Address error:

```json
{"status":"malformed_request","error":{"code":"invalid_address","message":"address must be exactly 64 lowercase hexadecimal characters"}}
```

Transaction identifier error:

```json
{"status":"malformed_request","error":{"code":"invalid_transaction_id","message":"transaction identifier must be exactly 64 lowercase hexadecimal characters"}}
```

## Submission nonce and replacement rules

An accepted response reports the submitted transaction nonce in
`current_nonce`. A rejected response reports the sender's current canonical
chain nonce. General Core replacement remains available only when a replacement
has a strictly higher tip. Desktop fixes tip to zero and rejects any accepted
response whose decision kind is `replace`.
