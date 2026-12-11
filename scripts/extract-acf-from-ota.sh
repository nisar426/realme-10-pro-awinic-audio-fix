#!/usr/bin/env bash
# Extract odm/firmware/aw87xxx_acf.bin locally from a Realme RMX3660 stock OTA ZIP
# (or directly from an already-dumped odm.img) and verify its SHA-256.
# Never flashes or modifies the phone.
#
# Usage:
#   ./scripts/extract-acf-from-ota.sh /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip [output_path]
#   ./scripts/extract-acf-from-ota.sh /path/to/odm.img [output_path]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INPUT_PATH="${1:-}"
OUTPUT_PATH="${2:-$REPO_ROOT/firmware/aw87xxx_acf.bin}"

EXPECTED_SIZE=2340
EXPECTED_SHA256="a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b"

if [ -z "$INPUT_PATH" ] || [ ! -f "$INPUT_PATH" ]; then
  echo "Usage: $0 <path-to-stock-ota.zip | path-to-odm.img> [output-acf-path]" >&2
  exit 1
fi

WORKDIR="$(mktemp -d)"
cleanup() {
  rm -rf "$WORKDIR"
}
trap cleanup EXIT

ODM_IMG=""

case "$INPUT_PATH" in
  *.zip|*.ZIP)
    command -v unzip >/dev/null 2>&1 || { echo "ERROR: unzip is required" >&2; exit 1; }
    command -v payload-dumper-go >/dev/null 2>&1 || {
      echo "ERROR: payload-dumper-go not found in PATH" >&2
      exit 1
    }
    echo "[1/3] Checking OTA metadata..."
    unzip -p "$INPUT_PATH" META-INF/com/android/metadata | grep -E 'product_name|pre-device|ota-id|version_name|post-build-incremental' || true
    echo "[2/3] Extracting payload.bin and dumping odm partition (this may take a minute)..."
    unzip -j "$INPUT_PATH" payload.bin -d "$WORKDIR/payload" >/dev/null
    mkdir -p "$WORKDIR/partitions"
    payload-dumper-go -partitions odm -output "$WORKDIR/partitions" "$WORKDIR/payload/payload.bin"
    ODM_IMG="$WORKDIR/partitions/odm.img"
    ;;
  *.img|*.IMG)
    ODM_IMG="$INPUT_PATH"
    ;;
  *)
    echo "ERROR: Unsupported input file type (expected .zip OTA or .img): $INPUT_PATH" >&2
    exit 1
    ;;
esac

[ -f "$ODM_IMG" ] || { echo "ERROR: odm.img not found at $ODM_IMG" >&2; exit 1; }

echo "[3/3] Extracting firmware/aw87xxx_acf.bin from odm.img..."
mkdir -p "$WORKDIR/odm_root"
ACF_CANDIDATE=""

if command -v fsck.erofs >/dev/null 2>&1; then
  fsck.erofs --extract="$WORKDIR/odm_root" "$ODM_IMG" >/dev/null
  ACF_CANDIDATE="$WORKDIR/odm_root/firmware/aw87xxx_acf.bin"
elif command -v extract.erofs >/dev/null 2>&1; then
  extract.erofs -i "$ODM_IMG" -o "$WORKDIR/odm_root" -x >/dev/null
  ACF_CANDIDATE="$(find "$WORKDIR/odm_root" -type f -name 'aw87xxx_acf.bin' | head -n 1 || true)"
elif command -v 7z >/dev/null 2>&1; then
  7z x "$ODM_IMG" -o"$WORKDIR/odm_root" "firmware/aw87xxx_acf.bin" -y >/dev/null || true
  ACF_CANDIDATE="$(find "$WORKDIR/odm_root" -type f -name 'aw87xxx_acf.bin' | head -n 1 || true)"
else
  echo "ERROR: Install erofs-utils (fsck.erofs / extract.erofs) or p7zip-full (7z), or mount odm.img read-only manually." >&2
  exit 1
fi

if [ -z "$ACF_CANDIDATE" ] || [ ! -f "$ACF_CANDIDATE" ]; then
  echo "ERROR: firmware/aw87xxx_acf.bin not found inside $ODM_IMG" >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT_PATH")"
cp "$ACF_CANDIDATE" "$OUTPUT_PATH"
chmod 0644 "$OUTPUT_PATH"

ACTUAL_SIZE=$(wc -c < "$OUTPUT_PATH" | tr -d '[:space:]')
ACTUAL_SHA256=$(sha256sum "$OUTPUT_PATH" | awk '{print $1}')

echo "Extracted: $OUTPUT_PATH"
echo "Size:      $ACTUAL_SIZE bytes (expected: $EXPECTED_SIZE)"
echo "SHA-256:   $ACTUAL_SHA256"

if [ "$ACTUAL_SIZE" -ne "$EXPECTED_SIZE" ] || [ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]; then
  echo "WARNING: Extracted file does not match verified RMX3660_14.0.0.901(EX01) ACF checksum!" >&2
  exit 1
fi

echo "PASS: Verified aw87xxx_acf.bin extracted successfully."
