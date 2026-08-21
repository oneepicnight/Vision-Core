#!/usr/bin/env bash
set -euo pipefail

umask 077

PRIMARY_SERIAL='224311029D60F55A'
EXPECTED_DEVICE_BYTES='16026435072'
INPUT_LABEL='VIS-CEN-IN'
OUTPUT_LABEL='VIS-CEN-OUT'
OUTPUT_DEVICE_BYTES='67108864'
PRIMARY_MAP='vision_release_authority_primary'
PRIMARY_MOUNT='/mnt/vision-release-authority'
INPUT_MOUNT='/mnt/vision-census-signing-input'
OUTPUT_MOUNT='/mnt/vision-census-signing-output'
CANONICAL_NAME='VISION_STRICT_HEIGHT_V1_6_CENSUS_CANONICAL_WITHOUT_SIGNATURES.json'
DIGEST_NAME='VISION_STRICT_HEIGHT_V1_6_CENSUS_DOMAIN_SEPARATED_SHA256.raw'
PUBLIC_KEY_NAME='VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.raw'
KEY_ID_NAME='VISION_RELEASE_AUTHORITY_ED25519_KEY_ID.txt'
EXPECTED_CANONICAL_SHA256='40633e8ef1d1bd257d844e9791ed6eae7a9225d839034fe1c1ef69e5093c29a7'
EXPECTED_CENSUS_DIGEST='a098d91db7d8555f31dcc9b08968a2e10d9f509b77e6bcd8ece145d87a891f6d'
EXPECTED_PUBLIC_KEY_HEX='7b4dd59bec4eac06c8ae0efbd59111b1c2232ce166db9a4c3a67756f32835b0b'
EXPECTED_KEY_ID='1c8d80fab64c62b3be40406f139f0be065eabbc5328daeca9da8076072759528'

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

