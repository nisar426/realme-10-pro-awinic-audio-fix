#!/usr/bin/env bash
# Read-only audio diagnostic collector for Realme 10 Pro 5G (RMX3660 / luigi).
# Saves logs into a timestamped directory locally (never modifies the phone).
# Usage: ./scripts/collect-audio-logs.sh [output-base-dir]

set -euo pipefail

OUT_BASE="${1:-.}"
STAMP="$(date +%Y%m%d_%H%M%S)"
OUT_DIR="$OUT_BASE/audio_logs_$STAMP"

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

mkdir -p "$OUT_DIR"
echo "Collecting read-only audio logs into: $OUT_DIR"

run_target 'echo "model=$(getprop ro.product.model)"; echo "device=$(getprop ro.product.device)"; echo "lineage=$(getprop ro.lineage.version)"; echo "android=$(getprop ro.build.version.release)"; echo "sdk=$(getprop ro.build.version.sdk)"; echo "kernel=$(uname -r)"; echo "selinux=$(getenforce 2>/dev/null || echo unknown)"' > "$OUT_DIR/environment.txt"

run_target 'dmesg | grep -i -E "aw87|awinic|acf|profile_cfg|firmware|avc.*audio|avc.*vendor_file"' > "$OUT_DIR/dmesg_awinic.txt" || true

run_target 'ls -laZ /odm /odm/firmware /odm/firmware/aw87xxx_acf.bin 2>&1; echo "---"; sha256sum /odm/firmware/aw87xxx_acf.bin 2>&1; echo "---"; grep "/odm" /proc/self/mountinfo 2>&1; echo "---"; cat /sys/module/firmware_class/parameters/path 2>&1' > "$OUT_DIR/odm_mount.txt" || true

run_target 'readlink -f /data/adb/metamodule 2>&1; echo "---"; cat /data/adb/magic_mount/config.toml 2>&1; echo "---"; /data/adb/apd module list 2>&1; echo "---"; /data/adb/modules/magic_mount_rs/meta-mm modules 2>&1' > "$OUT_DIR/apatch_modules.txt" || true

run_target 'echo "=== 2-0059 ==="; cat /sys/bus/i2c/devices/2-0059/profile 2>&1; cat /sys/bus/i2c/devices/2-0059/vbat 2>&1; echo "=== 2-005b ==="; cat /sys/bus/i2c/devices/2-005b/profile 2>&1; cat /sys/bus/i2c/devices/2-005b/vbat 2>&1' > "$OUT_DIR/awinic_sysfs.txt" || true

run_target 'dumpsys media.audio_flinger' > "$OUT_DIR/audio_flinger.txt" || true
run_target 'dumpsys audio' > "$OUT_DIR/dumpsys_audio.txt" || true
run_target 'logcat -d -b main,system,crash | grep -i -E "aw87|awinic|MagicMount|APatchD|audio_hw|pal|agm|AudioFlinger|audioserver" | tail -n 500' > "$OUT_DIR/logcat_audio.txt" || true

echo "Done. Saved files:"
ls -lh "$OUT_DIR"
