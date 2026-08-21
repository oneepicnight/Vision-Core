#!/usr/bin/env python3
"""Assemble and verify the Vision-Core v1.6 census owner-signing package.

This tool handles public material only. It never reads a private key or a
passphrase. The census signature input is the raw 32-byte SHA-256 digest of:

    b"VISION_STRICT_NETWORK_CENSUS_V1\0" + canonical_json_without_signatures

"without signatures" means the top-level ``signatures`` member is absent.
Operator-response signatures remain in the record and are therefore bound by
the census digest.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import sys
from pathlib import Path

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey


PAYLOAD_SHA256 = "e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549"
KEY_ID_DOMAIN = b"VISION-STRICT-ED25519-KEY-ID-V1\0"
CENSUS_DOMAIN = b"VISION_STRICT_NETWORK_CENSUS_V1\0"
CONCLUSION = "SUPPORTED_NO_AUTHORITATIVE_POST_GENESIS_MODERN_CORE_PRODUCTION_LINEAGE_FOUND"
USB_LIMITATION = (
    "the identified offline USB legacy copy was not mounted, hashed, or independently enumerated"
)
LOCAL_DISCOVERY_LIMITATION = (
    "local discovery searched C:\\Vision and the current user profile on the only mounted "
    "filesystem volume; owner testimony supplies the external-scope conclusion"
)
FINAL_REVIEW_LIMITATION = (
    "a distinct independent reviewer has not yet verified the final signatures or added the "
    "required reviewer disposition/signature"
)

PUBLIC_FILES = (
    "VISION_RELEASE_AUTHORITY_ED25519_KEY_ID.txt",
    "VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.hex",
    "VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.raw",
    "VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_SPKI.der",
    "VISION_STRICT_HEIGHT_V1_6_OFFLINE_OWNER_KEY_CEREMONY.sh",
    "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_PUBLIC_MANIFEST.sha256",
    "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json",
    "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_SHA256.raw",
    "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.hex",
    "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.raw",
    "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNING_TRANSCRIPT.txt",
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
        raise ValueError(f"UTF-8 BOM rejected: {path}")
    if b"\r" in raw:
        raise ValueError(f"CR byte rejected: {path}")
    if not raw.endswith(b"\n") or raw.endswith(b"\n\n"):
        raise ValueError(f"exactly one terminal LF required: {path}")
    value = json.loads(raw.decode("utf-8", errors="strict"))
    if raw != canonical_json(value):
        raise ValueError(f"non-canonical JSON rejected: {path}")
    return value, raw


def require_public_material(public_dir: Path) -> dict[str, bytes]:
    material = {name: (public_dir / name).read_bytes() for name in PUBLIC_FILES}

    payload = material["VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json"]
    if sha256(payload) != PAYLOAD_SHA256:
        raise ValueError("frozen operator-response payload hash mismatch")
    parsed = json.loads(payload.decode("utf-8", errors="strict"))
    if payload != canonical_json(parsed):
        raise ValueError("frozen operator-response payload is not canonical LF JSON")

    public_key = material["VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.raw"]
    if len(public_key) != 32:
        raise ValueError("Ed25519 raw public key must be 32 bytes")
    spki = material["VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_SPKI.der"]
    if spki != bytes.fromhex("302a300506032b6570032100") + public_key:
        raise ValueError("Ed25519 SPKI/raw public-key mismatch")
    if material["VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.hex"] != (
        public_key.hex().encode("ascii") + b"\n"
    ):
        raise ValueError("public-key hex/raw mismatch")

    key_id = sha256(KEY_ID_DOMAIN + public_key)
    if material["VISION_RELEASE_AUTHORITY_ED25519_KEY_ID.txt"] != (
        key_id.encode("ascii") + b"\n"
    ):
        raise ValueError("stable key ID derivation mismatch")

    response_digest = material[
        "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_SHA256.raw"
    ]
    if response_digest != hashlib.sha256(payload).digest():
        raise ValueError("operator-response raw digest mismatch")
    operator_signature = material[
        "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.raw"
    ]
    if len(operator_signature) != 64:
        raise ValueError("operator signature must be raw 64-byte Ed25519")
    if material["VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.hex"] != (
        operator_signature.hex().encode("ascii") + b"\n"
    ):
        raise ValueError("operator-signature hex/raw mismatch")
    Ed25519PublicKey.from_public_bytes(public_key).verify(
        operator_signature,
        response_digest,
    )

    manifest_lines = material[
        "VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_PUBLIC_MANIFEST.sha256"
    ].decode("utf-8", errors="strict").splitlines()
    for line in manifest_lines:
        expected, name = line.split("  ", 1)
        if sha256(material[name]) != expected:
            raise ValueError(f"offline manifest mismatch: {name}")

    return {
        "key_id": key_id.encode("ascii"),
        "operator_signature": operator_signature,
        "public_key": public_key,
        **material,
    }


def build_unsigned_record(
    draft: dict[str, object],
    key_id: str,
    operator_signature_hex: str,
    closed_at_utc: str,
) -> dict[str, object]:
    record = json.loads(json.dumps(draft))

    if record.get("repository_owner_key_id") != "PENDING":
        raise ValueError("unexpected draft repository_owner_key_id")
    operators = record.get("operators")
    if not isinstance(operators, list) or len(operators) != 1:
        raise ValueError("expected exactly one census operator")
    operator = operators[0]
    if not isinstance(operator, dict):
        raise ValueError("operator entry must be an object")
    if operator.get("operator_id") != "repository-owner-primary":
        raise ValueError("unexpected operator identity")
    if operator.get("response_payload_sha256") != PAYLOAD_SHA256:
        raise ValueError("draft is not bound to the frozen operator response")
    if operator.get("signature_status") != "UNSIGNED":
        raise ValueError("unexpected draft operator signature state")
    if record.get("conclusion") != "PENDING_SIGNATURES_AND_INDEPENDENT_REVIEW":
        raise ValueError("unexpected draft conclusion")
    if record.get("closed_at_utc") is not None:
        raise ValueError("unexpected draft closure time")
    if record.get("signatures") != []:
        raise ValueError("unexpected draft signatures array")

    limitations = record.get("limitations")
    if not isinstance(limitations, list):
        raise ValueError("draft limitations must be an array")
    if USB_LIMITATION not in limitations:
        raise ValueError("required unmounted-USB limitation is absent")
    if LOCAL_DISCOVERY_LIMITATION not in limitations:
        raise ValueError("required local-discovery limitation is absent")

    record["closed_at_utc"] = closed_at_utc
    record["conclusion"] = CONCLUSION
    record["limitations"] = [
        USB_LIMITATION,
        FINAL_REVIEW_LIMITATION,
        LOCAL_DISCOVERY_LIMITATION,
    ]
    record["repository_owner_key_id"] = key_id
    operator["signature"] = operator_signature_hex
    operator["signature_algorithm"] = "Ed25519"
    operator["signature_encoding"] = "lowercase-hex-of-raw-64-byte-detached-signature"
    operator["signature_input"] = "raw-32-byte-sha256-of-exact-frozen-response-payload"
    operator["signature_key_id"] = key_id
    operator["signature_status"] = "VERIFIED"
    del record["signatures"]
    return record


def write_bytes(path: Path, data: bytes) -> None:
    path.write_bytes(data)


def write_package_manifest(output_dir: Path, name: str) -> None:
    entries = []
    directory = str(output_dir.resolve())
    if sys.platform == "win32" and not directory.startswith("\\\\?\\"):
        directory = "\\\\?\\" + directory
    for item in sorted(os.scandir(directory), key=lambda value: value.name):
        if not item.is_file() or item.name == name:
            continue
        raw = Path(item.path).read_bytes()
        entries.append({"bytes": len(raw), "path": item.name, "sha256": sha256(raw)})
    write_bytes(Path(directory) / name, canonical_json({"files": entries}))


def prepare(args: argparse.Namespace) -> None:
    public_dir = args.public_output.resolve()
    output_dir = args.output_dir.resolve()
    if output_dir.exists():
        raise ValueError(f"refusing to overwrite existing package directory: {output_dir}")
    output_dir.mkdir(parents=True)

    material = require_public_material(public_dir)
    draft_value, _ = require_canonical_json(args.draft.resolve())
    if not isinstance(draft_value, dict):
        raise ValueError("census draft must be a JSON object")

    key_id = material["key_id"].decode("ascii")
    operator_signature = material["operator_signature"]
    record = build_unsigned_record(
        draft_value,
        key_id,
        operator_signature.hex(),
        args.closed_at_utc,
    )
    signature_input = canonical_json(record)
    census_digest = hashlib.sha256(CENSUS_DOMAIN + signature_input).digest()

    for name in PUBLIC_FILES:
        shutil.copyfile(public_dir / name, output_dir / name)

    key_registration = {
        "algorithm": "Ed25519",
        "key_id": key_id,
        "key_id_derivation": (
            "lowercase_hex(SHA256(UTF8(\"VISION-STRICT-ED25519-KEY-ID-V1\") || "
            "NUL || public_key_raw_32))"
        ),
        "purpose": (
            "dedicated Vision release-authority key; census signing only; "
            "not a wallet spending key"
        ),
        "public_key_encoding": "raw-32-byte",
        "public_key_raw_hex": material["public_key"].hex(),
    }
    write_bytes(
        output_dir / "VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_REGISTRATION.json",
        canonical_json(key_registration),
    )
    write_bytes(
        output_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_CANONICAL_WITHOUT_SIGNATURES.json",
        signature_input,
    )
    write_bytes(
        output_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_DOMAIN_SEPARATED_SHA256.raw",
        census_digest,
    )
    write_bytes(
        output_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_DOMAIN_SEPARATED_SHA256.hex",
        census_digest.hex().encode("ascii") + b"\n",
    )
    prepare_transcript = (
        "phase=repository-owner census signing input preparation\n"
        "canonicalization=compact UTF-8 JSON; recursively sorted object keys; exactly one LF\n"
        "without_signatures=top-level signatures member absent\n"
        "domain_separator=VISION_STRICT_NETWORK_CENSUS_V1 followed by NUL\n"
        "signature_input=raw 32-byte domain-separated SHA-256 census digest\n"
        "signature_encoding=raw 64-byte detached Ed25519\n"
        f"closed_at_utc={args.closed_at_utc}\n"
        f"public_key_raw_hex={material['public_key'].hex()}\n"
        f"key_id={key_id}\n"
        f"operator_response_sha256={PAYLOAD_SHA256}\n"
        f"operator_signature_raw_hex={operator_signature.hex()}\n"
        f"census_signature_input_sha256={sha256(signature_input)}\n"
        f"census_domain_separated_sha256={census_digest.hex()}\n"
        "independent_reviewer_signature=absent; required before SH16-005 closure\n"
        "private_key_accessed=no\n"
    ).encode("utf-8")
    write_bytes(
        output_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_OWNER_SIGNING_INPUT_TRANSCRIPT.txt",
        prepare_transcript,
    )
    write_package_manifest(
        output_dir,
        "VISION_STRICT_HEIGHT_V1_6_CENSUS_OWNER_SIGNING_INPUT_MANIFEST.json",
    )
    print(f"PREPARE_OK output={output_dir}")
    print(f"public_key={material['public_key'].hex()}")
    print(f"key_id={key_id}")
    print(f"census_digest={census_digest.hex()}")


def finalize(args: argparse.Namespace) -> None:
    package_dir = args.package_dir.resolve()
    public_key = (package_dir / "VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.raw").read_bytes()
    key_id = (package_dir / "VISION_RELEASE_AUTHORITY_ED25519_KEY_ID.txt").read_text(
        encoding="ascii"
    ).strip()
    if sha256(KEY_ID_DOMAIN + public_key) != key_id:
        raise ValueError("finalize key ID mismatch")

    record_value, signature_input = require_canonical_json(
        package_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_CANONICAL_WITHOUT_SIGNATURES.json"
    )
    if not isinstance(record_value, dict) or "signatures" in record_value:
        raise ValueError("census signature input must omit top-level signatures")
    digest = hashlib.sha256(CENSUS_DOMAIN + signature_input).digest()
    expected_digest = (
        package_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_DOMAIN_SEPARATED_SHA256.raw"
    ).read_bytes()
    if digest != expected_digest:
        raise ValueError("domain-separated census digest mismatch")

    owner_signature = args.owner_signature_raw.resolve().read_bytes()
    if len(owner_signature) != 64:
        raise ValueError("repository-owner signature must be raw 64-byte Ed25519")
    Ed25519PublicKey.from_public_bytes(public_key).verify(owner_signature, digest)

    record_value["signatures"] = [
        {
            "digest_algorithm": "SHA-256",
            "key_id": key_id,
            "role": "repository-owner/release-authority",
            "signature": owner_signature.hex(),
            "signature_algorithm": "Ed25519",
            "signature_encoding": "lowercase-hex-of-raw-64-byte-detached-signature",
            "signature_input": (
                "raw-32-byte-sha256-of-domain-separator-and-canonical-json-without-"
                "top-level-signatures"
            ),
            "signer_id": "repository-owner-primary",
        }
    ]
    final_bytes = canonical_json(record_value)
    write_bytes(
        package_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_FINAL_OWNER_SIGNED.json",
        final_bytes,
    )
    write_bytes(
        package_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNATURE.raw",
        owner_signature,
    )
    write_bytes(
        package_dir / "VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNATURE.hex",
        owner_signature.hex().encode("ascii") + b"\n",
    )
    write_package_manifest(
        package_dir,
        "VISION_STRICT_HEIGHT_V1_6_CENSUS_OWNER_SIGNED_MANIFEST.json",
    )
    print(f"FINALIZE_OK package={package_dir}")
    print(f"final_record_sha256={sha256(final_bytes)}")
    print(f"census_digest={digest.hex()}")
    print(f"owner_signature={owner_signature.hex()}")


def parser() -> argparse.ArgumentParser:
    result = argparse.ArgumentParser()
    subparsers = result.add_subparsers(dest="command", required=True)

    prepare_parser = subparsers.add_parser("prepare")
    prepare_parser.add_argument("--public-output", type=Path, required=True)
    prepare_parser.add_argument("--draft", type=Path, required=True)
    prepare_parser.add_argument("--output-dir", type=Path, required=True)
    prepare_parser.add_argument("--closed-at-utc", required=True)
    prepare_parser.set_defaults(handler=prepare)

    finalize_parser = subparsers.add_parser("finalize")
    finalize_parser.add_argument("--package-dir", type=Path, required=True)
    finalize_parser.add_argument("--owner-signature-raw", type=Path, required=True)
    finalize_parser.set_defaults(handler=finalize)
    return result


def main() -> int:
    args = parser().parse_args()
    try:
        args.handler(args)
    except Exception as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
