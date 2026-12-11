# Changelog

All notable changes to this recovery documentation and module packaging repository are documented here.

## [1.0.1] - 2026-12-11

### Release-Oriented Installation & Documentation Reorganization
- Added prominent **"Simple Installation — No Terminal Commands Required"** guide in `README.md` covering first-time installation, module updates, and ROM reinstallation purely via APatch Manager.
- Split update and ROM reinstall documentation into dedicated guides: `docs/UPDATE_GUIDE.md` and `docs/ROM_REINSTALL_GUIDE.md` (preserving `docs/UPDATE_AND_ROM_REINSTALL_GUIDE.md`).
- Added `docs/FIRMWARE_LICENSE.md` documenting proprietary Realme/Awinic ACF redistribution restrictions vs. GPL-v3 Magic Mount RS and MIT docs/scripts.
- Added `releases/SHA256SUMS.txt` and `releases/RELEASE_NOTES_v1.0.0.md` for GitHub Release `v1.0.0 — Verified RMX3660 Awinic Audio Fix`.
- Clarified observed SELinux behavior (`Enforcing`, `/odm/firmware/aw87xxx_acf.bin` labeled `u:object_r:system_file:s0`) in `docs/VERIFICATION.md`.
- Clarified source-verified vs. physically tested APatch Safe Mode behavior in `docs/ROLLBACK.md` (including impact on unrelated modules like `ubuntu-chroot`).

## [1.0.0] - 2026-12-10

### Verified Working Recovery Baseline
- Documented Awinic smart-PA firmware failure (`aw87xxx_acf.bin`, error `-2` / `ENOENT`) on Realme 10 Pro 5G (`RMX3660` / `RE588BL1` / `luigi`) running LineageOS 24.0 (Android 17, SDK 37, kernel `5.4.302-qgki`, APatch `11282`).
- Documented stock Android 14 OTA metadata (`591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip`, `RMX3660_14.0.0.901(EX01)`, `T.R4T2.1927be9-3bb5_697a2`) and verified ACF SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`, 2340 bytes).
- Verified migration from legacy `magic_mount` to `magic_mount_rs` `v4.2.0-980` (`Tools-cx-app/meta-magic_mount-rs`) under APatch `11282` while preserving `ubuntu-chroot`.
- Verified systemless mount of `/odm/firmware/aw87xxx_acf.bin` via `modules/aw87xxx_firmware` (`system/odm/firmware/aw87xxx_acf.bin`) with SELinux `Enforcing`.
- Added read-only diagnostic scripts, OTA extraction script, reproducible module packager, rollback guide, troubleshooting guide, and ROM reinstall checklist.
