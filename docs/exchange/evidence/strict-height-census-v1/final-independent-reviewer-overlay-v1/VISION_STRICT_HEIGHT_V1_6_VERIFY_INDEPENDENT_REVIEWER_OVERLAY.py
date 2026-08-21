#!/usr/bin/env python3
"""Read-only verifier for the final independent-reviewer overlay."""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey


EXPECTED_DIGEST = "a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d"
EXPECTED_OWNER_RECORD = "1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546"
EXPECTED_PACKAGE = "9a662baf821cf664b844f843b96c80744c0f3eccd25dde437298ebab1711c454"
KEY_DOMAIN = b"VISION-STRICT-ED25519-KEY-ID-V1\0"
PREFIX = "VISION_STRICT_HEIGHT_V1_6_INDEPENDENT_REVIEWER"


def canonical(value: object) -> bytes:
    return json.dumps(value, ensure_ascii=False, separators=(",", ":"), sort_keys=True).encode() + b"\n"


def load_canonical(path: Path) -> dict:
    raw = path.read_bytes()
    if raw.startswith(b"\xef\xbb\xbf") or b"\r" in raw or not raw.endswith(b"\n"):
        raise ValueError(f"noncanonical bytes: {path.name}")
    value = json.loads(raw.decode("utf-8", errors="strict"))
    if not isinstance(value, dict) or canonical(value) != raw:
        raise ValueError(f"noncanonical JSON: {path.name}")
    return value


def main() -> int:
    root = Path(__file__).resolve().parent
    registration = load_canonical(root / f"{PREFIX}_PUBLIC_KEY_REGISTRATION.json")
    record = load_canonical(root / f"{PREFIX}_SIGNATURE_RECORD.json")
    public_raw = (root / f"{PREFIX}_PUBLIC_KEY.raw").read_bytes()
    signature = (root / f"{PREFIX}_SIGNATURE.raw").read_bytes()
    public_hex = (root / f"{PREFIX}_PUBLIC_KEY.hex").read_text(encoding="ascii")
    key_id_text = (root / f"{PREFIX}_KEY_ID.txt").read_text(encoding="ascii")
    spki = (root / f"{PREFIX}_PUBLIC_KEY_SPKI.der").read_bytes()
    digest = bytes.fromhex(EXPECTED_DIGEST)

    assert len(public_raw) == 32
    assert public_hex == public_raw.hex() + "\n"
    key_id = hashlib.sha256(KEY_DOMAIN + public_raw).hexdigest()
    assert key_id_text == key_id + "\n"
    assert spki == bytes.fromhex("302a300506032b6570032100") + public_raw
    assert registration["public_key_raw_hex"] == public_raw.hex()
    assert registration["key_id"] == key_id
    assert registration["purpose"].endswith(EXPECTED_DIGEST)
    assert record["key_id"] == key_id
    assert record["census_domain_separated_sha256"] == EXPECTED_DIGEST
    assert record["final_owner_signed_sha256"] == EXPECTED_OWNER_RECORD
    assert record["package_manifest_sha256"] == EXPECTED_PACKAGE
    assert record["signature"] == signature.hex()
    assert len(signature) == 64
    Ed25519PublicKey.from_public_bytes(public_raw).verify(signature, digest)

    print("RESULT: REVIEWER OVERLAY PASS")
    print(f"public_key_raw_hex={public_raw.hex()}")
    print(f"key_id={key_id}")
    print(f"signature_raw_hex={signature.hex()}")
    print(f"digest={EXPECTED_DIGEST}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:
        print(f"FAIL: {error}", file=sys.stderr)
        raise SystemExit(1)