find_disk_by_serial() {
    local expected_serial="$1"
    local name type serial size tran vendor model
    local -a matches=()

    while read -r name type; do
        serial="$(lsblk -dn -o SERIAL "/dev/$name" | tr -d '[:space:]')"
        if [[ "$type" == 'disk' && "$serial" == "$expected_serial" ]]; then
            matches+=("/dev/$name")
        fi
    done < <(lsblk -dn -o NAME,TYPE)

    if [[ ${#matches[@]} -eq 1 ]]; then
        printf '%s\n' "${matches[0]}"
        return
    fi
    [[ ${#matches[@]} -eq 0 ]] ||
        die "expected exactly one disk with serial $expected_serial; found ${#matches[@]}"

    # Some Windows/VirtualBox enumerations omit this legacy U3 device's USB
    # serial after it has been reformatted. The host ceremony attaches only
    # the already serial-verified primary device. Fail closed unless Linux sees
    # exactly one USB disk with its exact byte size and SanDisk Cruzer identity.
    while read -r name type; do
        [[ "$type" == 'disk' ]] || continue
        size="$(blockdev --getsize64 "/dev/$name")"
        tran="$(lsblk -dn -o TRAN "/dev/$name" | tr -d '[:space:]')"
        vendor="$(lsblk -dn -o VENDOR "/dev/$name" | tr -d '[:space:]')"
        model="$(lsblk -dn -o MODEL "/dev/$name" | tr -d '[:space:]')"
        if [[ "$size" == "$EXPECTED_DEVICE_BYTES" && "$tran" == 'usb' &&
            "$vendor" == SanDisk* && "$model" == *Cruzer* ]]; then
            matches+=("/dev/$name")
        fi
    done < <(lsblk -dn -o NAME,TYPE)

    [[ ${#matches[@]} -eq 1 ]] ||
        die "guest serial unavailable and exact SanDisk Cruzer fallback matched ${#matches[@]} disks"
    printf 'WARNING: guest USB serial unavailable; using the sole host-verified SanDisk Cruzer USB by exact size and hardware identity\n' >&2
    printf '%s\n' "${matches[0]}"
}

mapping_is_open() {
    cryptsetup status "$1" >/dev/null 2>&1
}

cleanup() {
    set +e
    sync
    mountpoint -q "$PRIMARY_MOUNT" && umount "$PRIMARY_MOUNT"
    mapping_is_open "$PRIMARY_MAP" && cryptsetup close "$PRIMARY_MAP"
    mountpoint -q "$OUTPUT_MOUNT" && umount "$OUTPUT_MOUNT"
    mountpoint -q "$INPUT_MOUNT" && umount "$INPUT_MOUNT"
}

trap cleanup EXIT

[[ ${EUID:-$(id -u)} -eq 0 ]] || die 'run this signer as root'

for command_name in \
    awk blockdev cat cmp cp cryptsetup findfs head ip lsblk mkfs.vfat mount \
    mountpoint od openssl python3 sha256sum sync tail tr umount uname wc wipefs; do
    require_command "$command_name"
done

active_interfaces="$({ ip -o link show up || true; } | awk -F': ' '$2 != "lo" {print $2}')"
[[ -z "$active_interfaces" ]] ||
    die "non-loopback network interface is active: $active_interfaces"

if command -v rfkill >/dev/null 2>&1; then
    rfkill block all || die 'failed to block radio devices'
fi
swapoff -a || die 'failed to disable swap'

primary_device="$(find_disk_by_serial "$PRIMARY_SERIAL")"
primary_bytes="$(blockdev --getsize64 "$primary_device")"
[[ "$primary_bytes" == "$EXPECTED_DEVICE_BYTES" ]] ||
    die "primary size mismatch: expected $EXPECTED_DEVICE_BYTES, got $primary_bytes"

input_device="$(findfs "LABEL=$INPUT_LABEL")" || die 'public signing-input volume not found'
mkdir -p "$INPUT_MOUNT"
mountpoint -q "$INPUT_MOUNT" ||
    mount -o ro,nosuid,nodev,noexec "$input_device" "$INPUT_MOUNT"

canonical_path="$INPUT_MOUNT/$CANONICAL_NAME"
digest_path="$INPUT_MOUNT/$DIGEST_NAME"
public_key_path="$INPUT_MOUNT/$PUBLIC_KEY_NAME"
key_id_path="$INPUT_MOUNT/$KEY_ID_NAME"
for required_path in "$canonical_path" "$digest_path" "$public_key_path" "$key_id_path"; do
    [[ -f "$required_path" ]] || die "required public input not found: $required_path"
done

[[ "$(sha256sum "$canonical_path" | awk '{print $1}')" == "$EXPECTED_CANONICAL_SHA256" ]] ||
    die 'canonical census signing-input hash mismatch'
[[ "$(wc -c < "$digest_path")" -eq 32 ]] || die 'census digest is not 32 bytes'
[[ "$(od -An -tx1 -v "$digest_path" | tr -d ' \n')" == "$EXPECTED_CENSUS_DIGEST" ]] ||
    die 'census digest bytes mismatch'
[[ "$(wc -c < "$public_key_path")" -eq 32 ]] || die 'public key is not 32 bytes'
[[ "$(od -An -tx1 -v "$public_key_path" | tr -d ' \n')" == "$EXPECTED_PUBLIC_KEY_HEX" ]] ||
    die 'registered raw public key mismatch'
[[ "$(tr -d '\n' < "$key_id_path")" == "$EXPECTED_KEY_ID" ]] ||
    die 'registered key ID mismatch'

python3 - "$canonical_path" "$digest_path" <<'PY'
import hashlib
import json
import pathlib
import sys

canonical_path = pathlib.Path(sys.argv[1])
digest_path = pathlib.Path(sys.argv[2])
raw = canonical_path.read_bytes()
if raw.startswith(b"\xef\xbb\xbf"):
    raise SystemExit("canonical census input has a UTF-8 BOM")
raw.decode("utf-8", errors="strict")
if b"\r" in raw:
    raise SystemExit("canonical census input contains CR bytes")
if not raw.endswith(b"\n") or raw.endswith(b"\n\n"):
    raise SystemExit("canonical census input must end in exactly one LF")
parsed = json.loads(raw)
if "signatures" in parsed:
    raise SystemExit("canonical census input must omit top-level signatures")
canonical = json.dumps(
    parsed,
    ensure_ascii=False,
    separators=(",", ":"),
    sort_keys=True,
).encode("utf-8") + b"\n"
if raw != canonical:
    raise SystemExit("census signing input is not exact compact canonical JSON")
digest = hashlib.sha256(b"VISION_STRICT_NETWORK_CENSUS_V1\0" + raw).digest()
if digest != digest_path.read_bytes():
    raise SystemExit("domain-separated census digest recomputation failed")
PY

output_device=''
while read -r name type size; do
    if [[ "$type" == 'disk' && "$size" == "$OUTPUT_DEVICE_BYTES" ]]; then
        [[ -z "$output_device" ]] || die 'more than one public output disk matched'
        output_device="/dev/$name"
    fi
done < <(lsblk -dn -b -o NAME,TYPE,SIZE)
[[ -n "$output_device" ]] || die 'public output disk not found'
[[ "$output_device" != "$primary_device" ]] ||
    die 'public output disk resolved to the protected primary USB'

printf '\nVerified repository-owner census signing input:\n'
printf 'canonical_json_sha256=%s\n' "$EXPECTED_CANONICAL_SHA256"
printf 'domain_separated_census_sha256=%s\n' "$EXPECTED_CENSUS_DIGEST"
printf 'release_authority_key_id=%s\n' "$EXPECTED_KEY_ID"
printf 'The encrypted backup USB is not used in this signing step.\n'

wipefs --all --force "$output_device"
mkfs.vfat -F 16 -n "$OUTPUT_LABEL" "$output_device"
mkdir -p "$OUTPUT_MOUNT"
mount -o rw,nosuid,nodev,noexec "$output_device" "$OUTPUT_MOUNT"

cp "$canonical_path" "$OUTPUT_MOUNT/$CANONICAL_NAME"
cp "$digest_path" "$OUTPUT_MOUNT/$DIGEST_NAME"
cp "$public_key_path" "$OUTPUT_MOUNT/$PUBLIC_KEY_NAME"
cp "$key_id_path" "$OUTPUT_MOUNT/$KEY_ID_NAME"
cp "$INPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OFFLINE_CENSUS_OWNER_SIGNING.sh" \
    "$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OFFLINE_CENSUS_OWNER_SIGNING.sh"

printf '\nUnlock the PRIMARY VISION-RELEASE-AUTHORITY drive.\n'
cryptsetup open "$primary_device" "$PRIMARY_MAP"
mkdir -p "$PRIMARY_MOUNT"
mount -o ro,nosuid,nodev,noexec "/dev/mapper/$PRIMARY_MAP" "$PRIMARY_MOUNT"

private_key="$PRIMARY_MOUNT/private/VISION_RELEASE_AUTHORITY_ED25519_PRIVATE_KEY.pem"
[[ -f "$private_key" ]] || die 'encrypted Vision release-authority private key not found'

derived_public_pem="$OUTPUT_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_DERIVED.pem"
derived_public_der="$OUTPUT_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_DERIVED_SPKI.der"
derived_public_raw="$OUTPUT_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_DERIVED.raw"

printf '\nEnter the encrypted private-key-file passphrase to verify the registered public key.\n'
openssl pkey -in "$private_key" -pubout -out "$derived_public_pem"
openssl pkey -pubin -in "$derived_public_pem" -outform DER -out "$derived_public_der"
[[ "$(wc -c < "$derived_public_der")" -eq 44 ]] || die 'unexpected derived Ed25519 SPKI length'
[[ "$(head -c 12 "$derived_public_der" | od -An -tx1 -v | tr -d ' \n')" == \
    '302a300506032b6570032100' ]] || die 'unexpected derived Ed25519 SPKI prefix'
tail -c 32 "$derived_public_der" > "$derived_public_raw"
cmp -s "$derived_public_raw" "$public_key_path" ||
    die 'private key does not match the registered raw public key'

owner_signature_raw="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNATURE.raw"
owner_signature_hex="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNATURE.hex"

printf '\nRe-enter the private-key-file passphrase to sign the frozen census digest.\n'
openssl pkeyutl \
    -sign \
    -inkey "$private_key" \
    -rawin \
    -in "$digest_path" \
    -out "$owner_signature_raw"
[[ "$(wc -c < "$owner_signature_raw")" -eq 64 ]] ||
    die 'repository-owner signature is not raw 64-byte Ed25519'
openssl pkeyutl \
    -verify \
    -pubin \
    -inkey "$derived_public_pem" \
    -rawin \
    -in "$digest_path" \
    -sigfile "$owner_signature_raw" >/dev/null ||
    die 'repository-owner census signature verification failed'
od -An -tx1 -v "$owner_signature_raw" | tr -d ' \n' > "$owner_signature_hex"
printf '\n' >> "$owner_signature_hex"

transcript="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNING_TRANSCRIPT.txt"
manifest="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_PUBLIC_MANIFEST.sha256"
{
    printf 'ceremony=Vision-Core v1.6 repository-owner census signing\n'
    printf 'signing_environment=dedicated offline VirtualBox VM on Windows host; owner acknowledged host/hypervisor exposure\n'
    printf 'network_interfaces_active=loopback-only\n'
    printf 'backup_usb_attached=no\n'
    printf 'signature_encoding=raw 64-byte detached Ed25519\n'
    printf 'signature_input=raw 32-byte domain-separated census SHA-256 digest\n'
    printf 'without_signatures=top-level signatures member absent\n'
    printf 'canonical_json_sha256=%s\n' "$EXPECTED_CANONICAL_SHA256"
    printf 'census_domain_separated_sha256=%s\n' "$EXPECTED_CENSUS_DIGEST"
    printf 'public_key_raw_hex=%s\n' "$EXPECTED_PUBLIC_KEY_HEX"
    printf 'key_id=%s\n' "$EXPECTED_KEY_ID"
    printf 'repository_owner_signature_raw_hex='
    tr -d '\n' < "$owner_signature_hex"
    printf '\nopenssl_version='
    openssl version
    printf 'cryptsetup_version='
    cryptsetup --version
    printf 'kernel='
    uname -srmo
    printf 'private_key_exported=no\n'
} > "$transcript"

(
    cd "$OUTPUT_MOUNT"
    sha256sum \
        "$CANONICAL_NAME" \
        "$DIGEST_NAME" \
        "$PUBLIC_KEY_NAME" \
        "$KEY_ID_NAME" \
        'VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_DERIVED.pem' \
        'VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_DERIVED_SPKI.der' \
        'VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_DERIVED.raw' \
        'VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNATURE.raw' \
        'VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNATURE.hex' \
        'VISION_STRICT_HEIGHT_V1_6_CENSUS_REPOSITORY_OWNER_SIGNING_TRANSCRIPT.txt' \
        'VISION_STRICT_HEIGHT_V1_6_OFFLINE_CENSUS_OWNER_SIGNING.sh' \
        > "$(basename "$manifest")"
)

sync
printf '\nSUCCESS: repository-owner census signature and public verification evidence are on %s.\n' "$OUTPUT_LABEL"
printf 'The encrypted private drive will now be unmounted and locked. Power off the VM afterward.\n'
