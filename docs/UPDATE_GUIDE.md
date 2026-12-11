# Updating the Firmware Module

This guide explains how to update the `aw87xxx_firmware` module on a device where APatch and Magic Mount RS are already active.

---

## Updating `aw87xxx_firmware` (No Terminal Required)

1. Download the new `aw87xxx_firmware` module ZIP (`aw87xxx_firmware-vX.Y.zip`) to your phone's storage (for example, `Download/`).
   *(See [FIRMWARE_LICENSE.md](FIRMWARE_LICENSE.md) regarding how the maintainer builds the private module ZIP.)*
2. Open **APatch Manager** -> **Modules** tab.
3. Tap **Install from storage** (bottom install button) and select the new firmware module ZIP.
4. Reboot the device when prompted so APatch promotes the updated module from `modules_update` to `modules`.
5. After reboot, verify both speakers at low volume and confirm `Awinic AW87xxx Firmware` shows the new version and enabled state in APatch Manager.

---

## Updating Magic Mount RS (Only If Needed)

- If `Magic Mount-rs` (`v4.2.0-980`) is already active and working, **do not reinstall it unnecessarily**.
- Only update Magic Mount RS if a newer Android/APatch release requires a newer metamodule version.
- Before updating Magic Mount RS, confirm that `/data/adb/magic_mount/config.toml` keeps:
  ```toml
  mountsource = "APatch"
  umount = false
  partitions = []
  extra_mount = []
  ```
- Never install a second metamodule alongside `magic_mount_rs`; APatch allows only **one** active metamodule.
- Never remove or modify unrelated modules such as `ubuntu-chroot`.
