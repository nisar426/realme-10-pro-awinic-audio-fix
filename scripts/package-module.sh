#!/usr/bin/env bash
# Reproducibly build and verify aw87xxx_firmware-v1.0.zip from a locally supplied
# and verified aw87xxx_acf.bin file.
#
# Usage: ./scripts/package-module.sh [path/to/aw87xxx_acf.bin] [output_dir]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

ACF_SRC="${1:-$REPO_ROOT/firmware/aw87xxx_acf.bin}"
OUT_DIR="${2:-$REPO_ROOT/releases}"
MODULE_PROP="$REPO_ROOT/modules/aw87xxx_firmware/module.prop"
OUT_ZIP="$OUT_DIR/aw87xxx_firmware-v1.0.zip"

EXPECTED_SIZE=2340
EXPECTED_SHA256="a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b"

command -v zip >/dev/null 2>&1 || { echo "ERROR: zip command is required" >&2; exit 1; }
command -v unzip >/dev/null 2>&1 || { echo "ERROR: unzip command is required" >&2; exit 1; }

[ -f "$MODULE_PROP" ] || { echo "ERROR: Missing $MODULE_PROP" >&2; exit 1; }
[ -f "$ACF_SRC" ] || {
  echo "ERROR: Missing $ACF_SRC" >&2
  echo "Extract it first with ./scripts/extract-acf-from-ota.sh <path-to-ota.zip>" >&2
  exit 1
}

ACTUAL_SIZE=$(wc -c < "$ACF_SRC" | tr -d '[:space:]')
ACTUAL_SHA256=$(sha256sum "$ACF_SRC" | awk '{print $1}')

if [ "$ACTUAL_SIZE" -ne "$EXPECTED_SIZE" ] || [ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]; then
  echo "ERROR: Refusing to package unverified ACF binary!" >&2
  echo "  Size:   $ACTUAL_SIZE (expected $EXPECTED_SIZE)" >&2
  echo "  SHA256: $ACTUAL_SHA256 (expected $EXPECTED_SHA256)" >&2
  exit 1
fi

STAGE="$(mktemp -d)"
cleanup() {
  rm -rf "$STAGE"
}
trap cleanup EXIT

mkdir -p "$STAGE/system/odm/firmware"
cp "$MODULE_PROP" "$STAGE/module.prop"
cp "$ACF_SRC" "$STAGE/system/odm/firmware/aw87xxx_acf.bin"
chmod 0755 "$STAGE/system" "$STAGE/system/odm" "$STAGE/system/odm/firmware"
chmod 0644 "$STAGE/module.prop" "$STAGE/system/odm/firmware/aw87xxx_acf.bin"

mkdir -p "$OUT_DIR"
rm -f "$OUT_ZIP" "$OUT_ZIP.sha256"

(cd "$STAGE" && zip -r "$OUT_ZIP" module.prop system/) >/dev/null

echo "Testing ZIP integrity..."
unzip -t "$OUT_ZIP"

echo "Verifying ZIP contents (only module.prop and system/odm/firmware/aw87xxx_acf.bin)..."
unzip -l "$OUT_ZIP"

PACKAGED_SHA256=$(unzip -p "$OUT_ZIP" system/odm/firmware/aw87xxx_acf.bin | sha256sum | awk '{print $1}')
if [ "$PACKAGED_SHA256" != "$EXPECTED_SHA256" ]; then
  echo "ERROR: Packaged ACF SHA-256 mismatch!" >&2
  exit 1
fi

(cd "$OUT_DIR" && sha256sum "$(basename "$OUT_ZIP")" > "$(basename "$OUT_ZIP").sha256")
echo "PASS: Created $OUT_ZIP and $OUT_ZIP.sha256"
cat "$OUT_ZIP.sha256"
