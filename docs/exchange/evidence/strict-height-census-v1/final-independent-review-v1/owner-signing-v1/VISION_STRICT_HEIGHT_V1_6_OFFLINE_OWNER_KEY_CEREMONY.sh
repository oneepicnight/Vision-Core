#!/usr/bin/env bash
set -euo pipefail

umask 077

PRIMARY_SERIAL='224311029D60F55A'
BACKUP_SERIAL='087671057ED11D30'
EXPECTED_DEVICE_BYTES='16026435072'
INPUT_LABEL='VISION_CEREMONY'
OUTPUT_LABEL='VIS-PUB-OUT'
OUTPUT_DEVICE_BYTES='67108864'
PAYLOAD_NAME='VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_PAYLOAD.json'
PAYLOAD_SHA256='e5a6e9e07e7ab048f2ec4da8457e4bcab41ab6f4202e4981d2be7571af212549'
PRIMARY_MAP='vision_release_authority_primary'
BACKUP_MAP='vision_release_authority_backup'
PRIMARY_MOUNT='/mnt/vision-release-authority'
BACKUP_MOUNT='/mnt/vision-release-authority-backup'
INPUT_MOUNT='/mnt/vision-ceremony-input'
OUTPUT_MOUNT='/mnt/vision-ceremony-output'

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

