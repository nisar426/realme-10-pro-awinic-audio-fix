#!/usr/bin/env bash
# Read-only environment audit for Realme 10 Pro 5G (RMX3660 / luigi).
# Runs from a Linux host via ADB (or directly on-device as root).
# Does NOT modify files, modules, SELinux, or reboot.

set -euo pipefail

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

run_unpriv() {
  local cmd="$1"
  if on_device; then
    sh -c "$cmd"
  else
    adb shell "$cmd"
  fi
}

if ! on_device; then
  command -v adb >/dev/null 2>&1 || { echo "ERROR: adb not found in PATH" >&2; exit 1; }
  adb get-state >/dev/null 2>&1 || { echo "ERROR: No ADB device connected/authorized" >&2; exit 1; }
fi

echo "=== Device Identity ==="
run_unpriv 'echo "model=$(getprop ro.product.model)"; echo "device=$(getprop ro.product.device)"; echo "lineage_device=$(getprop ro.lineage.device)"; echo "board=$(getprop ro.board.platform)"; echo "hardware=$(getprop ro.hardware)"'

echo ""
echo "=== OS & Kernel ==="
run_unpriv 'echo "android=$(getprop ro.build.version.release)"; echo "sdk=$(getprop ro.build.version.sdk)"; echo "lineage_version=$(getprop ro.lineage.version)"; echo "kernel=$(uname -r)"'

echo ""
echo "=== SELinux & Firmware Search Path ==="
run_target 'echo "selinux=$(getenforce 2>/dev/null || echo unknown)"; echo "fw_class_path=$(cat /sys/module/firmware_class/parameters/path 2>/dev/null || echo unset)"'

echo ""
echo "=== Root & Metamodule ==="
run_target 'if [ -f /data/adb/ap/version ]; then echo "apatch_version=$(cat /data/adb/ap/version)"; else echo "apatch_version=not_found"; fi; echo "metamodule=$(readlink -f /data/adb/metamodule 2>/dev/null || echo none)"; if [ -f /data/adb/magic_mount/config.toml ]; then echo "--- /data/adb/magic_mount/config.toml ---"; cat /data/adb/magic_mount/config.toml; fi'

echo ""
echo "=== Installed APatch Modules ==="
run_target 'if [ -x /data/adb/apd ]; then /data/adb/apd module list; else ls -la /data/adb/modules 2>&1; fi'

echo ""
echo "=== Awinic Driver & Partition Layout ==="
run_target 'ls -la /vendor_dlkm/lib/modules/aw87xxx_dlkm.ko 2>&1; ls -ld /odm /odm/firmware /system/odm 2>&1; ls -laZ /odm/firmware/aw87xxx_acf.bin 2>&1 || true'

echo ""
echo "=== Recent Awinic Kernel Messages ==="
run_target 'dmesg | grep -i -E "aw87|awinic|acf|profile_cfg" | tail -n 25 || true'
