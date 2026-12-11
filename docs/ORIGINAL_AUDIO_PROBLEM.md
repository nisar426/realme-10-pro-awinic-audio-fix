# Original Audio Problem

## Symptom

On Realme 10 Pro 5G (`RMX3660` / `luigi`) running LineageOS 24.0:

- Built-in **loudspeaker** produced no sound (media, ringtones, alarms, notifications all silent).
- Built-in **earpiece receiver** produced no sound (voice calls / earpiece audio silent).
- Bluetooth or wired/USB audio could still operate normally because they do not depend on the internal Awinic speaker/receiver power amplifiers.

---

## Hardware & Driver Topology

The phone uses two Awinic smart power amplifiers (PAs) on I2C bus 2 driven by `/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko` (driver `v2.6.0`):

| I2C Address | Real I2C Addr | `dev_index` | Function | Probed Chip ID |
| :--- | :--- | :--- | :--- | :--- |
| `2-0059` | `0x58` | `0` | Receiver (earpiece) | `0x76` (`pid_76` class) |
| `2-005b` | `0x5a` | `1` | Loudspeaker | `0x76` (`pid_76` class) |

Both chips probe cleanly over I2C at boot (~`3.78–3.85s`) and report `read chipid[0x76] succeed`. Because I2C probing succeeds and chip IDs read cleanly, the hardware amplifiers themselves are responsive—the failure is missing firmware configuration, not dead silicon.

---

## Kernel Failure Logs (Before Fix)

During boot and whenever Android's Audio HAL attempted to enable speaker or receiver playback, `dmesg` recorded:

```text
aw87xxx_pa 2-005b: Direct firmware load for aw87xxx_acf.bin failed with error -2
aw87xxx_pa 2-005b: Falling back to sysfs fallback for: aw87xxx_acf.bin
aw87xxx_pa 2-0059: Direct firmware load for aw87xxx_acf.bin failed with error -2
aw87xxx_pa 2-0059: Falling back to sysfs fallback for: aw87xxx_acf.bin

[Awinic] [2-0059]aw87xxx_fw_load_retry: can not load firmware,please check name or file exists
[Awinic] [2-005b]aw87xxx_fw_load_retry: can not load firmware,please check name or file exists

[Awinic] [2-005b]aw87xxx_acf_get_profile_count: profile_cfg not load
[Awinic] [2-0059]aw87xxx_acf_get_profile_count: profile_cfg not load

[Awinic] aw87389_rcv_mode_set: set profile[Music] failed
[Awinic] aw87389_spk_mode_set: set profile[Music] failed
```

---

## Technical Breakdown

1. **What `error -2` means:**
   In Linux errno values, `2` is `ENOENT` ("No such file or directory"). Kernel `request_firmware` searched the standard firmware paths (`/vendor/firmware`, `/odm/firmware`, etc.) for `aw87xxx_acf.bin` and could not find it anywhere.
2. **What Awinic amplifier firmware / ACF is:**
   The Awinic `aw87xxx` smart PA driver does not hardcode register sequences for speaker protection, gain, boost voltage, or operating modes. Instead, it loads an **ACF** (Awinic Configuration File), `aw87xxx_acf.bin`, containing tuned register profiles (`Music`, `Voice`, `Bypass`, `Fm`, `Receiver`, `Off`) for each amplifier instance.
3. **Why both receiver and loudspeaker stopped producing sound:**
   When `aw87xxx_fw_load_retry` exhausts its retries without finding `aw87xxx_acf.bin`, `profile_cfg` stays unloaded (`aw87xxx_acf_get_profile_count` returns `-22` / `EINVAL`). Whenever Android's mixer (`mixer_paths_qrdsku1.xml`) sets `aw87xxx_rcv_switch` or `aw87xxx_spk_switch` (`aw87389_rcv_mode_set` / `aw87389_spk_mode_set`), the driver fails with `set profile[Music] failed` and leaves both amplifiers powered down / muted (`Off`).
4. **Why AudioFlinger routing alone could not prove audio worked:**
   Android's `AudioFlinger` (`dumpsys media.audio_flinger`) and Qualcomm's DSP/ADSP pipeline can still open PCM output threads (`AudioOut_D`), select `speaker` or `earpiece`, and increment `Frames written` with `Errors: 0` even while the external I2C power amplifiers remain powered down because of missing ACF profiles. Verification therefore requires checking **both** kernel ACF loading (`dmesg` / `sysfs`) **and** physical sound output from both transducers.

---

## Hardware Compatibility Scope

Observed evidence supports only what was directly verified on this device:
- Both `2-0059` and `2-005b` read chip ID `0x76` (`pid_76` class).
- The stock `RMX3660` ACF contains 12 DDT entries targeting `aw87390`.
- `/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko` includes support for `aw87390`, `aw87389`, and `g_aw_pid_76_product`.

Do not assume this same ACF binary applies to other device models or different amplifier chip IDs without verifying I2C probe logs and chip IDs first.
