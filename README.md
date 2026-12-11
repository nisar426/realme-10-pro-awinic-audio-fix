# Realme 10 Pro 5G (RMX3660 / luigi) — Awinic Audio Recovery Guide

A reproducible, self-contained manual repair guide, diagnostic toolkit, and APatch module template for restoring missing Awinic amplifier firmware (`aw87xxx_acf.bin`) on the **Realme 10 Pro 5G** (`RMX3660` / `RE588BL1` / `luigi`) running custom ROMs such as LineageOS.

> **Important:** Proprietary firmware blobs (`aw87xxx_acf.bin`), stock OTA packages, and third-party ZIPs are **not** redistributed in this repository. You must extract `aw87xxx_acf.bin` locally from an official stock OTA obtained for your device and verify its SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`) before packaging and installing the module.

---

## Why Audio Stops Working

On the verified setup (`RMX3660`, LineageOS 24.0, Android 17, kernel `5.4.302-qgki`), the Awinic smart-PA kernel module (`/vendor_dlkm/lib/modules/aw87xxx_dlkm.ko`, driver `v2.6.0`) probes two I2C amplifier chips (`2-0059` receiver and `2-005b` loudspeaker, both reporting chip ID `0x76`) and requests `aw87xxx_acf.bin` from the kernel firmware search path (`/odm/firmware/aw87xxx_acf.bin`).

When the custom ROM's standalone EROFS `/odm` partition omits `aw87xxx_acf.bin`:

- Kernel `request_firmware` fails with `-2` (`ENOENT`).
- `profile_cfg` never loads (`0` amplifier profiles available).
- AudioFlinger still routes PCM streams cleanly without framework errors, but both amplifiers stay unconfigured (`set profile[Music] failed`) and produce **no sound**.

Mounting the matching 2340-byte stock `aw87xxx_acf.bin` systemlessly at `/odm/firmware/aw87xxx_acf.bin` using **Magic Mount RS** (`v4.2.0-980`) under **APatch** (`11282`) restores all 6 Awinic profiles (`Music`, `Voice`, `Bypass`, `Fm`, `Receiver`, `Off`) on both `2-0059` and `2-005b` without touching `/vendor`, `/vendor_dlkm`, or flashing `/odm`.

---

## Repository Layout

```text
realme-10-pro-awinic-audio-fix/
├── README.md
├── LICENSE
├── CHANGELOG.md
├── TODO.md
├── CONTRIBUTING.md
├── docs/
│   ├── DEVICE_INFO.md
│   ├── ORIGINAL_AUDIO_PROBLEM.md
│   ├── ROOT_CAUSE.md
│   ├── OTA_SOURCE_AND_METADATA.md
│   ├── ACF_FIRMWARE_EXPLANATION.md
│   ├── MAGIC_MOUNT_RS_SETUP.md
│   ├── INSTALLATION_GUIDE.md
│   ├── UPDATE_AND_ROM_REINSTALL_GUIDE.md
│   ├── VERIFICATION.md
│   ├── TROUBLESHOOTING.md
│   └── ROLLBACK.md
├── firmware/
│   ├── README.md
│   └── SHA256SUMS
├── modules/
│   └── aw87xxx_firmware/
│       ├── README.md
│       └── module.prop
├── scripts/
│   ├── verify-environment.sh
│   ├── verify-firmware.sh
│   ├── extract-acf-from-ota.sh
│   ├── verify-installation.sh
│   ├── collect-audio-logs.sh
│   └── package-module.sh
└── releases/
    └── README.md
