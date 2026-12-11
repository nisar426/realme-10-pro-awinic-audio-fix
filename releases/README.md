# Releases & Local Packaging Workflow

Pre-built module ZIPs containing proprietary Realme/Awinic firmware (`aw87xxx_acf.bin`) and third-party metamodule binaries (`magic_mount_rs-4.2.0-980-arm64.zip`) are not stored in Git.

## Verified Third-Party Metamodule Release

Download `magic_mount_rs-4.2.0-980-arm64.zip` from the official upstream repository:
- Repository: `https://github.com/Tools-cx-app/meta-magic_mount-rs`
- Release tag: `v4.2.0`
- Asset: `magic_mount_rs-4.2.0-980-arm64.zip`
- Verified SHA-256: `c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074`

## Reproducible Local Release Packaging for `aw87xxx_firmware`

1. Obtain and verify `firmware/aw87xxx_acf.bin`:
   ```bash
   ./scripts/extract-acf-from-ota.sh /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip
   ./scripts/verify-firmware.sh ./firmware/aw87xxx_acf.bin
   ```
2. Build and verify `releases/aw87xxx_firmware-v1.0.zip`:
   ```bash
   ./scripts/package-module.sh ./firmware/aw87xxx_acf.bin ./releases
   ```
3. `package-module.sh` automatically:
   - Verifies the input ACF size (`2340` bytes) and SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`)
   - Packages only `module.prop` and `system/odm/firmware/aw87xxx_acf.bin`
   - Runs `unzip -t` integrity testing
   - Verifies the packaged ACF SHA-256 inside the ZIP
   - Writes `releases/aw87xxx_firmware-v1.0.zip.sha256`
4. Verify before installing:
   ```bash
   (cd releases && sha256sum -c aw87xxx_firmware-v1.0.zip.sha256)
   ```
