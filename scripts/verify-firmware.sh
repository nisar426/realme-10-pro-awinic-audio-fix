#!/usr/bin/env bash
# Read-only verification of a local or staged aw87xxx_acf.bin file.
# Usage: ./scripts/verify-firmware.sh [path/to/aw87xxx_acf.bin]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET="${1:-$REPO_ROOT/firmware/aw87xxx_acf.bin}"

EXPECTED_SIZE=2340
EXPECTED_SHA256="a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b"

if [ ! -f "$TARGET" ]; then
  echo "FAIL: File not found: $TARGET" >&2
  exit 1
fi

if [ ! -r "$TARGET" ]; then
  echo "FAIL: File is not readable: $TARGET" >&2
  exit 1
fi

ACTUAL_SIZE=$(wc -c < "$TARGET" | tr -d '[:space:]')
ACTUAL_SHA256=$(sha256sum "$TARGET" | awk '{print $1}')
PERMS=$(stat -c '%a' "$TARGET" 2>/dev/null || ls -l "$TARGET" | awk '{print $1}')

echo "File:   $TARGET"
echo "Perms:  $PERMS"
echo "Size:   $ACTUAL_SIZE bytes (expected: $EXPECTED_SIZE)"
echo "SHA256: $ACTUAL_SHA256"

if [ "$ACTUAL_SIZE" -ne "$EXPECTED_SIZE" ]; then
  echo "FAIL: Unexpected file size ($ACTUAL_SIZE != $EXPECTED_SIZE)" >&2
  exit 1
fi

if [ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]; then
  echo "FAIL: SHA-256 mismatch!" >&2
  echo "  Expected: $EXPECTED_SHA256" >&2
  echo "  Actual:   $ACTUAL_SHA256" >&2
  exit 1
fi

case "$TARGET" in
  */odm/firmware/aw87xxx_acf.bin|*/firmware/aw87xxx_acf.bin)
    echo "Path check: OK ($TARGET)"
    ;;
  *)
    echo "NOTE: File is valid, but remember module placement must be system/odm/firmware/aw87xxx_acf.bin"
    ;;
esac

echo "PASS: aw87xxx_acf.bin matches expected RMX3660 stock firmware."
