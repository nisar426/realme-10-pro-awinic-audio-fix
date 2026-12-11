# Magic Mount RS Setup & APatch Migration Notes

## 1. Upstream Project & Verified Package

- **Project:** `Tools-cx-app/meta-magic_mount-rs` (`https://github.com/Tools-cx-app/meta-magic_mount-rs`)
- **Verified Release:** `v4.2.0` (`magic_mount_rs-4.2.0-980-arm64.zip`, `versionCode=402000`)
- **Verified ZIP SHA-256:** `c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074`

---

## 2. Why Magic Mount RS Was Selected Over Legacy `magic_mount`

1. **Legacy `magic_mount` (`version=2`):**
   Its `metainstall.sh` handled `odm` via `if [ -L "/system/$partition" ] && [ -d "/$partition" ]`. On LineageOS 24.0 (`RMX3660`), `/odm` is a standalone EROFS partition and `/system/odm` does **not** exist.
2. **Magic Mount RS (`v4.2.0-980`):**
   Source inspection of `src/framework/mount/collect.rs` (`BUILTIN_PARTITIONS`) shows:
   ```rust
   const BUILTIN_PARTITIONS: [(&str, bool); 4] = [
       ("vendor", true),
       ("system_ext", true),
       ("product", true),
       ("odm", false),
   ];
   ```
   For `"odm"`, `require_symlink` is **`false`**. As long as `/odm` is a directory, `magic_mount_rs` automatically relocates `<module>/system/odm/` onto `/odm/` without needing `/system/odm` to exist and without needing `partitions` or `extra_mount` entries.
3. **Safe partial mounting of `/odm/firmware/`:**
   In `src/framework/mount/magic.rs` and `mirror.rs`, `magic_mount_rs` creates a `tmpfs` skeleton for `/odm/firmware` (copying mode, `uid`, `gid`, and `u:object_r:vendor_file:s0`), mirrors existing `/odm/firmware/tp` entries read-only from EROFS, and bind-mounts only `aw87xxx_acf.bin` read-only (`ro`). No `.replace` or `.remove` directory markers are used.

---

## 3. Why the Module Uses `system/odm/firmware/aw87xxx_acf.bin`

In `magic_mount_rs` (`v4.2.0-980`):
- With default `extra_mount = []`, `collect_contribution` scans only `<module>/system/`.
- Top-level `<module>/odm/` is **not** scanned unless `"odm"` is explicitly added to `extra_mount`.
- `metainstall.sh` moves/symlinks only `vendor`, `product`, and `system_ext`, leaving `system/odm/` untouched.
- `collect_module_files` then pops `"odm"` from `system.children` and mounts it onto `/odm`.

Therefore, **`system/odm/firmware/aw87xxx_acf.bin`** is the exact required module path for the built-in ODM handler.

---

## 4. APatch Single-Metamodule Rule & Installation Procedure

APatch (`apd`) enforces a strict **one active metamodule at a time** rule (`Cannot install multiple metamodules`). If an older metamodule (such as `magic_mount`) is installed:

1. Back up `/data/adb/modules/<old_metamodule>` and `/data/adb/metamodule` first.
2. Uninstall the old metamodule in APatch Manager (or `apd module uninstall <id>`).
3. **Reboot** so APatch removes the old metamodule and clears `/data/adb/metamodule`.
4. Install `magic_mount_rs-4.2.0-980-arm64.zip` via **APatch Manager -> Modules -> Install from storage** (not the KPM tab), or via `apd module install`.
5. **Reboot** to promote `modules_update/magic_mount_rs` to `modules/magic_mount_rs` and activate it before installing regular modules.

---

## 5. Configuration Verification (`/data/adb/magic_mount/config.toml`)

During installation under APatch, `customize.sh` copies `config_apatch.toml` to `/data/adb/magic_mount/config.toml` if no config exists yet. Expected contents:

```toml
mountsource = "APatch"
umount = false
partitions = []
extra_mount = []
```

Verify via ADB root:

```bash
adb shell 'su -c "cat /data/adb/magic_mount/config.toml"'
adb shell 'su -c "readlink -f /data/adb/metamodule"'
# Expected: /data/adb/modules/magic_mount_rs
```

> **Note:** `mountsource = "APatch"` and `umount = false` are specific to APatch. If you later switch to KernelSU or another root solution, re-evaluate `mountsource` (`"KSU"`) and `umount` settings against upstream `magic_mount_rs` documentation.

---

## 6. Safe Uninstallation & Restoring Previous Metamodule

- **Safe uninstall:** Use APatch Manager -> Modules -> Uninstall `Magic Mount-rs` (or `apd module uninstall magic_mount_rs`), then reboot. Do **not** manually `rm -rf` an active metamodule directory while its mounts are live.
- **Safety reminder:** Never invoke the `magic_mount_rs` binary directly from a shell **without a subcommand**—without a subcommand it attempts to perform module mounts. Always pass a subcommand such as `magic_mount_rs modules` or `magic_mount_rs version`.
- **Restoring a backup:** See [ROLLBACK.md](ROLLBACK.md) for restoring a saved metamodule tarball (e.g. `old_metamodule_backup.tar.gz`) if needed.
