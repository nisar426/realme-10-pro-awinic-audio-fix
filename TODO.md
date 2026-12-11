# TODO & Recovery Verification Checklist

This checklist tracks repository/release tasks and the repeatable verification checklist for future Android / LineageOS ROM updates, reinstalls, or root changes.

## Repository & Release Tasks

- [x] Audit live working device state (`RMX3660` / `luigi`, LineageOS 24.0, APatch `11282`, SELinux `Enforcing`) without modifying it
- [x] Verify working `aw87xxx_firmware` module (`aw87xxx_firmware-v1.0.zip`) and `/odm/firmware/aw87xxx_acf.bin` SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`)
- [x] Verify stock Android 14 OTA metadata (`591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip`)
- [x] Verify Magic Mount RS (`v4.2.0-980`) source behavior for standalone `/odm` (`system/odm/` built-in handler) and package SHA-256
- [x] Document root cause, Awinic amplifier topology (`2-0059` receiver, `2-005b` speaker, chip ID `0x76`), and kernel logs
- [x] Reorganize `README.md` with **"Simple Installation — No Terminal Commands Required"** for first-time install, updates, and ROM reinstalls
- [x] Add dedicated `docs/FIRMWARE_LICENSE.md`, `docs/UPDATE_GUIDE.md`, `docs/ROM_REINSTALL_GUIDE.md`, `releases/SHA256SUMS.txt`, and `releases/RELEASE_NOTES_v1.0.0.md`
- [x] Document observed SELinux context (`u:object_r:system_file:s0`) and distinguish source-verified vs. physically tested Safe Mode behavior
- [x] Create optional maintainer scripts (`verify-environment.sh`, `verify-firmware.sh`, `verify-installation.sh`, `collect-audio-logs.sh`, `extract-acf-from-ota.sh`, `package-module.sh`)
- [x] Exclude proprietary OTA/ACF binaries from public Git/Releases and scan repository for personal system paths, ADB serials, IPs, and secrets
- [ ] **Maintainer / GitHub step:** Push latest commit on `main` to `https://github.com/Nisarking/realme-10-pro-awinic-audio-fix` (if pushing from a host without configured GitHub credentials)
- [ ] **Maintainer / GitHub Release step:** Publish GitHub Release `v1.0.0 — Verified RMX3660 Awinic Audio Fix` using `releases/RELEASE_NOTES_v1.0.0.md`, attaching `releases/SHA256SUMS.txt` (and optionally `magic_mount_rs-4.2.0-980-arm64.zip` under GPL-v3; keep `aw87xxx_acf.bin` / `aw87xxx_firmware-v1.0.zip` private unless Realme/Awinic redistribution permission is obtained)
- [ ] **Physical verification step:** Confirm audible loudspeaker and earpiece receiver playback at low volume on the device if not yet re-tested

---

## Future ROM Update / Reinstall Verification Checklist

After any LineageOS update, dirty flash, clean flash, Android version upgrade, or root/metamodule change, check this list **before** assuming the fix is needed:

- [ ] Check device model (`RMX3660` / `RE588BL1`) and codename (`luigi`)
- [ ] Check Android version, SDK level, and kernel version
- [ ] Check whether `/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko` exists
- [ ] Check whether the driver still requests `aw87xxx_acf.bin`
- [ ] Check whether the new ROM already provides `/odm/firmware/aw87xxx_acf.bin` or `/vendor/firmware/aw87xxx_acf.bin`
- [ ] Check APatch and Magic Mount RS compatibility with the new Android build
- [ ] Back up existing working modules (`/data/adb/modules`, `/data/adb/metamodule`)
- [ ] Ensure Magic Mount RS is active (install once and activate as sole metamodule if wiped)
- [ ] Install `aw87xxx_firmware-v1.0.zip` via APatch Manager -> Modules -> Install from storage
- [ ] Reboot once
- [ ] Confirm `Awinic AW87xxx Firmware` and `Magic Mount-rs` are enabled in APatch Manager
- [ ] Test both earpiece receiver and loudspeaker playback at low volume first
