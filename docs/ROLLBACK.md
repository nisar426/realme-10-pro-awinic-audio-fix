# Recovery, Uninstallation, and Rollback Guide

This document separates **normal module management**, **source-verified APatch Safe Mode behavior**, and **recovery steps after boot problems**.

---

## 1. Disabling or Uninstalling the Firmware Module

If you want to remove or temporarily disable `aw87xxx_firmware` on a normally booted device:

- **Disable temporarily (via APatch Manager):**
  Open **APatch Manager -> Modules**, switch off **Awinic AW87xxx Firmware**, and **reboot**.
- **Uninstall permanently (via APatch Manager):**
  Open **APatch Manager -> Modules**, tap **Uninstall** on **Awinic AW87xxx Firmware**, and **reboot**.
- *(Optional CLI equivalent: `adb shell 'su -c "/data/adb/apd module uninstall aw87xxx_firmware"'` followed by reboot.)*

Unrelated modules (such as `ubuntu-chroot`) and `magic_mount_rs` remain untouched.

---

## 2. Handling Magic Mount RS Failure

If modules stop mounting or `Magic Mount-rs` fails after an update:

1. Open **APatch Manager -> Modules** and verify `Magic Mount-rs` is enabled and listed as the active metamodule.
2. **Do not** manually `rm -rf` `/data/adb/modules/magic_mount_rs` while mounts are active, and **do not** delete unrelated modules such as `ubuntu-chroot`.
3. To remove or replace `Magic Mount-rs` cleanly:
   - Uninstall `Magic Mount-rs` inside **APatch Manager -> Modules**.
   - **Reboot** so APatch cleans up `/data/adb/metamodule` at `post-fs-data`.
   - Reinstall the compatible `magic_mount_rs` ZIP and **reboot** again.
4. Optional maintainer check (if ADB root works): inspect `/data/adb/magic_mount/config.toml` (`mountsource = "APatch"`, `umount = false`, `partitions = []`, `extra_mount = []`) and `/data/adb/ap/log/logcat.log` (`MagicMount` / `APatchD` tags).

---

## 3. APatch Safe Mode (Source-Verified vs. Physically Tested Scope)

> **Important Distinction:**
> - **Source-verified behavior:** Inspection of `/data/adb/apd` strings and upstream [`bmax121/APatch`](https://github.com/bmax121/APatch) (`apd/src/utils.rs` `is_safe_mode` and `apd/src/event.rs` `on_post_data_fs`) confirms that when Safe Mode is detected (`persist.sys.safemode=1`, `ro.sys.safemode=1`, or KernelPatch `SUPERCALL_SU_GET_SAFEMODE`), `apd` skips `post-fs-data` scripts and executes `disable_all_modules()`.
> - **Not physically tested on this device:** Bootloop Safe Mode key-trigger timing was **not** triggered or tested on this working `RMX3660` / LineageOS 24.0 unit. **Do not assume** holding or pressing **Volume Down** activates Safe Mode reliably on every device build or bootloader/kernel combination.
> - **Impact on all modules:** When APatch Safe Mode runs, it may disable **all** installed APatch modules—including unrelated modules such as `ubuntu-chroot`—by creating `disable` markers without deleting their files. You will need to re-enable desired modules in APatch Manager after removing the problematic module.

---

## 4. Recovery After Boot Problems

If the phone fails to boot normally after a module change:

1. **Try Safe Mode first:**
   - Attempt Android Safe Mode (on many Android builds, pressing and holding **Volume Down** during the boot animation sets `persist.sys.safemode=1`, which APatch checks; some APatch/KernelPatch builds also watch Volume Down presses during early boot, though exact timing varies by build).
   - If Android boots in Safe Mode, open **APatch Manager -> Modules**, uninstall **Awinic AW87xxx Firmware** (and **Magic Mount-rs** if suspected), re-enable unrelated modules you want to keep (such as `ubuntu-chroot`) once verified, and reboot normally.
2. **If you have ADB root access (e.g. partial boot or Safe Mode):**
   - Uninstall only the target module(s) cleanly (`apd module uninstall aw87xxx_firmware`, etc.) rather than deleting `/data/adb/modules` or unrelated modules.
3. **If restoring a previously saved metamodule backup (`old_metamodule_backup.tar.gz`):**
   - Only use this if you explicitly saved a backup tarball containing `modules/<id>/` and `metamodule`:
     ```bash
     adb shell 'su -c "rm -f /data/adb/metamodule && rm -rf /data/adb/modules/magic_mount_rs /data/adb/modules_update/magic_mount_rs /data/adb/magic_mount"'
     adb shell 'su -c "gzip -t /data/local/tmp/old_metamodule_backup.tar.gz && tar -xzvpf /data/local/tmp/old_metamodule_backup.tar.gz -C /data/adb/"'
     ```
   - Reboot afterward.
4. **Encryption & stock recovery caveat on `RMX3660` (LineageOS):**
   - `/data` uses **File-Based Encryption (FBE)** (`ro.crypto.state=encrypted`), and stock LineageOS recovery typically cannot decrypt `/data/adb` over ADB.
   - Modifying or flashing boot images (`boot`, `vendor_boot`, `dtbo`, `recovery`) is **not** a normal module troubleshooting step and should only be used as a last resort if all module/Safe Mode recovery options fail.
