# Manual Installation Guide (Zero-AI Procedure)

This guide covers everything needed to restore Awinic audio on the Realme 10 Pro 5G (`RMX3660` / `luigi`) using **APatch**, **Magic Mount RS**, and the **`aw87xxx_firmware`** module.

> **Never** flash the stock Android 14 OTA, overwrite `/vendor`, overwrite `/vendor_dlkm`, or write raw images to `/odm`.

---

## Part 1: Preparation

### 1. Check Device, Driver, and Root State

If you have a Linux PC with `adb`:

```bash
./scripts/verify-environment.sh
```

Or run manually via ADB:

```bash
adb shell getprop ro.product.model      # Expected: RMX3660
adb shell getprop ro.lineage.device     # Expected: luigi (or RE588BL1 on stock)
adb shell 'su -c "cat /data/adb/ap/version"'
adb shell 'su -c "ls -la /vendor_dlkm/lib/modules/aw87xxx_dlkm.ko"'
adb shell 'su -c "dmesg | grep -i -E \"aw87|awinic|acf\""'
```

Confirm you actually have the missing-ACF problem (`Direct firmware load for aw87xxx_acf.bin failed with error -2` and `/odm/firmware/aw87xxx_acf.bin` does not exist). If `/odm/firmware/aw87xxx_acf.bin` already exists on your ROM, **stop**—you do not need this module.

### 2. Back Up Important Data & Existing Modules

Before modifying metamodules, back up `/data/adb/modules` and `/data/adb/metamodule` from an ADB root shell:

```bash
adb shell 'su -c "tar -czpf /data/local/tmp/adb_modules_backup.tar.gz -C /data/adb modules metamodule 2>/dev/null || tar -czpf /data/local/tmp/adb_modules_backup.tar.gz -C /data/adb modules"'
adb pull /data/local/tmp/adb_modules_backup.tar.gz ./adb_modules_backup.tar.gz
gzip -t ./adb_modules_backup.tar.gz
```

*(Keep unrelated modules such as `ubuntu-chroot` intact; never run recursive deletes on `/data/adb/modules`.)*

### 3. Obtain and Verify the Firmware Source & Module ZIPs

1. Obtain `591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip` (see [OTA_SOURCE_AND_METADATA.md](OTA_SOURCE_AND_METADATA.md)).
2. Extract and verify `aw87xxx_acf.bin`:
   ```bash
   ./scripts/extract-acf-from-ota.sh /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip
   ./scripts/verify-firmware.sh ./firmware/aw87xxx_acf.bin
   ```
   Expected SHA-256: `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b` (`2340` bytes).
3. Package the APatch firmware module:
   ```bash
   ./scripts/package-module.sh ./firmware/aw87xxx_acf.bin ./releases
   ```
   This produces `./releases/aw87xxx_firmware-v1.0.zip`.
4. Download `magic_mount_rs-4.2.0-980-arm64.zip` from `https://github.com/Tools-cx-app/meta-magic_mount-rs/releases/tag/v4.2.0` and verify its SHA-256:
   ```bash
   sha256sum magic_mount_rs-4.2.0-980-arm64.zip
   # Expected: c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074
   ```

---

## Part 2: Installation (Linux PC + ADB Method)

### Step 1: Check / Migrate Metamodule to Magic Mount RS

Check the current metamodule:

```bash
adb shell 'su -c "readlink -f /data/adb/metamodule; /data/adb/apd module list"'
```

- **If `magic_mount_rs` is already active:** Skip to Step 2 and verify `config.toml`.
- **If an older metamodule (such as `magic_mount`) is active:** APatch allows only one metamodule at a time.
  1. Uninstall only the old metamodule:
     ```bash
     adb shell 'su -c "/data/adb/apd module uninstall magic_mount"'
     ```
  2. Reboot and wait for Android to finish booting:
     ```bash
     adb reboot
     ```
  3. Confirm `/data/adb/metamodule` is gone:
     ```bash
     adb shell 'su -c "ls -la /data/adb/metamodule 2>&1; /data/adb/apd module list"'
     ```

### Step 2: Install Magic Mount RS

Push and install `magic_mount_rs-4.2.0-980-arm64.zip`:

```bash
adb push magic_mount_rs-4.2.0-980-arm64.zip /sdcard/Download/
adb shell 'su -c "/data/adb/apd module install /sdcard/Download/magic_mount_rs-4.2.0-980-arm64.zip"'
```

Verify `/data/adb/magic_mount/config.toml`:

```bash
adb shell 'su -c "cat /data/adb/magic_mount/config.toml"'
```

Expected output:

```toml
mountsource = "APatch"
umount = false
partitions = []
extra_mount = []
```

**Reboot** so APatch promotes `magic_mount_rs` from `modules_update` to `modules` and activates it:

```bash
adb reboot
```

After boot, confirm `magic_mount_rs` is active:

```bash
adb shell 'su -c "readlink -f /data/adb/metamodule; /data/adb/apd module list"'
```

### Step 3: Install `aw87xxx_firmware-v1.0.zip`

Push and install the firmware module:

```bash
adb push ./releases/aw87xxx_firmware-v1.0.zip /sdcard/Download/
adb shell 'su -c "/data/adb/apd module install /sdcard/Download/aw87xxx_firmware-v1.0.zip"'
```

Verify the staged module contents before rebooting:

```bash
adb shell 'su -c "sha256sum /data/adb/modules_update/aw87xxx_firmware/system/odm/firmware/aw87xxx_acf.bin"'
# Expected: a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b
```

### Step 4: Reboot and Verify

```bash
adb reboot
```

Once booted, run:

```bash
./scripts/verify-installation.sh
```

Then test loudspeaker and earpiece receiver playback at **low volume first** (see [VERIFICATION.md](VERIFICATION.md)).

---

## Part 3: Installation Without a PC (APatch Manager UI Only)

If both ZIPs (`magic_mount_rs-4.2.0-980-arm64.zip` and `aw87xxx_firmware-v1.0.zip`) are already in `/sdcard/Download/`:

1. Open **APatch Manager** -> **Modules** tab (do **not** use the KPM tab).
2. If another metamodule (e.g. `Magisk Mount` / `magic_mount`) is installed:
   - Tap **Uninstall** on that metamodule only.
   - Reboot the phone.
3. Reopen **APatch Manager** -> **Modules** -> tap **Install** (bottom button) -> select `/sdcard/Download/magic_mount_rs-4.2.0-980-arm64.zip`.
4. Reboot the phone so `magic_mount_rs` becomes active.
5. Reopen **APatch Manager** -> **Modules** -> tap **Install** -> select `/sdcard/Download/aw87xxx_firmware-v1.0.zip`.
6. Reboot the phone.
7. Confirm both **Magic Mount-rs** (description shows mounted files/symlinks count) and **Awinic AW87xxx Firmware** show as enabled in APatch Manager, then test media playback (loudspeaker) and a voice call (earpiece) at low volume.
