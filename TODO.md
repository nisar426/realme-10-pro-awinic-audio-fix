# TODO & Recovery Verification Checklist

This checklist tracks both the completed documentation repository tasks and the repeatable verification checklist for future Android / LineageOS ROM updates, reinstalls, or root changes.

## Repository & Documentation Tasks

- [x] Audit live working device state (`RMX3660` / `luigi`, LineageOS 24.0, APatch `11282`) without modifying it
- [x] Verify working `aw87xxx_firmware` module and `/odm/firmware/aw87xxx_acf.bin` SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`)
- [x] Verify stock Android 14 OTA metadata (`591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip`)
- [x] Verify Magic Mount RS (`v4.2.0-980`) source behavior for standalone `/odm` (`system/odm/` built-in handler) and package SHA-256
- [x] Document root cause, Awinic amplifier topology (`2-0059` receiver, `2-005b` speaker, chip ID `0x76`), and kernel logs
- [x] Write standalone manual installation, rollback, verification, troubleshooting, and ROM reinstall guides
- [x] Create read-only diagnostic scripts (`verify-environment.sh`, `verify-firmware.sh`, `verify-installation.sh`, `collect-audio-logs.sh`)
- [x] Create OTA extraction and reproducible module packaging scripts (`extract-acf-from-ota.sh`, `package-module.sh`)
- [x] Exclude proprietary OTA/ACF binaries from Git and document legal redistribution status
- [x] Scan repository for personal system paths, ADB serials, IPs, and secrets
- [ ] User step: Review license/redistribution notes and push local Git repository to GitHub (no `gh` CLI or GitHub SSH key configured on host)
- [ ] User step: Physically confirm audible loudspeaker and earpiece receiver playback at low volume if not yet re-tested after your latest ROM session

---

## Future ROM Update / Reinstall Verification Checklist

After any LineageOS update, dirty flash, clean flash, Android version upgrade, or root/metamodule change, work through this list **before** assuming the fix is needed or blindly reinstalling old files:

- [ ] Check device model (`RMX3660` / `RE588BL1`) and codename (`luigi`)
- [ ] Check Android version, SDK level, and kernel version (`uname -r`)
- [ ] Check whether `/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko` (or updated driver path) exists
- [ ] Check whether the driver still requests `aw87xxx_acf.bin` (`dmesg | grep -i -E 'aw87|awinic|acf'`)
- [ ] Check whether the new ROM already ships `/odm/firmware/aw87xxx_acf.bin` or `/vendor/firmware/aw87xxx_acf.bin`
- [ ] Check the active firmware file location and `firmware_class.path` (`/sys/module/firmware_class/parameters/path`)
- [ ] Check APatch version or alternative root compatibility (`apd`, KernelSU, Magisk)
- [ ] Check Magic Mount RS compatibility with the new Android SDK and root solution
- [ ] Back up existing working modules and metamodule config (`/data/adb/modules/`, `/data/adb/metamodule`, `/data/adb/magic_mount/config.toml`)
- [ ] Install or restore the metamodule if necessary (only one metamodule active in APatch)
- [ ] Package or verify `aw87xxx_firmware-v1.0.zip` locally using your verified stock ACF (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`) and install it
- [ ] Reboot once
- [ ] Verify `/odm/firmware/aw87xxx_acf.bin` is mounted (`./scripts/verify-installation.sh`)
- [ ] Verify driver profile loading (`acf parse succeed`, `get profile count=[6]`, `profile_cfg` loaded for `2-0059` and `2-005b`)
- [ ] Test both earpiece receiver and loudspeaker playback at low volume first
- [ ] Save new environment and audio logs (`./scripts/collect-audio-logs.sh`) for future reference
