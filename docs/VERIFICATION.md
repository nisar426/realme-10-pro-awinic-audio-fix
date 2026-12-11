# Verification Guide

## Standard User Checklist (No Terminal Required)

After rebooting, verify the following items:

1. **Firmware module enabled:** Open **APatch Manager -> Modules** and confirm **Awinic AW87xxx Firmware** (`aw87xxx_firmware` `1.0`) is enabled (toggle on, not marked for removal).
2. **Magic Mount RS active:** Confirm **Magic Mount-rs** (`v4.2.0-980`) is enabled and its description shows mounted files/symlinks (for example, `[😋 mount files/symbol 2]`).
3. **Target file exists after reboot:** `/odm/firmware/aw87xxx_acf.bin` is present (`2340` bytes).
4. **Checksum matches:** `/odm/firmware/aw87xxx_acf.bin` has SHA-256 `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`.
5. **Driver loads profile:** Kernel logs confirm `aw87xxx_fw_load: acf parse succeed` and `get profile count=[6]` for both `2-0059` (receiver) and `2-005b` (loudspeaker).
6. **Physical audio works:** Both the **earpiece receiver** and **loudspeaker** produce sound at low volume.

---

## Observed SELinux & Mount Behavior (Verified Reference)

On the verified **LineageOS 24.0 / Android 17 / APatch 11282** system:

- **SELinux mode:** `Enforcing` (`getenforce` -> `Enforcing`).
- **Observed `/odm/firmware/aw87xxx_acf.bin` context:**
  ```text
  -rw-r--r-- 1 root root u:object_r:system_file:s0 2340 /odm/firmware/aw87xxx_acf.bin
  ```
  *(APatch sets `u:object_r:system_file:s0` via `restorecon::restore_syscon` on `$MOD/system` during module installation; `/odm/firmware` `tmpfs` skeleton and mirrored `/odm/firmware/tp` entries retain `u:object_r:vendor_file:s0`.)*
- **Do not** manually alter SELinux policies or `chcon` files unless a specific ROM denial (`avc: denied`) occurs.

---

## Optional Maintainer Verification (ADB / Scripts)

Maintainers and developers debugging over ADB can run the optional read-only script:

```bash
./scripts/verify-installation.sh
```

Or check individual items manually:

```bash
# 1. File permissions, SELinux context, and SHA-256
adb shell 'su -c "ls -lZ /odm/firmware /odm/firmware/aw87xxx_acf.bin; sha256sum /odm/firmware/aw87xxx_acf.bin"'

# 2. Mount table verification (/odm/firmware tmpfs + bind-mounted aw87xxx_acf.bin)
adb shell 'su -c "grep \"/odm\" /proc/self/mountinfo"'

# 3. Kernel Awinic driver load verification
adb shell 'su -c "dmesg | grep -i -E \"aw87|awinic|acf|profile_cfg\""'

# 4. Sysfs profile list for both amplifiers
adb shell 'su -c "cat /sys/bus/i2c/devices/2-0059/profile; echo ---; cat /sys/bus/i2c/devices/2-005b/profile"'
```

### Verification Scope Note

Checking `mountinfo`, `sha256sum`, `dmesg`, `sysfs`, and `dumpsys media.audio_flinger` proves that the firmware is mounted, verified, and parsed into both Awinic amplifiers (`2-0059` and `2-005b`) by the kernel driver. Because automated host tools cannot hear acoustic output from the phone's speakers, **physical playback testing by listening to both the earpiece receiver and loudspeaker is still required** to confirm the transducers themselves produce audio.
