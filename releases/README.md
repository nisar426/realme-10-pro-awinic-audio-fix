# Releases & Packaging Workflow

## Release Assets Overview

The release structure consists of three assets:

1. **`magic_mount_rs-4.2.0-980-arm64.zip`** (`c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074`)
   - **Purpose:** Required APatch metamodule supporting standalone `/odm` mounts.
   - **License:** **GPL-v3** (`Tools-cx-app/meta-magic_mount-rs`).
   - **Download:** [Official v4.2.0 Release Asset](https://github.com/Tools-cx-app/meta-magic_mount-rs/releases/download/v4.2.0/magic_mount_rs-4.2.0-980-arm64.zip).
2. **`aw87xxx_firmware-v1.0.zip`** (`d34764a68b35c618f5be908b435060c9d0308d780290f077c48e2b1b3a329a4b`)
   - **Purpose:** Self-contained APatch module containing `module.prop` and `system/odm/firmware/aw87xxx_acf.bin`.
   - **Copyright / Public Release Status:** **Not hosted in public GitHub Releases.** Because `aw87xxx_acf.bin` (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`) is proprietary Realme/Awinic firmware without confirmed redistribution permission, the maintainer builds `aw87xxx_firmware-v1.0.zip` once from their privately held ACF binary for private/local installation. See [docs/FIRMWARE_LICENSE.md](../docs/FIRMWARE_LICENSE.md).
3. **`SHA256SUMS.txt`**
   - **Purpose:** Verified SHA-256 checksums for all release files, located at [releases/SHA256SUMS.txt](SHA256SUMS.txt).

See [RELEASE_NOTES_v1.0.0.md](RELEASE_NOTES_v1.0.0.md) for full release notes.

---

## One-Time Maintainer Packaging Workflow (Not an End-User Step)

End users who already have `aw87xxx_firmware-v1.0.zip` do **not** run any scripts or extract an OTA. Maintainers preparing the ready-to-install module ZIP from their privately held `aw87xxx_acf.bin` run:

```bash
# Optional: extract aw87xxx_acf.bin from a locally stored stock OTA if not already extracted
./scripts/extract-acf-from-ota.sh /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip

# Verify the ACF binary (size 2340 bytes, expected SHA-256)
./scripts/verify-firmware.sh ./firmware/aw87xxx_acf.bin

# Build and verify releases/aw87xxx_firmware-v1.0.zip
./scripts/package-module.sh ./firmware/aw87xxx_acf.bin ./releases
```

`package-module.sh` automatically checks input SHA-256, builds `releases/aw87xxx_firmware-v1.0.zip` with only `module.prop` and `system/odm/firmware/aw87xxx_acf.bin`, runs `unzip -t`, verifies the packaged ACF hash inside the ZIP, and outputs `releases/aw87xxx_firmware-v1.0.zip.sha256`.
