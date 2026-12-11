# ROM Reinstallation & Update Guide

Use this guide after installing a LineageOS OTA update, dirty-flashing a ROM build, clean-flashing a custom ROM, or performing a factory reset on your Realme 10 Pro 5G (`RMX3660` / `RE588BL1` / `luigi`).

---

## Scenario A: Clean Flash, New ROM, or Factory Reset

A clean flash or factory reset wipes `/data` (including APatch modules and metamodule settings).

1. **Check whether the new ROM still needs the fix:**
   Boot the new ROM and test loudspeaker and earpiece receiver audio first. If the ROM already ships `aw87xxx_acf.bin` and audio works natively, **stop**—you do not need this module.
2. **Restore APatch root:**
   Reinstall/patch your boot image with a compatible version of **APatch** and confirm APatch Manager has root access.
3. **Ensure Magic Mount RS is the active metamodule:**
   - Download `magic_mount_rs-4.2.0-980-arm64.zip` (verify it supports your new Android SDK and APatch version).
   - Open **APatch Manager** -> **Modules** -> install `magic_mount_rs-4.2.0-980-arm64.zip` and activate it as the metamodule.
   - Reboot if required by APatch.
   - *(If an older metamodule is active, uninstall it and reboot first; APatch permits only one active metamodule.)*
4. **Install the firmware module:**
   - Open **APatch Manager** -> **Modules** -> **Install from storage** -> select `aw87xxx_firmware-v1.0.zip`.
   - Reboot.
5. **Verify & test:**
   Confirm both modules are enabled in APatch Manager and test receiver and loudspeaker playback at **low volume first**.

---

## Scenario B: Dirty ROM Update (LineageOS OTA / Dirty Flash)

1. If the OTA removed APatch from the active boot slot, re-patch/restore APatch first.
2. Open **APatch Manager** -> **Modules** and confirm `Magic Mount-rs` and `Awinic AW87xxx Firmware` are still listed and enabled (and any unrelated modules such as `ubuntu-chroot` are intact).
3. Test loudspeaker and earpiece receiver audio at low volume.
4. **If the updated ROM added its own native `/odm/firmware/aw87xxx_acf.bin`:** You may disable or uninstall `aw87xxx_firmware` in APatch Manager and reboot.
5. **If audio stopped working after a ROM update:** See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) — a new kernel (`aw87xxx_dlkm.ko`), SELinux rule, or firmware search path may require re-checking compatibility rather than blindly reinstalling.

---

## Maintainer Compatibility Checklist (Optional)

If diagnosing a new ROM version over ADB, maintainers can use [TODO.md](../TODO.md) and `./scripts/verify-environment.sh` to check:
- Device model (`RMX3660` / `RE588BL1`) and codename (`luigi`)
- Android version, SDK, and kernel (`uname -r`)
- Presence of `/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko`
- Whether `dmesg` still requests `aw87xxx_acf.bin`
- `/sys/module/firmware_class/parameters/path`
- APatch and Magic Mount RS compatibility with the new Android SDK
