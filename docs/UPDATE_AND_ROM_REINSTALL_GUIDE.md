# Update and ROM Reinstall Reference (Combined Overview)

This guide summarizes the combined checklist for both module updates and ROM reinstalls. For focused step-by-step instructions, see:

- **Updating the firmware module:** [UPDATE_GUIDE.md](UPDATE_GUIDE.md)
- **Dirty ROM updates, clean flashes, and factory resets:** [ROM_REINSTALL_GUIDE.md](ROM_REINSTALL_GUIDE.md)

---

## Quick Summary (No Terminal Required)

- **Firmware module update:** Download the new ZIP -> install via **APatch Manager -> Modules -> Install from storage** -> reboot -> test audio at low volume.
- **ROM reinstall / factory reset:** Reinstall APatch and restore root -> ensure **Magic Mount RS** is the active metamodule (skip if already active) -> install `aw87xxx_firmware-v1.0.zip` via **APatch Manager -> Modules -> Install from storage** -> reboot -> test audio at low volume.

---

## Maintainer Compatibility Checklist (Optional)

Whenever a LineageOS OTA update, clean flash, Android upgrade, or root change occurs, verify what changed rather than blindly reinstalling:

- [ ] **1. Check device model and codename** (`RMX3660` / `RE588BL1` / `luigi`)
- [ ] **2. Check Android version, SDK level, and kernel** (`uname -r`)
- [ ] **3. Check whether `/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko` exists**
- [ ] **4. Check whether the driver still requests `aw87xxx_acf.bin`** (`dmesg | grep -i -E "aw87|awinic|acf"`)
- [ ] **5. Check whether the new ROM already provides `aw87xxx_acf.bin`** (`/odm/firmware/aw87xxx_acf.bin` or `/vendor/firmware/aw87xxx_acf.bin` — if natively present and audio works, do **not** install `aw87xxx_firmware`)
- [ ] **6. Check firmware file location & kernel search path** (`/sys/module/firmware_class/parameters/path`, `/odm`, `/system/odm`)
- [ ] **7. Check APatch or alternative root compatibility** (`cat /data/adb/ap/version`)
- [ ] **8. Check Magic Mount RS compatibility** with the Android SDK and root solution (`/data/adb/magic_mount/config.toml`)
- [ ] **9. Back up existing working modules** (`/data/adb/modules`, `/data/adb/metamodule`)
- [ ] **10. Install or restore Magic Mount RS if necessary** (only one active metamodule permitted in APatch)
- [ ] **11. Install `aw87xxx_firmware-v1.0.zip`**
- [ ] **12. Reboot**
- [ ] **13. Verify `/odm/firmware/aw87xxx_acf.bin` is mounted**
- [ ] **14. Verify driver profile loading** (`acf parse succeed`, `get profile count=[6]` for `2-0059` and `2-005b`)
- [ ] **15. Test both earpiece receiver and loudspeaker** at low volume first
- [ ] **16. Save new logs and environment information** (optional: `./scripts/collect-audio-logs.sh`)
