# Firmware Copyright & Redistribution Policy

## 1. Proprietary Binary Status (`aw87xxx_acf.bin`)

The amplifier configuration file `aw87xxx_acf.bin` (`2340` bytes, SHA-256 `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`) originates from proprietary Realme / OPPO / Awinic firmware shipped inside the stock Android 14 OTA for `RMX3660` (`591_sign_RMX3660_11_C_OTA_1100_all_yxkimI_00011011.zip`).

- Extracting a file from a stock OTA does **not** grant redistribution rights.
- Neither this repository's [MIT License](../LICENSE) nor hosting on GitHub (public or private) grants permission to redistribute Realme, OPPO, Awinic, or Qualcomm binaries.
- Because redistribution permission has **not** been confirmed, **neither `aw87xxx_acf.bin` nor a pre-built `aw87xxx_firmware-v1.0.zip` containing `aw87xxx_acf.bin` is committed to this public Git repository or uploaded to public GitHub Releases.**

---

## 2. Maintainer vs. End-User Responsibilities

- **One-Time Maintainer Preparation:**
  The repository owner (or a maintainer who holds their own legally obtained stock OTA / `aw87xxx_acf.bin`) uses `./scripts/extract-acf-from-ota.sh` and `./scripts/package-module.sh` once to build `aw87xxx_firmware-v1.0.zip` locally for personal/private distribution.
- **Public Repository Contents:**
  This public repository provides the verified `module.prop` template, SHA-256 checksums, end-user APatch Manager installation guides, release notes, rollback instructions, and optional maintainer scripts.
- **No Substitution:**
  Never substitute an `aw87xxx_acf.bin` from another device model or unverified source. Always verify the exact SHA-256 (`a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`).

---

## 3. Third-Party Open-Source Software

- **Magic Mount RS (`magic_mount_rs-4.2.0-980-arm64.zip`):**
  Upstream project [`Tools-cx-app/meta-magic_mount-rs`](https://github.com/Tools-cx-app/meta-magic_mount-rs) is licensed under **GPL-v3** (`SPDX-License-Identifier: GPL-v3`). Official release asset URL:
  `https://github.com/Tools-cx-app/meta-magic_mount-rs/releases/download/v4.2.0/magic_mount_rs-4.2.0-980-arm64.zip`
  (SHA-256: `c993fdf40a47a902e70600ed6f1c2902ef382d71c8b165c6197857d1a6dec074`).
- **APatch:** Governed by the upstream [`bmax121/APatch`](https://github.com/bmax121/APatch) license.
