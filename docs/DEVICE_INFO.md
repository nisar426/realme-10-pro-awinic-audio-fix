# Device Information & Compatibility Boundaries

This document separates **fixed hardware facts**, **the verified ROM/repair environment**, and **components that may change** after a future ROM update, Android upgrade, or root change.

---

## 1. Original Hardware & Device Identity (Fixed)

| Property | Value | Source / Verification |
| :--- | :--- | :--- |
| Marketing Name | Realme 10 Pro 5G | Hardware model |
| Model (`ro.product.model`) | `RMX3660` | `getprop ro.product.model` |
| Device Identifier (`ro.product.device`) | `RE588BL1` | `getprop ro.product.device` |
| LineageOS Codename (`ro.lineage.device`) | `luigi` | `getprop ro.lineage.device` |
| Board (`ro.board.platform`) | `holi` | `getprop ro.board.platform` |
| SoC | Qualcomm Snapdragon 695 | `soc_id=507`, `machine=BLAIR`, `ro.hardware=qcom` |
| Architecture | ARM64 (`arm64-v8a` / `aarch64`) | `uname -m` |
| Partition Scheme | A/B dynamic partitions (`_a` / `_b`), FBE encrypted `/data` | `ro.build.ab_update=true`, `ro.crypto.state=encrypted` |
| Audio Sound Card | `holi-qrdsku1-snd-card` | `/proc/asound/cards` |
| Receiver Amplifier (I2C) | `2-0059` (`dev_index=0`, `real_addr=0x58`, chip ID `0x76`) | `/sys/bus/i2c/devices/2-0059`, `dmesg` |
| Loudspeaker Amplifier (I2C) | `2-005b` (`dev_index=1`, `real_addr=0x5a`, chip ID `0x76`) | `/sys/bus/i2c/devices/2-005b`, `dmesg` |

---

## 2. Verified ROM & Repair Environment (Observed Working State)

| Component | Verified Value |
| :--- | :--- |
| ROM | LineageOS `24.0-20261128-NIGHTLY-luigi` |
| Android Version / SDK | Android `17` / SDK `37` |
| Kernel | `5.4.302-qgki-g22bfaae83596` |
| SELinux | `Enforcing` (`getenforce`) |
| Root Solution | APatch `11282` (`/data/adb/apd`) |
| Active Metamodule | `magic_mount_rs` `v4.2.0-980` (`versionCode=402000`) |
| Firmware Module | `aw87xxx_firmware` `v1.0` (`versionCode=1`) |
| Preserved Unrelated Module | `ubuntu-chroot` (`v4.4`) |
| Awinic Driver | `/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko` (driver `v2.6.0`) |
| Requested Firmware Filename | `aw87xxx_acf.bin` |
| Partition Layout | `/vendor` (EROFS RO), `/vendor_dlkm` (EROFS RO), standalone `/odm` (EROFS RO), `/system/odm` absent |
| Mounted Target Path | `/odm/firmware/aw87xxx_acf.bin` (`2340` bytes, `u:object_r:system_file:s0`) |
| Mounted Target SHA-256 | `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b` |

---

## 3. What Is Specific to This Repair

- Providing `aw87xxx_acf.bin` via a minimal APatch module (`aw87xxx_firmware`) at `system/odm/firmware/aw87xxx_acf.bin`.
- Using **Magic Mount RS** (`v4.2.0-980`) with `mountsource = "APatch"`, `umount = false`, `partitions = []`, `extra_mount = []`.
- Relying on APatch's `post-fs-data` / `post-mount` stage running around `~5.9–6.9s` after kernel boot, inside `aw87xxx_dlkm`'s `aw87xxx_fw_load_retry` retry window (`~3.8s` to `~13.1s`).

---

## 4. What May Change After a Future ROM Update

Do **not** assume future ROM builds will match every detail above:

1. **The ROM itself may fix the bug:** A future LineageOS build or vendor/odm update may already include `/odm/firmware/aw87xxx_acf.bin` (or place it in `/vendor/firmware/`). Always check before installing this module.
2. **Kernel or driver changes:** A new kernel (`5.4` or newer GKI) or updated `aw87xxx_dlkm.ko` could change the requested firmware filename, retry timing, or ACF format version, or move the module out of `/vendor_dlkm/lib/modules/`.
3. **Kernel firmware search path (`firmware_class.path`):** On this ROM `/odm/firmware` is searched natively, and `/sys/module/firmware_class/parameters/path` is empty. Another ROM could customize `firmware_class.path` or move firmware to `/vendor/firmware/`.
4. **Partition structure:** Another ROM might mount `/odm` via `/system/odm` symlink or fuse `/odm` contents into `/vendor`.
5. **Root / metamodule changes:** Upgrading APatch, switching to KernelSU or Magisk, or updating Magic Mount RS may change metamodule config format (`config.toml`), SELinux contexts, or mount timing relative to `aw87xxx_fw_load_retry`.