find_disk_by_serial() {
    local expected_serial="$1"
    local name type serial
    local -a matches=()

    while read -r name type serial; do
        if [[ "$type" == 'disk' && "$serial" == "$expected_serial" ]]; then
            matches+=("/dev/$name")
        fi
    done < <(lsblk -dn -o NAME,TYPE,SERIAL)

    [[ ${#matches[@]} -eq 1 ]] ||
        die "expected exactly one disk with serial $expected_serial; found ${#matches[@]}"
    printf '%s\n' "${matches[0]}"
}

mapping_is_open() {
    cryptsetup status "$1" >/dev/null 2>&1
}

cleanup_private_storage() {
    set +e
    sync
    mountpoint -q "$PRIMARY_MOUNT" && umount "$PRIMARY_MOUNT"
    mountpoint -q "$BACKUP_MOUNT" && umount "$BACKUP_MOUNT"
    mapping_is_open "$PRIMARY_MAP" && cryptsetup close "$PRIMARY_MAP"
    mapping_is_open "$BACKUP_MAP" && cryptsetup close "$BACKUP_MAP"
    mountpoint -q "$OUTPUT_MOUNT" && umount "$OUTPUT_MOUNT"
    mountpoint -q "$INPUT_MOUNT" && umount "$INPUT_MOUNT"
}

trap cleanup_private_storage EXIT

[[ ${EUID:-$(id -u)} -eq 0 ]] || die 'run this ceremony as root'

for command_name in \
    awk blockdev cat cmp cp cryptsetup findfs grep head install ip lsblk \
    mkfs.ext4 mkfs.vfat mount mountpoint od openssl python3 sha256sum sync \
    tail tr umount uname wc wipefs; do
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
backup_device="$(find_disk_by_serial "$BACKUP_SERIAL")"
[[ "$primary_device" != "$backup_device" ]] || die 'primary and backup resolved to the same device'

primary_bytes="$(blockdev --getsize64 "$primary_device")"
backup_bytes="$(blockdev --getsize64 "$backup_device")"
[[ "$primary_bytes" == "$EXPECTED_DEVICE_BYTES" ]] ||
    die "primary size mismatch: expected $EXPECTED_DEVICE_BYTES, got $primary_bytes"
[[ "$backup_bytes" == "$EXPECTED_DEVICE_BYTES" ]] ||
    die "backup size mismatch: expected $EXPECTED_DEVICE_BYTES, got $backup_bytes"

input_device="$(findfs "LABEL=$INPUT_LABEL")" || die 'public input volume not found'
mkdir -p "$INPUT_MOUNT"
mountpoint -q "$INPUT_MOUNT" ||
    mount -o ro,nosuid,nodev,noexec "$input_device" "$INPUT_MOUNT"

payload_path="$INPUT_MOUNT/$PAYLOAD_NAME"
[[ -f "$payload_path" ]] || die "frozen payload not found: $payload_path"

actual_payload_sha256="$(sha256sum "$payload_path" | awk '{print $1}')"
[[ "$actual_payload_sha256" == "$PAYLOAD_SHA256" ]] ||
    die "frozen payload SHA-256 mismatch: $actual_payload_sha256"

python3 - "$payload_path" <<'PY'
import json
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
raw = path.read_bytes()
if raw.startswith(b"\xef\xbb\xbf"):
    raise SystemExit("payload has a UTF-8 BOM")
raw.decode("utf-8", errors="strict")
if b"\r" in raw:
    raise SystemExit("payload contains CR bytes")
if not raw.endswith(b"\n") or raw.endswith(b"\n\n"):
    raise SystemExit("payload must end in exactly one LF")
parsed = json.loads(raw)
canonical = json.dumps(
    parsed,
    ensure_ascii=False,
    separators=(",", ":"),
    sort_keys=True,
).encode("utf-8") + b"\n"
if raw != canonical:
    raise SystemExit("payload is not exact compact canonical JSON")
PY

printf '\nVerified destructive targets:\n'
lsblk -dn -o NAME,MODEL,SERIAL,SIZE,TRAN "$primary_device" "$backup_device"
printf '\nThis will permanently erase both listed USB disks.\n'
printf 'Type exactly ERASE BOTH RELEASE AUTHORITY DRIVES to continue: '
read -r destructive_confirmation
[[ "$destructive_confirmation" == 'ERASE BOTH RELEASE AUTHORITY DRIVES' ]] ||
    die 'destructive confirmation did not match'

output_device=''
while read -r name type size; do
    if [[ "$type" == 'disk' && "$size" == "$OUTPUT_DEVICE_BYTES" ]]; then
        [[ -z "$output_device" ]] || die 'more than one public output disk matched'
        output_device="/dev/$name"
    fi
done < <(lsblk -dn -b -o NAME,TYPE,SIZE)
[[ -n "$output_device" ]] || die 'public output disk not found'
[[ "$output_device" != "$primary_device" && "$output_device" != "$backup_device" ]] ||
    die 'public output disk resolved to a protected USB disk'

wipefs --all --force "$output_device"
mkfs.vfat -F 16 -n "$OUTPUT_LABEL" "$output_device"
mkdir -p "$OUTPUT_MOUNT"
mount -o rw,nosuid,nodev,noexec "$output_device" "$OUTPUT_MOUNT"
cp "$payload_path" "$OUTPUT_MOUNT/$PAYLOAD_NAME"
cp "$INPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OFFLINE_OWNER_KEY_CEREMONY.sh" \
    "$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OFFLINE_OWNER_KEY_CEREMONY.sh"

wipefs --all --force "$primary_device"
wipefs --all --force "$backup_device"

printf '\nCreate the PRIMARY LUKS2 passphrase. It is entered directly into Linux.\n'
cryptsetup luksFormat \
    --type luks2 \
    --label 'VISION-RELEASE-AUTHORITY' \
    --verify-passphrase \
    "$primary_device"

printf '\nCreate a separately protected BACKUP LUKS2 passphrase.\n'
cryptsetup luksFormat \
    --type luks2 \
    --label 'VISION-RELEASE-AUTHORITY-BACKUP' \
    --verify-passphrase \
    "$backup_device"

printf '\nUnlock the PRIMARY drive.\n'
cryptsetup open "$primary_device" "$PRIMARY_MAP"
printf '\nUnlock the BACKUP drive.\n'
cryptsetup open "$backup_device" "$BACKUP_MAP"

mkfs.ext4 -F -L 'VISION-REL-AUTH' "/dev/mapper/$PRIMARY_MAP"
mkfs.ext4 -F -L 'VISION-REL-BAK' "/dev/mapper/$BACKUP_MAP"

mkdir -p "$PRIMARY_MOUNT" "$BACKUP_MOUNT"
mount -o rw,nosuid,nodev,noexec "/dev/mapper/$PRIMARY_MAP" "$PRIMARY_MOUNT"
mount -o rw,nosuid,nodev,noexec "/dev/mapper/$BACKUP_MAP" "$BACKUP_MOUNT"

primary_private_dir="$PRIMARY_MOUNT/private"
backup_private_dir="$BACKUP_MOUNT/private"
mkdir -p "$primary_private_dir" "$backup_private_dir"
chmod 700 "$primary_private_dir" "$backup_private_dir"

private_key="$primary_private_dir/VISION_RELEASE_AUTHORITY_ED25519_PRIVATE_KEY.pem"
backup_private_key="$backup_private_dir/VISION_RELEASE_AUTHORITY_ED25519_PRIVATE_KEY.pem"
primary_public_key="$PRIMARY_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.pem"

printf '\nCreate the encrypted Ed25519 private-key-file passphrase.\n'
printf 'This is distinct from the two LUKS unlock passphrases.\n'
openssl genpkey -algorithm ED25519 -aes-256-cbc -out "$private_key"
chmod 600 "$private_key"

printf '\nRe-enter the private-key-file passphrase to derive the public key.\n'
openssl pkey -in "$private_key" -pubout -out "$primary_public_key"
chmod 644 "$primary_public_key"

install -m 600 "$private_key" "$backup_private_key"
cmp -s "$private_key" "$backup_private_key" || die 'protected backup copy mismatch'
install -m 644 "$primary_public_key" \
    "$BACKUP_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.pem"

public_spki_der="$OUTPUT_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_SPKI.der"
public_key_raw="$OUTPUT_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.raw"
public_key_hex="$OUTPUT_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.hex"
key_id_file="$OUTPUT_MOUNT/VISION_RELEASE_AUTHORITY_ED25519_KEY_ID.txt"
operator_digest_raw="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_SHA256.raw"
operator_signature_raw="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.raw"
operator_signature_hex="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.hex"
transcript="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNING_TRANSCRIPT.txt"
manifest="$OUTPUT_MOUNT/VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_PUBLIC_MANIFEST.sha256"

openssl pkey -pubin -in "$primary_public_key" -outform DER -out "$public_spki_der"
[[ "$(wc -c < "$public_spki_der")" -eq 44 ]] || die 'unexpected Ed25519 SPKI length'
spki_prefix="$(head -c 12 "$public_spki_der" | od -An -tx1 -v | tr -d ' \n')"
[[ "$spki_prefix" == '302a300506032b6570032100' ]] || die 'unexpected Ed25519 SPKI prefix'
tail -c 32 "$public_spki_der" > "$public_key_raw"
[[ "$(wc -c < "$public_key_raw")" -eq 32 ]] || die 'raw public key is not 32 bytes'
od -An -tx1 -v "$public_key_raw" | tr -d ' \n' > "$public_key_hex"
printf '\n' >> "$public_key_hex"

{
    printf 'VISION-STRICT-ED25519-KEY-ID-V1\0'
    cat "$public_key_raw"
} | sha256sum | awk '{print $1}' > "$key_id_file"

openssl dgst -sha256 -binary -out "$operator_digest_raw" "$payload_path"
[[ "$(wc -c < "$operator_digest_raw")" -eq 32 ]] || die 'operator digest is not 32 bytes'

printf '\nRe-enter the private-key-file passphrase to sign the frozen response hash.\n'
openssl pkeyutl \
    -sign \
    -inkey "$private_key" \
    -rawin \
    -in "$operator_digest_raw" \
    -out "$operator_signature_raw"
[[ "$(wc -c < "$operator_signature_raw")" -eq 64 ]] ||
    die 'detached Ed25519 signature is not 64 bytes'

openssl pkeyutl \
    -verify \
    -pubin \
    -inkey "$primary_public_key" \
    -rawin \
    -in "$operator_digest_raw" \
    -sigfile "$operator_signature_raw" >/dev/null ||
    die 'operator signature verification failed'

od -An -tx1 -v "$operator_signature_raw" | tr -d ' \n' > "$operator_signature_hex"
printf '\n' >> "$operator_signature_hex"

{
    printf 'ceremony=Vision-Core v1.6 census owner/operator signing\n'
    printf 'signature_encoding=raw 64-byte detached Ed25519\n'
    printf 'signature_input=raw 32-byte SHA-256 digest of exact frozen operator-response payload\n'
    printf 'payload_sha256=%s\n' "$actual_payload_sha256"
    printf 'public_key_raw_bytes=32\n'
    printf 'public_key_raw_hex='
    tr -d '\n' < "$public_key_hex"
    printf '\nkey_id='
    tr -d '\n' < "$key_id_file"
    printf '\noperator_signature_raw_bytes=64\n'
    printf 'operator_signature_raw_hex='
    tr -d '\n' < "$operator_signature_hex"
    printf '\nprimary_serial=%s\n' "$PRIMARY_SERIAL"
    printf 'backup_serial=%s\n' "$BACKUP_SERIAL"
    printf 'openssl_version='
    openssl version
    printf 'cryptsetup_version='
    cryptsetup --version
    printf 'kernel='
    uname -srmo
    printf 'network_interfaces_active=loopback-only\n'
    printf 'private_key_exported=no\n'
    printf 'protected_backup_verified=yes\n'
} > "$transcript"

(
    cd "$OUTPUT_MOUNT"
    sha256sum \
        "$PAYLOAD_NAME" \
        'VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY_SPKI.der' \
        'VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.raw' \
        'VISION_RELEASE_AUTHORITY_ED25519_PUBLIC_KEY.hex' \
        'VISION_RELEASE_AUTHORITY_ED25519_KEY_ID.txt' \
        'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_RESPONSE_SHA256.raw' \
        'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.raw' \
        'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNATURE.hex' \
        'VISION_STRICT_HEIGHT_V1_6_OWNER_OPERATOR_SIGNING_TRANSCRIPT.txt' \
        'VISION_STRICT_HEIGHT_V1_6_OFFLINE_OWNER_KEY_CEREMONY.sh' \
        > "$(basename "$manifest")"
)

sync
printf '\nSUCCESS: public key, key ID, detached signature, manifest, and transcript are on %s.\n' "$OUTPUT_LABEL"
printf 'The encrypted private key exists only on the two protected USB drives.\n'
printf 'The private drives will now be unmounted and locked. Power off the VM afterward.\n'
