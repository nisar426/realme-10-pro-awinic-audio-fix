# Stock OTA Source, Metadata, and Extraction

## 1. Redistribution Policy

The stock OTA package and its extracted binaries (including `aw87xxx_acf.bin`) are proprietary intellectual property of Realme / OPPO / Awinic / Qualcomm.

- **Do not** commit or upload the full OTA ZIP or `aw87xxx_acf.bin` to a public (or private) GitHub repository unless you have explicit redistribution rights.
- This repository stores **only** the metadata, expected SHA-256 checksums, and scripts to extract and verify the file locally from an OTA you obtain yourself.

---

## 2. Verified Stock OTA Metadata

Extracted directly from `META-INF/com/android/metadata` inside the matching stock OTA package:

| Field | Value |
| :--- | :--- |
| Archive Filename | `591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip` |
| Archive Size | `5,896,411,340` bytes (`payload.bin`: `5,896,405,401` bytes) |
| Product (`product_name`) | `RMX3660` |
| Device (`pre-device`) | `RE588BL1` |
| OPLUS Project Number | `22667` |
| Android Version (`android_version`) | `14` (`post-sdk-level=34`) |
| OS Version (`os_version`) | `V14.0.0` |
| Version Name (`version_name`) | `RMX3660_14.0.0.901(EX01)` |
| OTA ID (`ota-id`) | `RMX3660_11.C.88_8880_202408171746` |
| Incremental (`post-build-incremental`) | `T.R4T2.1927be9-3bb5_697a2` |
| Build Fingerprint (`post-build`) | `realme/RMX3660/RE588BL1:14/UKQ1.230924.001/T.R4T2.1927be9-3bb5_697a2:user/release-keys` |
| OTA Type | `AB` (`payload.bin` A/B full OTA) |

---

## 3. Target Firmware File Checksum

| Path inside `odm.img` | Size | SHA-256 |
| :--- | :--- | :--- |
| `firmware/aw87xxx_acf.bin` | `2340` bytes | `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b` |

---

## 4. Obtaining the OTA Legitimately

1. **Official Realme / OPPO OTA Channels:** Download the full stock firmware / OTA package for `RMX3660` (`RMX3660_14.0.0.901(EX01)` / `RMX3660_11.C.88`) via official Realme software update servers or Realme community/support mirrors.
2. **If the exact OTA build is unavailable:**
   - Look for another official `RMX3660` (`RE588BL1`, project `22667`) Android 13/14 full OTA containing `payload.bin` -> `odm.img` -> `firmware/aw87xxx_acf.bin`.
   - Always check the extracted `aw87xxx_acf.bin` SHA-256 against `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b` first.
   - If a newer official RMX3660 OTA ships a different `aw87xxx_acf.bin` hash, inspect it before use (verify `M666` ACF header, target device `aw87390`, and test via `dmesg` that `aw_check_data_v_0_0_0_1` and `aw87xxx_fw_load` succeed). **Never** blindly substitute an ACF binary from an unrelated phone model.

---

## 5. Automated Local Extraction (Recommended)

Use the helper script in this repository (requires `unzip`, `payload-dumper-go`, and `fsck.erofs` from `erofs-utils`, or `7z` / root loop mount):

```bash
./scripts/extract-acf-from-ota.sh /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip
```

By default, it writes to `./firmware/aw87xxx_acf.bin` and verifies the exact SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`).

---

## 6. Manual Extraction Steps

If extracting by hand on Linux:

1. **Extract `payload.bin`** from the OTA ZIP:
   ```bash
   unzip /path/to/591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip payload.bin -d ./ota_work
   ```
2. **Dump only `odm.img`** using `payload-dumper-go` (`https://github.com/ssut/payload-dumper-go`):
   ```bash
   payload-dumper-go -partitions odm -output ./odm_extract ./ota_work/payload.bin
   ```
3. **Extract `odm.img` (EROFS)** without root using `fsck.erofs` (`erofs-utils`):
   ```bash
   fsck.erofs --extract=./odm_contents ./odm_extract/odm.img
   ```
   *(Alternatively, mount read-only as root: `sudo mount -o loop,ro ./odm_extract/odm.img /mnt/odm` and copy `/mnt/odm/firmware/aw87xxx_acf.bin`.)*
4. **Verify SHA-256:**
   ```bash
   sha256sum ./odm_contents/firmware/aw87xxx_acf.bin
   # Expected: a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b
   ```
5. **Never flash the stock OTA** or write `odm.img` to your device's partitions.
