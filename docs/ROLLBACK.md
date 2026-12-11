# Rollback & Boot Recovery Guide

Follow these steps if `aw87xxx_firmware` or `magic_mount_rs` causes boot issues, module conflicts, or unexpected behavior.

---

## 1. Normal Uninstall (When Phone Boots Normally)

### Remove Only the Firmware Module
1. In **APatch Manager -> Modules**, tap **Uninstall** on `Awinic AW87xxx Firmware` (or run over ADB):
   ```bash
   adb shell 'su -c "/data/adb/apd module uninstall aw87xxx_firmware"'
   ```
2. Reboot. Unrelated modules (`ubuntu-chroot`, `magic_mount_rs`) remain untouched.

### Remove Magic Mount RS (If Needed)
1. Uninstall `Magic Mount-rs` via APatch Manager or:
   ```bash
   adb shell 'su -c "/data/adb/apd module uninstall magic_mount_rs"'
   ```
2. Reboot.

---

## 2. Bootloop / Failed-Boot Rescue (APatch Safe Mode)

Verified from `/data/adb/apd` (`apd::utils::is_safe_mode` and `apd::event::on_post_data_fs`) on APatch `11282`:

- APatch checks Android safe mode properties (`persist.sys.safemode=1` / `ro.sys.safemode=1`) and KernelPatch `SUPERCALL_SU_GET_SAFEMODE`.
- When Safe Mode is active, `apd` skips `post-fs-data` scripts and runs `disable_all_modules()`, disabling **all** modules (including `magic_mount_rs` and `aw87xxx_firmware`) without deleting your data or modules.

**To trigger Android Safe Mode:**
1. Force power off (hold Power + Volume Up/Down until shutdown, or reboot).
2. During the Android boot animation, **press and hold Volume Down** until Android finishes booting with "Safe mode" shown in the corner.
3. Once booted, connect via ADB (`adb shell su -c ...`) or open APatch Manager to inspect/uninstall only `aw87xxx_firmware` and/or `magic_mount_rs`, then reboot normally.

---

## 3. Restoring a Previous Metamodule Backup (If Saved)

If you saved a backup archive such as `adb_modules_backup.tar.gz` or `old_metamodule_backup.tar.gz` (containing `modules/<old_metamodule>/` and `metamodule -> /data/adb/modules/<old_metamodule>`):

1. Ensure no conflicting active metamodule symlink or config remains:
   ```bash
   adb shell 'su -c "rm -f /data/adb/metamodule"'
   adb shell 'su -c "rm -rf /data/adb/modules/magic_mount_rs /data/adb/modules_update/magic_mount_rs /data/adb/magic_mount"'
   ```
   *(Never run `rm -rf` on `/data/adb/modules` itself—target only the specific module folder you are removing so `ubuntu-chroot` and user data stay intact.)*
2. Verify the backup archive first (`gzip -t`), then extract it into `/data/adb/`:
   ```bash
   adb shell 'su -c "gzip -t /data/local/tmp/old_metamodule_backup.tar.gz && tar -xzvpf /data/local/tmp/old_metamodule_backup.tar.gz -C /data/adb/"'
   ```
3. Verify the restored symlink and directory:
   ```bash
   adb shell 'su -c "readlink -f /data/adb/metamodule; /data/adb/apd module list"'
   ```
4. Reboot and verify normal boot.

---

## 4. Recovery & Encryption Caveat on `RMX3660` (LineageOS)

- This device uses **File-Based Encryption (FBE)** (`ro.crypto.state=encrypted`, `ro.crypto.type=file`) and A/B slots (`boot_b`, `vendor_boot_b`, no dedicated `recovery` partition).
- Stock LineageOS recovery does **not** decrypt `/data` over ADB, so recovery shell access usually cannot read `/data/adb` unless you use a custom recovery that decrypts FBE `/data`.
- Prefer **Android Safe Mode** (Section 2 above) for module recovery, and keep `fastboot` + a verified boot image backup (`/data/adb/ap/ori.img` copied off-device to your PC) as a last-resort fallback.
