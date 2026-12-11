# Future ROM Update & Reinstall Guide

Whenever you install a LineageOS OTA update, dirty-flash a new build, clean-flash a different ROM, upgrade Android versions, or change root implementations, **do not blindly reinstall this fix**. First inspect what changed, then apply only what is still needed.

---

## Mandatory Reinstall / Update Checklist

- [ ] **1. Check device model and codename**
  ```bash
  adb shell getprop ro.product.model   # RMX3660
  adb shell getprop ro.lineage.device  # luigi (or RE588BL1)
  ```
- [ ] **2. Check Android version, SDK level, and kernel**
  ```bash
  adb shell getprop ro.build.version.release
  adb shell getprop ro.build.version.sdk
  adb shell uname -r
  ```
- [ ] **3. Check whether `aw87xxx_dlkm.ko` exists**
  ```bash
  adb shell 'su -c "find /vendor /vendor_dlkm /odm -name \"*aw87*\" 2>/dev/null"'
  ```
- [ ] **4. Check whether the driver still requests `aw87xxx_acf.bin`**
  ```bash
  adb shell 'su -c "dmesg | grep -i -E \"aw87|awinic|acf\""'
  ```
- [ ] **5. Check whether the new ROM already provides the ACF**
  ```bash
  adb shell 'su -c "ls -laZ /odm/firmware/aw87xxx_acf.bin /vendor/firmware/aw87xxx_acf.bin 2>&1"'
  ```
  - **If the ROM already includes `aw87xxx_acf.bin` and audio works natively:** Do **not** install `aw87xxx_firmware`. Disable or uninstall `aw87xxx_firmware` if it was carried over.
- [ ] **6. Check firmware file location & kernel search path**
  ```bash
  adb shell 'su -c "cat /sys/module/firmware_class/parameters/path 2>/dev/null; ls -ld /odm /odm/firmware /system/odm 2>&1"'
  ```
- [ ] **7. Check APatch or alternative root compatibility**
  ```bash
  adb shell 'su -c "cat /data/adb/ap/version 2>/dev/null; which apd ksud magisk 2>/dev/null"'
  ```
- [ ] **8. Check Magic Mount RS compatibility**
  - Verify `magic_mount_rs` supports your current APatch/KernelSU version and Android SDK.
  - Check `/data/adb/magic_mount/config.toml` (`mountsource = "APatch"` for APatch, `"KSU"` for KernelSU).
- [ ] **9. Back up existing working modules**
  ```bash
  adb shell 'su -c "tar -czpf /data/local/tmp/adb_modules_backup.tar.gz -C /data/adb modules metamodule"'
  ```
- [ ] **10. Install or restore the metamodule if necessary**
  - If a clean flash wiped `/data/adb` or an OTA lost root, re-patch/re-enable APatch first, then install `magic_mount_rs-4.2.0-980-arm64.zip` and reboot.
- [ ] **11. Install the firmware module**
  - Package or verify `aw87xxx_firmware-v1.0.zip` locally (`./scripts/package-module.sh ./firmware/aw87xxx_acf.bin ./releases`) and install it via APatch.
- [ ] **12. Reboot**
- [ ] **13. Verify the firmware is mounted**
  ```bash
  ./scripts/verify-installation.sh
  ```
- [ ] **14. Verify driver profile loading**
  - Confirm `acf parse succeed` and `get profile count=[6]` for both `2-0059` and `2-005b` in `dmesg`.
- [ ] **15. Test both speakers**
  - Test loudspeaker (media/ringtone) and earpiece receiver (call/voice) at **low volume first**.
- [ ] **16. Save new logs and environment information**
  ```bash
  ./scripts/collect-audio-logs.sh
  ```

---

## Notes for Specific Scenarios

### LineageOS Dirty OTA Update (With Root Retained or Re-patched)
- `/data/adb/modules/` and `/data/adb/magic_mount/` usually persist across dirty updates if `/data` is not wiped.
- However, if the new ROM's `vendor_dlkm` or `odm` changes, run `./scripts/verify-environment.sh` and `./scripts/verify-installation.sh` immediately after updating.

### Clean Flash / Factory Reset
- A factory reset formats `/data`, erasing `/data/adb/modules/`, `magic_mount_rs`, and `aw87xxx_firmware`.
- Re-root with APatch first, check if the ROM still lacks `/odm/firmware/aw87xxx_acf.bin`, and then follow [INSTALLATION_GUIDE.md](INSTALLATION_GUIDE.md).

### Switching Root Solutions (e.g., APatch -> KernelSU or Magisk)
- **KernelSU:** `magic_mount_rs` works on KernelSU too, with `mountsource = "KSU"` in `/data/adb/magic_mount/config.toml` (written automatically when `$KSU` is set during install).
- **Magisk:** Magisk has its own built-in Magic Mount engine (no metamodule needed), but check whether your Magisk version mounts `system/odm/` when `/system/odm` does not exist—test and verify `/odm/firmware/aw87xxx_acf.bin` with `./scripts/verify-installation.sh`.
