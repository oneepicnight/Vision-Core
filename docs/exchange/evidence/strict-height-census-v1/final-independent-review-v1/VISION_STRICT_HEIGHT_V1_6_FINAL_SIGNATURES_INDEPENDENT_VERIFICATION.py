#!/usr/bin/env python3
"""Read-only verifier for the Vision-Core v1.6 owner-signed census package.

This program never writes to the package and never accesses a private key.  It
verifies the frozen operator response, stable key ID, operator signature,
domain-separated census digest, repository-owner signature, canonical JSON,
and package manifest.  It deliberately does not create or approve an
independent-reviewer signature.
"""

from __future__ import annotations

import argparse
import copy
import hashlib
import json
import sys
from pathlib import Path

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey


PAYLOAD_SHA256 = "e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549"
CANONICAL_SHA256 = "40633e8ef1d1bd257d844e9791ed6eae7a9225d839034fe1c1ef69e5093c29a7"
CENSUS_DIGEST = "a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d"
FINAL_RECORD_SHA256 = "1ff8035b0e14bcb58db653f833073b5c51515ec5429ab2fa5cdae2654a282546"
PUBLIC_KEY_HEX = "7b4dd59bec4eac06c8ae0efbd59111b1c2232ce166db9a4c3a67756f32835b0b"
KEY_ID = "1c8d80fab64c62b3be40406f139f0be065eabbc5328daeca9da8076072759528"
OPERATOR_SIGNATURE_HEX = (
    "16b80844cb57d970beae225da1958a22fb194c61713e5409784875541b28d05f2"
    "08826594f029db0f85852663669ea94ab4fae7e70e544f42e204391db42c600"
)
OWNER_SIGNATURE_HEX = (
    "40595b0bb3e36bd825eb3ad28c0da89ea2628b599494c77ab67e4fef6a5fdbb1"
    "79eeb8e7a945074b81ba74678f9d9ed4ba447eac5cf7e6a35f71e822d0b8320f"
)
KEY_ID_DOMAIN = b"VISION-STRICT-ED25519-KEY-ID-V1\0"
CENSUS_DOMAIN = b"VISION_STRICT_NETWORK_CENSUS_V1\0"
USB_LIMITATION = (
    "the identified offline USB legacy copy was not mounted, hashed, or independently enumerated"
)
REVIEW_LIMITATION = (
    "a distinct independent reviewer has not yet verified the final signatures or added the "
    "required reviewer disposition/signature"
)
LOCAL_LIMITATION = (
    "local discovery searched C:\\Vision and the current user profile on the only mounted "
    "filesystem volume; owner testimony supplies the external-scope conclusion"
)


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def canonical_json(value: object) -> bytes:
    return json.dumps(
        value,
        ensure_ascii=False,
        separators=(",", ":"),
        sort_keys=True,
    ).encode("utf-8") + b"\n"


def require_canonical_json(path: Path) -> tuple[object, bytes]:
    raw = path.read_bytes()
    if raw.startswith(b"\xef\xbb\xbf"):
        raise ValueError(f"UTF-8 BOM rejected: {path.name}")
    if b"\r" in raw:
        raise ValueError(f"CR byte rejected: {path.name}")
    if not raw.endswith(b"\n") or raw.endswith(b"\n\n"):
        raise ValueError(f"exactly one terminal LF required: {path.name}")
    value = json.loads(raw.decode("utf-8", errors="strict"))
    if raw != canonical_json(value):
        raise ValueError(f"non-canonical JSON rejected: {path.name}")
    return value, raw


class Checks:
    def __init__(self) -> None:
        self.passed = 0

    def require(self, condition: bool, label: str) -> None:
        if not condition:
            raise ValueError(label)
        self.passed += 1
        print(f"PASS {self.passed:02d}: {label}")


