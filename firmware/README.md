# Firmware Directory

Proprietary Realme / Awinic firmware binaries are **not** stored in this repository because no redistribution license is granted by the OEM.

## Expected Local File

When extracted locally from the matching stock OTA (`591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip`), place or generate the file here as:

```text
firmware/aw87xxx_acf.bin
```

Expected properties:
- **Size:** `2340` bytes
- **SHA-256:** `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`

## Commands

Extract from a local OTA archive:

```bash
../scripts/extract-acf-from-ota.sh /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip
```

Verify the extracted file against [SHA256SUMS](SHA256SUMS):

```bash
sha256sum -c SHA256SUMS
# or
../scripts/verify-firmware.sh ./aw87xxx_acf.bin
```
