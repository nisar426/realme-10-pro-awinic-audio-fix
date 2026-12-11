# Awinic ACF Firmware (`aw87xxx_acf.bin`) Explained

## 1. What an ACF File Is

**ACF** stands for **Awinic Configuration File**. Awinic smart power amplifier drivers (`aw87xxx_dlkm.ko`) separate the kernel driver code from device-specific acoustic and electrical tuning:

- The kernel driver handles I2C communication, chip ID detection, ALSA/kcontrol registration (`aw87xxx_profile_switch_0`, `aw87xxx_profile_switch_1`, etc.), and power sequencing.
- The `aw87xxx_acf.bin` binary supplies the exact register tables, boost settings, and operating profiles calibrated for the specific speaker, receiver, and enclosure of the `RMX3660`.

---

## 2. Observed Structure of the Verified `RMX3660` ACF

Inspecting the verified 2340-byte `aw87xxx_acf.bin` (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`) alongside `aw87xxx_dlkm.ko` (`v2.6.0`) shows:

- **Header Magic:** `M666` (at offset `0x04`)
- **Project / Custom Identifiers (logged by kernel):**
  - `project name: [M666]`
  - `custom name: [LQ]`
  - `author_id: [690]`
- **DDT (Device Data Table):** `12` entries (`0x0c` entries of `64` bytes starting at `0x50`), all targeting device name `aw87390`.
- **Profiles Loaded per Amplifier (`6` profiles each):**
  1. `Music`
  2. `Voice`
  3. `Bypass`
  4. `Fm`
  5. `Receiver`
  6. `Off`

---

## 3. Why `aw87390` in the ACF Matches `pid_76` and `aw87389_*` Mixer Logs

During boot and playback, `dmesg` prints three slightly different names that refer to the same subsystem:

1. **`read chipid[0x76] succeed` / `product is pid_76 class`:** The hardware register chip ID read from both `2-0059` and `2-005b` over I2C.
2. **`product=[aw87390]` inside the ACF:** `aw87xxx_dlkm.ko` maps `pid_76` / `aw87390` entries in the ACF to those two `0x76` amplifiers (`aw_bin_parse parsing success`, `acf parse success`).
3. **`aw87389_rcv_mode_set` / `aw87389_spk_mode_set`:** Function names in Qualcomm's audio machine driver (`machine_dlkm`) matching `mixer_paths_qrdsku1.xml` controls (`aw87xxx_rcv_switch`, `aw87xxx_spk_switch`).

All three layers align cleanly once `aw87xxx_acf.bin` is present at `/odm/firmware/aw87xxx_acf.bin`.

---

## 4. Compatibility Warning

- Do **not** use an `aw87xxx_acf.bin` from another phone model even if it also uses an Awinic PA—register gains, boost limits, and `dev_index` mappings are board-specific and improper values can distort audio or stress the speaker/receiver hardware.
- Always verify the exact SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`) when reusing the stock `RMX3660` file.