```

---

## Quick Start (Zero-AI Recovery Summary)

1. **Check the device state first** (especially after a ROM update or reinstall):
   ```bash
   ./scripts/verify-environment.sh
   ```
2. **Obtain and verify `aw87xxx_acf.bin`** from your matching RMX3660 stock OTA (`591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip`):
   ```bash
   ./scripts/extract-acf-from-ota.sh /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip
   ./scripts/verify-firmware.sh ./firmware/aw87xxx_acf.bin
   ```
3. **Package the minimal APatch module** (`aw87xxx_firmware-v1.0.zip`):
   ```bash
   ./scripts/package-module.sh ./firmware/aw87xxx_acf.bin
   ```
4. **Install Magic Mount RS (`v4.2.0-980`)** if not already active (see [docs/MAGIC_MOUNT_RS_SETUP.md](docs/MAGIC_MOUNT_RS_SETUP.md) — APatch permits only **one** active metamodule, so uninstall any older metamodule and reboot first).
5. **Install `aw87xxx_firmware-v1.0.zip`** via APatch Manager (or `apd module install`) and reboot.
6. **Verify the mounted firmware and driver loading:**
   ```bash
   ./scripts/verify-installation.sh
   ```
7. **Test loudspeaker and receiver playback at low volume first.**

---

## Documentation Index

| Document | Purpose |
| :--- | :--- |
| [docs/DEVICE_INFO.md](docs/DEVICE_INFO.md) | Hardware, verified ROM/kernel state, and what may change on future updates |
| [docs/ORIGINAL_AUDIO_PROBLEM.md](docs/ORIGINAL_AUDIO_PROBLEM.md) | Exact failure symptoms, kernel logs, and why AudioFlinger logs looked normal |
| [docs/ROOT_CAUSE.md](docs/ROOT_CAUSE.md) | Kernel firmware loading timeline, standalone EROFS `/odm`, and legacy `magic_mount` notes |
| [docs/OTA_SOURCE_AND_METADATA.md](docs/OTA_SOURCE_AND_METADATA.md) | Stock OTA metadata, legitimate sourcing, and extraction instructions |
| [docs/ACF_FIRMWARE_EXPLANATION.md](docs/ACF_FIRMWARE_EXPLANATION.md) | What the 2340-byte Awinic ACF contains (`M666`, 12 DDT entries, `aw87390`, `0x76`) |
| [docs/MAGIC_MOUNT_RS_SETUP.md](docs/MAGIC_MOUNT_RS_SETUP.md) | Why Magic Mount RS works for standalone `/odm`, `system/odm/` layout, and APatch config |
| [docs/INSTALLATION_GUIDE.md](docs/INSTALLATION_GUIDE.md) | Step-by-step manual installation (ADB + PC and phone-only APatch Manager) |
| [docs/UPDATE_AND_ROM_REINSTALL_GUIDE.md](docs/UPDATE_AND_ROM_REINSTALL_GUIDE.md) | Mandatory verification workflow after LineageOS updates, clean flashes, or root changes |
| [docs/VERIFICATION.md](docs/VERIFICATION.md) | Expected `mountinfo`, `sha256sum`, `dmesg`, `sysfs`, and audio checks |
| [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) | Diagnosis and fixes for common boot, mount, APatch, SELinux, and audio issues |
| [docs/ROLLBACK.md](docs/ROLLBACK.md) | Safe Mode recovery, module removal, and restoring the previous metamodule backup |
| [TODO.md](TODO.md) | Remaining tasks and future ROM update/reinstall checklist |

---

## Safety Rules

- **Never** flash the full stock Android 14 OTA over a custom ROM.
- **Never** overwrite `/vendor`, `/vendor_dlkm`, or the entire `/odm` partition.
- **Never** run `magic_mount_rs` without a subcommand manually from a shell (with no subcommand, it executes systemless mounts).
- **Never** silently substitute an unverified `aw87xxx_acf.bin` from another device model.
- Always keep a backup of working modules and `/data/adb/metamodule` before changing metamodules.

---

## License

Documentation, shell scripts, and module metadata templates in this repository are licensed under the **MIT License** — see [LICENSE](LICENSE). Proprietary firmware binaries and third-party tools are not covered by this license and remain the property of their respective owners.