def verify(package: Path) -> None:
    checks = Checks()
    manifest_name = "VISION_STRICT_HEIGHT_V1_6_CENSUS_OWNER_SIGNED_MANIFEST.json"
    manifest_value, _ = require_canonical_json(package / manifest_name)
    checks.require(isinstance(manifest_value, dict), "owner-signed manifest is an object")
    entries = manifest_value.get("files")
    checks.require(isinstance(entries, list), "owner-signed manifest has a files array")

    listed: set[str] = set()
    for entry in entries:
        if not isinstance(entry, dict):
            raise ValueError("manifest entry is not an object")
        name = entry.get("path")
        if not isinstance(name, str) or Path(name).name != name:
            raise ValueError(f"unsafe manifest path: {name!r}")
        if name in listed:
            raise ValueError(f"duplicate manifest path: {name}")
        listed.add(name)
        raw = (package / name).read_bytes()
        if entry.get("bytes") != len(raw) or entry.get("sha256") != sha256(raw):
            raise ValueError(f"manifest byte/hash mismatch: {name}")
    actual_files = {path.name for path in package.iterdir() if path.is_file()}
    checks.require(
        listed == actual_files - {manifest_name},
        "manifest accounts for every package file except itself",
    )
    checks.require(len(listed) >= 25, "manifest contains the complete owner-signing evidence set")

    payload_value, payload = require_canonical_json(
        package / "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json"
    )
    checks.require(isinstance(payload_value, dict), "frozen operator response is canonical JSON")
    checks.require(sha256(payload) == PAYLOAD_SHA256, "frozen operator response SHA-256 matches")
    checks.require(len(payload) == 3468, "frozen operator response byte length is 3468")

    public_key = (package / "VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.raw").read_bytes()
    checks.require(len(public_key) == 32 and public_key.hex() == PUBLIC_KEY_HEX, "raw Ed25519 public key matches")
    derived_key_id = sha256(KEY_ID_DOMAIN + public_key)
    checks.require(derived_key_id == KEY_ID, "stable key ID derivation matches")
    checks.require(
        (package / "VISION_RELEASE_AUTHORITY_ED25519_KEY_ID.txt").read_bytes()
        == KEY_ID.encode("ascii") + b"\n",
        "key ID file is lowercase hex with one LF",
    )
    spki = (package / "VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_SPKI.der").read_bytes()
    checks.require(
        spki == bytes.fromhex("302a300506032b6570032100") + public_key,
        "SPKI and raw public key agree",
    )

    operator_signature = (
        package / "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.raw"
    ).read_bytes()
    checks.require(
        len(operator_signature) == 64 and operator_signature.hex() == OPERATOR_SIGNATURE_HEX,
        "operator signature is the expected raw 64-byte Ed25519 value",
    )
    response_digest = hashlib.sha256(payload).digest()
    checks.require(
        response_digest
        == (package / "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_SHA256.raw").read_bytes(),
        "operator signature input is raw SHA-256 of the frozen response",
    )
    Ed25519PublicKey.from_public_bytes(public_key).verify(operator_signature, response_digest)
    checks.require(True, "operator signature verifies")

    unsigned_value, unsigned = require_canonical_json(
        package / "VISION_STRICT_HEIGHT_V1_6_CENSUS_CANONICAL_WITHOUT_SIGNATURES.json"
    )
    checks.require(isinstance(unsigned_value, dict), "census signature input is canonical JSON")
    checks.require("signatures" not in unsigned_value, "census signature input omits top-level signatures")
    checks.require(len(unsigned) == 8992 and sha256(unsigned) == CANONICAL_SHA256, "census signature-input bytes and SHA-256 match")
    digest = hashlib.sha256(CENSUS_DOMAIN + unsigned).digest()
    checks.require(digest.hex() == CENSUS_DIGEST, "domain-separated census digest matches")
    checks.require(
        digest == (package / "VISION_STRICT_HEIGHT_V1_6_CENSUS_DOMAIN_SEPARATED_SHA256.raw").read_bytes(),
        "raw census digest file matches",
    )

    final_value, final_bytes = require_canonical_json(
        package / "VISION_STRICT_HEIGHT_V1_6_CENSUS_FINAL_OWNER_SIGNED.json"
    )
    checks.require(isinstance(final_value, dict), "owner-signed census is canonical JSON")
    checks.require(len(final_bytes) == 9550 and sha256(final_bytes) == FINAL_RECORD_SHA256, "owner-signed census bytes and SHA-256 match")
    signatures = final_value.get("signatures")
    checks.require(isinstance(signatures, list) and len(signatures) == 1, "exactly one repository-owner signature is present")
    without_signatures = copy.deepcopy(final_value)
    del without_signatures["signatures"]
    checks.require(canonical_json(without_signatures) == unsigned, "removing top-level signatures reproduces exact signed bytes")

    owner_entry = signatures[0]
    checks.require(
        isinstance(owner_entry, dict)
        and owner_entry.get("role") == "repository-owner/release-authority"
        and owner_entry.get("key_id") == KEY_ID
        and owner_entry.get("signature") == OWNER_SIGNATURE_HEX,
        "repository-owner signature object matches the accepted contract",
    )
    owner_signature = (
        package / "VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNATURE.raw"
    ).read_bytes()
    checks.require(
        len(owner_signature) == 64 and owner_signature.hex() == OWNER_SIGNATURE_HEX,
        "repository-owner detached signature is raw 64-byte Ed25519",
    )
    Ed25519PublicKey.from_public_bytes(public_key).verify(owner_signature, digest)
    checks.require(True, "repository-owner signature verifies")

    operators = unsigned_value.get("operators")
    checks.require(
        isinstance(operators, list)
        and len(operators) == 1
        and operators[0].get("operator_id") == "repository-owner-primary"
        and operators[0].get("signature_status") == "VERIFIED",
        "sole-owner operator roster and verified state are unchanged",
    )
    checks.require(
        unsigned_value.get("repository_owner_key_id") == KEY_ID,
        "recorded repository-owner key ID matches",
    )
    checks.require(
        unsigned_value.get("conclusion")
        == "SUPPORTED_NO_AUTHORITATIVE_POST_GENESIS_MODERN_CORE_PRODUCTION_LINEAGE_FOUND",
        "frozen census conclusion is unchanged",
    )
    checks.require(
        unsigned_value.get("limitations") == [USB_LIMITATION, REVIEW_LIMITATION, LOCAL_LIMITATION],
        "all three frozen limitations, including the unmounted USB limitation, are unchanged",
    )
    databases = unsigned_value.get("databases")
    checks.require(
        isinstance(databases, list)
        and all(item.get("has_ever_represented_user_value") is False for item in databases)
        and all(item.get("opened") is False for item in databases),
        "database summary retains no-user-value and not-opened conclusions",
    )
    checks.require(
        unsigned_value.get("unknown_items") == []
        and unsigned_value.get("unreachable_or_nonresponding_people") == [],
        "unknown-item and nonresponding-person arrays remain empty",
    )

    print(f"RESULT: {checks.passed} PASS / 0 FAIL")
    print(f"public_key_raw_hex={public_key.hex()}")
    print(f"key_id={derived_key_id}")
    print(f"operator_signature_raw_hex={operator_signature.hex()}")
    print(f"owner_signature_raw_hex={owner_signature.hex()}")
    print(f"canonical_without_signatures_sha256={sha256(unsigned)}")
    print(f"census_domain_separated_sha256={digest.hex()}")
    print(f"final_owner_signed_sha256={sha256(final_bytes)}")
    print("independent_reviewer_signature=ABSENT")
    print("SH16-005=OPEN")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--package-dir", type=Path, required=True)
    args = parser.parse_args()
    try:
        package = args.package_dir.resolve()
        if sys.platform == "win32" and not str(package).startswith("\\\\?\\"):
            package = Path("\\\\?\\" + str(package))
        verify(package)
    except Exception as error:
        print(f"FAIL: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
