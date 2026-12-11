#!/usr/bin/env bash
# Read-only verification of live aw87xxx_firmware installation and Awinic driver state.
# Runs from a Linux host via ADB (or directly on-device as root).
# Does NOT modify files, modules, SELinux, or reboot.

set -euo pipefail

EXPECTED_SHA256="a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b"
PASS=0

on_device() {
  [ -x /system/bin/getprop ] && [ -e /dev/block ]
}

run_target() {
  local cmd="$1"
  if on_device; then
    if [ "$(id -u)" -eq 0 ]; then
      sh -c "$cmd"
    else
      su -c "$cmd"
    fi
  else
    adb shell "su -c '$cmd'"
  fi
}

if ! on_device; then
  command -v adb >/dev/null 2>&1 || { echo "ERROR: adb not found in PATH" >&2; exit 1; }
  adb get-state >/dev/null 2>&1 || { echo "ERROR: No ADB device connected/authorized" >&2; exit 1; }
fi

echo "=== 1. Check /odm/firmware/aw87xxx_acf.bin ==="
if ! run_target 'test -f /odm/firmware/aw87xxx_acf.bin'; then
  echo "FAIL: /odm/firmware/aw87xxx_acf.bin does not exist" >&2
  exit 1
fi
run_target 'ls -lZ /odm/firmware/aw87xxx_acf.bin'

ACTUAL_SHA256=$(run_target 'sha256sum /odm/firmware/aw87xxx_acf.bin' | awk '{print $1}' | tr -d '\r')
echo "Mounted SHA-256: $ACTUAL_SHA256"
if [ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]; then
  echo "FAIL: Mounted ACF SHA-256 mismatch (expected $EXPECTED_SHA256)" >&2
  PASS=1
else
  echo "OK: SHA-256 matches stock RMX3660 ACF"
fi

echo ""
echo "=== 2. Check Mount Entry in /proc/self/mountinfo ==="
MOUNT_INFO=$(run_target 'grep "/odm/firmware" /proc/self/mountinfo || true')
echo "$MOUNT_INFO"
if grep -q "aw87xxx_acf.bin" <<<"$MOUNT_INFO"; then
  echo "OK: /odm/firmware/aw87xxx_acf.bin is actively mounted"
else
  echo "WARN: aw87xxx_acf.bin mount entry not found in mountinfo (could be native ROM file or mount issue)"
fi

echo ""
echo "=== 3. Check Metamodule & Firmware Module State ==="
META_TARGET=$(run_target 'readlink -f /data/adb/metamodule 2>/dev/null || true' | tr -d '\r')
echo "Active metamodule symlink target: ${META_TARGET:-none}"
if [ "$META_TARGET" = "/data/adb/modules/magic_mount_rs" ]; then
  echo "OK: Magic Mount RS metamodule is linked"
else
  echo "FAIL: Metamodule is not magic_mount_rs" >&2
  PASS=1
fi

MOD_OK=$(run_target 'if [ -d /data/adb/modules/aw87xxx_firmware ] && [ ! -f /data/adb/modules/aw87xxx_firmware/disable ] && [ ! -f /data/adb/modules/aw87xxx_firmware/remove ]; then echo enabled; else echo not_enabled; fi' | tr -d '\r')
echo "aw87xxx_firmware status: $MOD_OK"
if [ "$MOD_OK" != "enabled" ]; then
  echo "FAIL: aw87xxx_firmware module is not enabled" >&2
  PASS=1
fi

if run_target 'test -x /data/adb/modules/magic_mount_rs/meta-mm'; then
  run_target '/data/adb/modules/magic_mount_rs/meta-mm modules'
fi

echo ""
echo "=== 4. Check Kernel Awinic Driver Status ==="
DMESG_AW=$(run_target 'dmesg | grep -i -E "aw87|awinic|acf|profile_cfg" || true')
echo "$DMESG_AW" | grep -E 'acf fimware check succeed|acf parse succeed|acf parse success|get profile count|aw87xxx_fw_load_retry|profile_cfg not load' || true

if grep -q "2-0059.*acf parse succeed" <<<"$DMESG_AW" && grep -q "2-005b.*acf parse succeed" <<<"$DMESG_AW"; then
  echo "OK: Both 2-0059 (receiver) and 2-005b (speaker) loaded ACF"
else
  echo "WARN: Did not observe acf parse succeed for both 2-0059 and 2-005b in dmesg buffer"
fi

if grep -q "aw87xxx_fw_load_retry: can not load firmware" <<<"$DMESG_AW"; then
  echo "FAIL: dmesg reports aw87xxx_fw_load_retry failure" >&2
  PASS=1
fi

echo ""
echo "=== 5. Check Sysfs Active Profiles ==="
run_target 'echo "--- 2-0059 (receiver) ---"; cat /sys/bus/i2c/devices/2-0059/profile 2>&1; echo "--- 2-005b (speaker) ---"; cat /sys/bus/i2c/devices/2-005b/profile 2>&1'

echo ""
if [ "$PASS" -eq 0 ]; then
  echo "PASS: Firmware mount and Awinic profile verification succeeded. Perform low-volume audio test on speaker & receiver."
else
  echo "FAIL: One or more verification checks failed. See output above." >&2
  exit 1
fi
