# Installation Guide

This guide describes how to install **Magic Mount RS** and **`aw87xxx_firmware-v1.0.zip`** on a **Realme 10 Pro 5G (`RMX3660` / `RE588BL1`)** using **APatch Manager** with **no terminal commands required**.

> **Never** flash the stock Android 14 OTA over a custom ROM, overwrite `/vendor` or `/vendor_dlkm`, or manually modify `/odm`.

---

## Prerequisites

1. Device is **Realme 10 Pro 5G** (`RMX3660` / `RE588BL1` / `luigi`).
2. **APatch** is installed and working, and both APatch and Magic Mount RS support your installed Android version.
3. You have downloaded:
   - `magic_mount_rs-4.2.0-980-arm64.zip` (`c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074`) — from [Tools-cx-app/meta-magic_mount-rs v4.2.0](https://github.com/Tools-cx-app/meta-magic_mount-rs/releases/download/v4.2.0/magic_mount_rs-4.2.0-980-arm64.zip)
   - `aw87xxx_firmware-v1.0.zip` — the self-contained firmware module ZIP (`module.prop` + `system/odm/firmware/aw87xxx_acf.bin`) built from the verified stock `aw87xxx_acf.bin` (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`).

---

## First-Time Installation (APatch Manager — No Terminal Required)

### Part A: Ensure Magic Mount RS Is the Active Metamodule

> **Skip Part A completely** if **Magic Mount-rs** is already installed and active in **APatch Manager -> Modules**. Never install a second copy or remove unrelated modules such as `ubuntu-chroot`.

1. Open **APatch Manager** -> **Modules** tab (do **not** use the KPM tab).
2. **If another metamodule (such as legacy `Magisk Mount` / `magic_mount`) is currently installed:**
   - APatch allows only **one** active metamodule at a time.
   - Tap **Uninstall** on the old metamodule **only** (keep all other modules such as `ubuntu-chroot` intact).
   - **Reboot** the phone so APatch finishes removing the old metamodule.
3. Reopen **APatch Manager** -> **Modules** -> tap the **Install** button (install from storage).
4. Select **`magic_mount_rs-4.2.0-980-arm64.zip`**.
   - Under APatch, the installer automatically writes `/data/adb/magic_mount/config.toml` with `mountsource = "APatch"`, `umount = false`, `partitions = []`, and `extra_mount = []`. No manual editing is needed.
5. Confirm `Magic Mount-rs` is selected/registered as the active metamodule.
6. **Reboot** the phone so APatch activates Magic Mount RS before installing regular modules.

### Part B: Install the Awinic Firmware Module

1. Open **APatch Manager** -> **Modules** -> tap **Install from storage**.
2. Select **`aw87xxx_firmware-v1.0.zip`**.
3. Wait for installation to finish (`Installation complete`).
4. **Reboot** the phone.

### Part C: Confirm Audio Works

1. Open **APatch Manager -> Modules** and confirm:
   - **Magic Mount-rs** is enabled and shows mounted files/symlinks in its description.
   - **Awinic AW87xxx Firmware** is enabled.
2. Lower your media and call volume first, then test:
   - **Loudspeaker:** Play a short media track, ringtone, or notification sound.
   - **Earpiece receiver:** Make a test voice call or voicemail playback.

---

## Optional: Maintainer / PC ADB Commands

Normal users do **not** need a PC or terminal. If you are a maintainer debugging over ADB:

```bash
# Check active metamodule and modules
adb shell 'su -c "readlink -f /data/adb/metamodule; /data/adb/apd module list"'

# Install modules via apd (reboot after metamodule install before installing regular modules)
adb shell 'su -c "/data/adb/apd module install /sdcard/Download/magic_mount_rs-4.2.0-980-arm64.zip"'
adb reboot
adb shell 'su -c "/data/adb/apd module install /sdcard/Download/aw87xxx_firmware-v1.0.zip"'
adb reboot
```
