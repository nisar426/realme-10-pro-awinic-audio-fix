# Troubleshooting Guide

Use `./scripts/collect-audio-logs.sh` to gather `dmesg`, `mountinfo`, `apd`, `AudioFlinger`, and `logcat` diagnostics before making changes.

---

## 1. `Direct firmware load for aw87xxx_acf.bin failed with error -2`

- **Confirmed cause if persistent:** `/odm/firmware/aw87xxx_acf.bin` is not present when `aw87xxx_fw_load_retry` finishes retrying (`~13s` after boot).
- **Checks:**
  1. Verify `/odm/firmware/aw87xxx_acf.bin` exists after boot (`ls -la /odm/firmware/aw87xxx_acf.bin`).
  2. If missing, check whether `magic_mount_rs` ran (`grep MagicMount /data/adb/ap/log/logcat.log`).
  3. Check module layout: the file **must** be at `/data/adb/modules/aw87xxx_firmware/system/odm/firmware/aw87xxx_acf.bin` (not top-level `odm/` when `extra_mount = []`).
- **Possible timing cause on future ROMs:** If `post-mount` completes **after** `aw87xxx_fw_load_retry` exhausts retries (`>13s`), the file will appear at `/odm/firmware/aw87xxx_acf.bin` after boot even though `dmesg` shows `aw87xxx_fw_load_retry: can not load firmware`. Compare `KP event: post-fs-data` and `MagicMount` timestamps against `aw87xxx_fw_load_retry` in `/data/adb/ap/log/dmesg.log` and `logcat.log`.

---

## 2. `profile_cfg not load` / `set profile[Music] failed`

- **Confirmed cause:** `aw87xxx_acf.bin` either failed to load (`ENOENT`) or failed ACF parsing (`aw_check_acf_firmware` / CRC / DDT check failed).
- **Check:**
  1. Run `sha256sum /odm/firmware/aw87xxx_acf.bin` and verify it equals `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`.
  2. Search `dmesg` for `acf` or `AWINIC_BIN_ERR` to see whether `aw_check_acf_firmware` rejected the header/CRC or size.

---

## 3. Firmware File Exists in `/data/adb/modules/aw87xxx_firmware`, But Is Not Mounted at `/odm/firmware/aw87xxx_acf.bin`

- **Check 1 — Module pending reboot:** Look for `/data/adb/modules/aw87xxx_firmware/update` or `/data/adb/modules_update/aw87xxx_firmware`. Reboot once so APatch promotes the staged module.
- **Check 2 — Disabled or `skip_mount`:** Ensure neither `disable`, `remove`, nor `skip_mount` exists inside `/data/adb/modules/aw87xxx_firmware/`.
- **Check 3 — Wrong directory depth:** Confirm `system/odm/firmware/aw87xxx_acf.bin` exists inside `/data/adb/modules/aw87xxx_firmware/`, not `odm/firmware/aw87xxx_acf.bin` (unless `extra_mount = ["odm"]`).
- **Check 4 — Wrong metamodule:** Verify `readlink -f /data/adb/metamodule` points to `/data/adb/modules/magic_mount_rs`.

---

## 4. `Magic Mount RS` Is Not Active

- **Check `apd module list`:**
  - If `"update": "true"`, reboot to finish staging.
  - If `"enabled": "false"`, re-enable it in APatch Manager or run `apd module enable magic_mount_rs` and reboot.
- **Check `config.toml`:** Ensure `/data/adb/magic_mount/config.toml` exists and is valid TOML with `mountsource = "APatch"`.
- **Check `/data/adb/ap/log/logcat.log`:** Look for `APatchD : apd::metamodule` and `MagicMount` errors.

---

## 5. APatch Refuses to Install Metamodule (`Cannot install multiple metamodules`)

- **Cause:** APatch (`apd`) allows only one active metamodule at a time (`magic_mount` and `magic_mount_rs` cannot coexist).
- **Fix:**
  1. Uninstall the current metamodule (`apd module uninstall <old_id>` or in APatch Manager).
  2. **Reboot** (required—uninstalling only marks `remove` until reboot).
  3. Install `magic_mount_rs-4.2.0-980-arm64.zip` and reboot again.

---

## 6. Firmware Module Is Installed, But Not Enabled (`"enabled": "false"`)

- Check whether APatch booted in **Safe Mode** (which creates `disable` files in all modules).
- Enable via APatch Manager UI or:
  ```bash
  adb shell 'su -c "/data/adb/apd module enable aw87xxx_firmware"'
  ```
  Then reboot and re-run `./scripts/verify-installation.sh`.

---

## 7. Audio Still Does Not Work After ACF Loads Successfully

If `dmesg` confirms `aw87xxx_fw_load: acf parse succeed` for **both** `2-0059` and `2-005b` and `/odm/firmware/aw87xxx_acf.bin` SHA-256 matches, **stop and investigate** rather than blindly writing I2C registers:

1. **SELinux denials:** Check `dmesg | grep avc` for denials involving `audioserver`, `vendor.audio-hal`, or `vendor_file`/`system_file`.
2. **ADSP / Audio HAL / Mixer:** Check `logcat -b main,system | grep -i -E "audio_hw|pal|agm|mixer|adsp|aw87"`.
3. **One channel silent vs both silent:** Check `/sys/bus/i2c/devices/2-0059/profile` (receiver) and `/sys/bus/i2c/devices/2-005b/profile` (speaker) separately during playback, plus `vbat` and `reg` readability.
4. **Hardware / Bluetooth routing:** Verify Bluetooth/headset is not connected and capturing the stream (`dumpsys media.audio_flinger`).

---

## 8. Different ROM Uses a Different Firmware Search Path

- Check `/sys/module/firmware_class/parameters/path`:
  - If a custom ROM sets a custom path (e.g., `/vendor/firmware_mnt/image` or `/vendor/firmware`), `request_firmware` may prefer or only search that path.
  - Verify where the ROM stores other firmware (`ls /vendor/firmware /odm/firmware`) and adjust the module path (`system/vendor/firmware/aw87xxx_acf.bin` vs `system/odm/firmware/aw87xxx_acf.bin`) only after confirming the ROM's search path.

---

## 9. Driver or Kernel Changed After a ROM Update

- Check `uname -r` and `modinfo /vendor_dlkm/lib/modules/aw87xxx_dlkm.ko` (or `strings` on the `.ko` file) to verify:
  - The driver is still `aw87xxx_dlkm` (or equivalent).
  - It still requests `aw87xxx_acf.bin`.
  - It still parses `aw87390` / `pid_76` ACF v0.0.0.1/v1.0.0.0 headers cleanly.
