# Verification Guide

A successful recovery requires verifying **five separate layers**: module activation, file mount, SHA-256 integrity, kernel driver parsing, and real audio output from both transducers.

---

## Automated Verification Script

Run the read-only verification script from your Linux PC:

```bash
./scripts/verify-installation.sh
```

---

## Manual Verification Commands & Expected Output

### 1. Check Mounted File, Permissions, and SELinux Context

```bash
adb shell 'su -c "ls -lZ /odm/firmware /odm/firmware/aw87xxx_acf.bin"'
```

Expected:
- `/odm/firmware/aw87xxx_acf.bin` exists (`2340` bytes, `-rw-r--r--`, `root:root`, `u:object_r:system_file:s0`).
- `/odm/firmware/tp` remains intact (`u:object_r:vendor_file:s0`).

### 2. Verify SHA-256 of Mounted Firmware

```bash
adb shell 'su -c "sha256sum /odm/firmware/aw87xxx_acf.bin"'
```

Expected:

```text
a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b  /odm/firmware/aw87xxx_acf.bin
```

### 3. Verify Systemless Mount Point in `mountinfo`

```bash
adb shell 'su -c "grep \"/odm\" /proc/self/mountinfo"'
```

Expected:
- `/odm` remains `erofs` (`/dev/block/dm-0`).
- `/odm/firmware` is a read-only `tmpfs` (`APatch`).
- `/odm/firmware/tp/*` files are bind-mounted from `erofs` (`/dev/block/dm-0`).
- `/odm/firmware/aw87xxx_acf.bin` is read-only bind-mounted from `/adb/modules/aw87xxx_firmware/system/odm/firmware/aw87xxx_acf.bin` (`f2fs`).

### 4. Verify Active Metamodule and Modules

```bash
adb shell 'su -c "readlink -f /data/adb/metamodule; /data/adb/apd module list; /data/adb/modules/magic_mount_rs/meta-mm modules"'
```

Expected:
- `/data/adb/metamodule` -> `/data/adb/modules/magic_mount_rs`.
- `magic_mount_rs` description shows mounted files/symlinks count (e.g. `[😋 mount files/symbol 2]`).
- `aw87xxx_firmware` shows `"enabled": "true"` and `"is_mounted": true` (`"mode": "magic"`).
- `ubuntu-chroot` (if installed) also shows `"enabled": "true"` and `"is_mounted": true`.

### 5. Verify Kernel Driver Loaded Both Amplifiers (`dmesg` & `sysfs`)

```bash
adb shell 'su -c "dmesg | grep -i -E \"aw87|awinic|acf|profile_cfg\""'
```

Expected key lines for **both** `2-0059` and `2-005b`:

```text
[Awinic] [2-0059]aw_check_data_v_0_0_0_1: acf fimware check succeed
[Awinic] [2-0059]aw_get_prof_count_v_0_0_0_1: get profile count=[6]
[Awinic] [2-0059]aw_parse_acf_v_0_0_0_1: acf parse success
[Awinic] [2-0059]aw87xxx_fw_load: acf parse succeed

[Awinic] [2-005b]aw_check_data_v_0_0_0_1: acf fimware check succeed
[Awinic] [2-005b]aw_get_prof_count_v_0_0_0_1: get profile count=[6]
[Awinic] [2-005b]aw_parse_acf_v_0_0_0_1: acf parse success
[Awinic] [2-005b]aw87xxx_fw_load: acf parse succeed
```

*(Note: A single transient `-2` / `ENOENT` around ~`6.88s` before Magic Mount RS finishes mounting at `~6.89s` is normal as long as `aw87xxx_fw_load: acf parse succeed` follows immediately and no `aw87xxx_fw_load_retry: can not load firmware` or `profile_cfg not load` appears afterward.)*

Check sysfs profiles:

```bash
adb shell 'su -c "cat /sys/bus/i2c/devices/2-0059/profile; echo ---; cat /sys/bus/i2c/devices/2-005b/profile"'
```

Expected: lists all 6 profiles (`Music`, `Voice`, `Bypass`, `Fm`, `Receiver`, `Off`) with `>` marking the active profile.

### 6. Physical Audio Playback Check (Low Volume First)

1. Lower media and call volumes first:
   ```bash
   adb shell 'cmd media_session volume --stream 3 --set 6'
   adb shell 'cmd media_session volume --stream 0 --set 3'
   ```
2. **Loudspeaker:** Play a ringtone, notification, or media track and listen to the bottom/top loudspeaker output.
3. **Earpiece receiver:** Make a voice call or voicemail test call and listen to the earpiece receiver.
