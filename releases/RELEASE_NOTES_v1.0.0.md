# v1.0.0 — Verified RMX3660 Awinic Audio Fix

Verified systemless firmware restoration setup for restoring missing Awinic smart-PA configuration (`aw87xxx_acf.bin`) on the **Realme 10 Pro 5G** (`RMX3660` / `RE588BL1` / `luigi`).

---

## Supported & Verified Configuration

- **Device:** Realme 10 Pro 5G (`RMX3660` / `RE588BL1`, codename `luigi`, board `holi`, Snapdragon 695, ARM64)
- **Verified ROM:** LineageOS `24.0-20261128-NIGHTLY-luigi` (Android `17`, SDK `37`, kernel `5.4.302-qgki-g22bfaae83596`, SELinux `Enforcing`)
- **Required Root Solution:** APatch (`11282` verified)
- **Required Metamodule:** Magic Mount RS `v4.2.0-980` (`magic_mount_rs-4.2.0-980-arm64.zip`, `mountsource = "APatch"`, `umount = false`, `partitions = []`, `extra_mount = []`)
- **Target Mount Destination:** `/odm/firmware/aw87xxx_acf.bin` (module path: `system/odm/firmware/aw87xxx_acf.bin`)
- **Awinic Devices Verified in Kernel Logs:** `2-0059` (receiver) and `2-005b` (loudspeaker), chip ID `0x76`

---

## Exact Firmware & Package Checksums

| File | Size | SHA-256 | Public Release Status |
| :--- | :--- | :--- | :--- |
| `magic_mount_rs-4.2.0-980-arm64.zip` | `1,691,730` bytes | `c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074` | Available via upstream GPL-v3 release (`Tools-cx-app/meta-magic_mount-rs` `v4.2.0`) |
| `aw87xxx_acf.bin` | `2,340` bytes | `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b` | **NOT included** in public release (proprietary Realme/Awinic binary) |
| `aw87xxx_firmware-v1.0.zip` | `1,314` bytes | `d34764a68b35c618f5be908b435060c9d0308d780290f077c48e2b1b3a329a4b` | **NOT hosted** in public release (built privately by maintainer with verified ACF) |
| `SHA256SUMS.txt` | — | — | Included in repository (`releases/SHA256SUMS.txt`) |

> **Copyright Notice:** Because redistribution permission for the proprietary `aw87xxx_acf.bin` extracted from Realme stock OTA `591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip` is not established, the firmware binary and the pre-packed `aw87xxx_firmware-v1.0.zip` containing it are **not** included in this public release. Maintainers build `aw87xxx_firmware-v1.0.zip` once from their privately held ACF binary via `./scripts/package-module.sh`.

---

## Installation Order & Reboot Requirement

1. Confirm device is `RMX3660` / `RE588BL1` with APatch installed.
2. If Magic Mount RS is **not** already active:
   - If another metamodule (such as legacy `magic_mount`) is installed, uninstall it in APatch Manager and **reboot**.
   - Install `magic_mount_rs-4.2.0-980-arm64.zip` via **APatch Manager -> Modules -> Install from storage** and ensure it is selected as the active metamodule.
   - **Reboot** so APatch activates Magic Mount RS.
3. Install `aw87xxx_firmware-v1.0.zip` via **APatch Manager -> Modules -> Install from storage**.
4. **Reboot**.
5. Test receiver and loudspeaker audio at low volume first.

---

## Known Compatibility Limitations

- Verified specifically on `RMX3660` (`RE588BL1` / `luigi`), LineageOS `24.0` (Android `17` / SDK `37`), kernel `5.4.302-qgki`, and APatch `11282`.
- **Will not mount `/odm` without a compatible metamodule:** Legacy `magic_mount` (`version=2`) requires `/system/odm` symlink and fails on standalone `/odm`; Magic Mount RS (`v4.2.0-980`) is required for APatch on this layout.
- Future Android/LineageOS builds may change kernel version, `aw87xxx_dlkm.ko`, firmware search path, APatch/Magic Mount RS compatibility, or ship `aw87xxx_acf.bin` natively.
- **Verification scope note:** Systemless mounting, SHA-256 integrity, SELinux `Enforcing` compatibility (`u:object_r:system_file:s0`), and kernel ACF profile parsing (`2-0059` and `2-005b`) are verified in device logs; physical loudspeaker/earpiece listening confirmation must be checked directly on the device.
