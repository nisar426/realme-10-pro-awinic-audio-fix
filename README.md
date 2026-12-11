# Realme 10 Pro 5G (RMX3660 / luigi) — Awinic Audio Fix

Ready-to-install APatch module packaging, configuration reference, and recovery documentation for fixing silent loudspeaker and earpiece receiver audio caused by missing `aw87xxx_acf.bin` firmware on **Realme 10 Pro 5G** (`RMX3660` / `RE588BL1` / `luigi`).

---

## Verified Target Configuration

| Component | Verified Value |
| :--- | :--- |
| Device / Model / Product | Realme 10 Pro 5G / `RMX3660` / `RE588BL1` |
| Codename / Board / SoC | `luigi` / `holi` / Qualcomm Snapdragon 695 (ARM64) |
| Tested ROM & Kernel | LineageOS `24.0` (Android `17` / SDK `37`), kernel `5.4.302-qgki` |
| Root & SELinux | APatch `11282`, SELinux `Enforcing` |
| Required Metamodule | Magic Mount RS `v4.2.0-980` (`mountsource = "APatch"`, `umount = false`, `partitions = []`, `extra_mount = []`) |
| Awinic Amplifiers | `2-0059` (receiver) & `2-005b` (loudspeaker), chip ID `0x76` |
| Firmware Destination | `/odm/firmware/aw87xxx_acf.bin` (module path: `system/odm/firmware/aw87xxx_acf.bin`) |
| Verified ACF Checksum | `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b` (`2340` bytes) |

---

## Release Assets & Copyright Notice

The intended installation package uses three assets:

| Asset | Purpose | Availability & License |
| :--- | :--- | :--- |
| `magic_mount_rs-4.2.0-980-arm64.zip` | Required APatch metamodule for standalone `/odm` (`c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074`) | **GPL-v3** — [Download from official upstream v4.2.0 release](https://github.com/Tools-cx-app/meta-magic_mount-rs/releases/download/v4.2.0/magic_mount_rs-4.2.0-980-arm64.zip) |
| `aw87xxx_firmware-v1.0.zip` | Self-contained firmware module (`module.prop` + `system/odm/firmware/aw87xxx_acf.bin`) | **Not included in public Git/Releases** — `aw87xxx_acf.bin` is proprietary Realme/Awinic firmware without confirmed redistribution permission; see [docs/FIRMWARE_LICENSE.md](docs/FIRMWARE_LICENSE.md) |
| `SHA256SUMS.txt` | Verified checksums for all assets | Included at [releases/SHA256SUMS.txt](releases/SHA256SUMS.txt) |

> **One-Time Maintainer Preparation (Not an End-User Step):** Because proprietary Realme/Awinic firmware cannot be redistributed publicly without permission, the repository owner/maintainer builds `aw87xxx_firmware-v1.0.zip` once from their privately held `aw87xxx_acf.bin` using `./scripts/package-module.sh`. Once built, normal end-user installation requires **no terminal commands, no scripts, and no OTA extraction**.

---

## Simple Installation — No Terminal Commands Required

> **Compatibility Prerequisite:** Ensure your **APatch** build and **Magic Mount RS** version are compatible with your installed Android build before installing modules. Never install `magic_mount_rs` as a KernelPatch (`.kpm`) module—use the **Modules** tab in APatch Manager.

### FIRST-TIME INSTALLATION

1. Confirm that your device is **RMX3660 / RE588BL1** and has **APatch** installed.
2. Download the compatible Magic Mount RS ZIP (`magic_mount_rs-4.2.0-980-arm64.zip`) from the [upstream release](https://github.com/Tools-cx-app/meta-magic_mount-rs/releases/download/v4.2.0/magic_mount_rs-4.2.0-980-arm64.zip) (or the release assets if mirrored).
3. Open **APatch Manager**.
4. Install Magic Mount RS and select it as the active metamodule, following the APatch interface. *(APatch allows only **one** active metamodule—if an older metamodule such as `magic_mount` is installed, uninstall it and reboot first. Do not remove unrelated modules such as `ubuntu-chroot`. If Magic Mount RS is already installed and active, skip steps 2–5.)*
5. Reboot if required by APatch.
6. Download **`aw87xxx_firmware-v1.0.zip`** (obtained from your maintainer build or private verified archive).
7. Open **APatch Manager -> Modules -> Install from storage**.
8. Select **`aw87xxx_firmware-v1.0.zip`**.
9. Reboot.
10. Test the **earpiece receiver** and **loudspeaker** at low volume first.

### UPDATES

1. Download the new firmware module ZIP.
2. Install/update it through **APatch Manager -> Modules -> Install from storage**.
3. Reboot.

### ROM REINSTALLATION

1. Reinstall **APatch** and restore root access.
2. Ensure **Magic Mount RS** is the active metamodule (do not reinstall it if already active).
3. Install **`aw87xxx_firmware-v1.0.zip`** via **APatch Manager -> Modules -> Install from storage**.
4. Reboot.

---

## Post-Reboot Verification Checklist

After rebooting, confirm:

- [ ] `Awinic AW87xxx Firmware` (`aw87xxx_firmware`) is enabled in **APatch Manager -> Modules**.
- [ ] `Magic Mount-rs` is active in **APatch Manager -> Modules** (its description shows mounted files/symlinks count).
- [ ] `/odm/firmware/aw87xxx_acf.bin` exists after reboot (`2340` bytes, observed SELinux context `u:object_r:system_file:s0` under SELinux `Enforcing`).
- [ ] File SHA-256 matches `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`.
- [ ] Awinic kernel driver logs `acf parse succeed` / `get profile count=[6]` for both `2-0059` and `2-005b`.
- [ ] Both physical transducers (earpiece receiver and loudspeaker) produce clear audio at low volume.

For detailed checks, see [docs/VERIFICATION.md](docs/VERIFICATION.md).

---

## Documentation Index

| Guide | Purpose |
| :--- | :--- |
| [docs/INSTALLATION_GUIDE.md](docs/INSTALLATION_GUIDE.md) | Full first-time installation instructions (APatch Manager UI + optional ADB) |
| [docs/UPDATE_GUIDE.md](docs/UPDATE_GUIDE.md) | Updating the firmware module (and Magic Mount RS when needed) |
| [docs/ROM_REINSTALL_GUIDE.md](docs/ROM_REINSTALL_GUIDE.md) | Clean flashes, LineageOS OTA updates, and factory resets |
| [docs/VERIFICATION.md](docs/VERIFICATION.md) | Verification checklist, SELinux notes, and kernel log checks |
| [docs/ROLLBACK.md](docs/ROLLBACK.md) | Uninstalling modules, Magic Mount RS failure, APatch Safe Mode, and boot recovery |
| [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) | Resolving `-2` / `ENOENT`, `profile_cfg`, mount, or APatch issues |
| [docs/MAGIC_MOUNT_RS_SETUP.md](docs/MAGIC_MOUNT_RS_SETUP.md) | Why Magic Mount RS is required for standalone `/odm` and verified `config.toml` |
| [docs/DEVICE_INFO.md](docs/DEVICE_INFO.md) | Hardware IDs, verified ROM/kernel state, and what may change across ROM updates |
| [docs/ROOT_CAUSE.md](docs/ROOT_CAUSE.md) | Why audio failed on standalone EROFS `/odm` and boot retry timing |
| [docs/ORIGINAL_AUDIO_PROBLEM.md](docs/ORIGINAL_AUDIO_PROBLEM.md) | Kernel errors, `2-0059` / `2-005b` (`0x76`), and AudioFlinger behavior |
| [docs/ACF_FIRMWARE_EXPLANATION.md](docs/ACF_FIRMWARE_EXPLANATION.md) | Structure of `aw87xxx_acf.bin` (`M666`, 12 DDT entries, `aw87390`) |
| [docs/OTA_SOURCE_AND_METADATA.md](docs/OTA_SOURCE_AND_METADATA.md) | Stock Android 14 OTA metadata and maintainer extraction details |
| [docs/FIRMWARE_LICENSE.md](docs/FIRMWARE_LICENSE.md) | Copyright status and why proprietary ACF blobs are excluded from public releases |
| [docs/UPDATE_AND_ROM_REINSTALL_GUIDE.md](docs/UPDATE_AND_ROM_REINSTALL_GUIDE.md) | Combined update & ROM reinstall reference checklist |
| [releases/README.md](releases/README.md) | Release assets and maintainer packaging workflow |
| [TODO.md](TODO.md) | Remaining maintainer tasks and future ROM update checklist |

---

## Optional Maintainer Tools (`scripts/`)

Terminal scripts in `scripts/` are **strictly optional** maintainer/debugging utilities (not required for end-user installation):

- `scripts/package-module.sh` — Maintainer tool to build `aw87xxx_firmware-v1.0.zip` from a privately held verified `aw87xxx_acf.bin`.
- `scripts/extract-acf-from-ota.sh` — Maintainer tool to extract and verify `aw87xxx_acf.bin` from a local RMX3660 stock OTA.
- `scripts/verify-firmware.sh` — Read-only ACF size and SHA-256 verifier.
- `scripts/verify-environment.sh` — Read-only ADB environment/driver audit.
- `scripts/verify-installation.sh` — Read-only ADB mount and Awinic `dmesg` verifier.
- `scripts/collect-audio-logs.sh` — Read-only diagnostic log collector.

---

## License

Original documentation, shell scripts, and module metadata templates are licensed under the **MIT License** ([LICENSE](LICENSE)). Proprietary OEM firmware and third-party binaries remain under their respective licenses ([docs/FIRMWARE_LICENSE.md](docs/FIRMWARE_LICENSE.md)).
