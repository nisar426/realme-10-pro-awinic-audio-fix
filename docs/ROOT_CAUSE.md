# Root Cause Analysis

## 1. Missing Blob on the Custom ROM's `/odm` Partition

On the stock Realme 10 Pro 5G (`RMX3660`) Android 14 firmware, `aw87xxx_acf.bin` lives inside the `/odm` partition at:

```text
/odm/firmware/aw87xxx_acf.bin
```

On the custom LineageOS 24.0 installation:
- `/odm` is a standalone read-only EROFS partition (`/dev/block/dm-0`).
- `/odm/firmware/` exists and contains touchpanel firmware under `/odm/firmware/tp/` (`22667`, `22668`), **but `aw87xxx_acf.bin` is missing**.
- `/vendor` and `/vendor_dlkm` are also read-only EROFS partitions and do not contain `aw87xxx_acf.bin`.

Because `aw87xxx_dlkm.ko` calls Linux `request_firmware("aw87xxx_acf.bin")`, and `/odm/firmware` is part of the kernel's firmware lookup path, the missing file produces `Direct firmware load for aw87xxx_acf.bin failed with error -2` (`ENOENT`).

---

## 2. Why Mounting a Standalone `/odm` File Required Careful Metamodule Selection

On this ROM:
- `/odm` exists at the filesystem root (`/odm/`).
- `/system/odm` **does not exist** (not even as a symlink).

Many older or generic Magisk/APatch mount implementations check `/system/<partition>` symlinks (`vendor`, `product`, `system_ext`, `odm`) before mounting non-system partitions:

```sh
if [ -L "/system/$partition" ] && [ -d "/$partition" ]; then ...
```

The legacy `magic_mount` metamodule (`version=2`, `author=Admirepowered,5ec1cff`) originally installed on the device had `handle_partitions odm` gated behind `[ -L "/system/$partition" ]` in `metainstall.sh` and was insufficient/opaque compared to `magic_mount_rs`, which explicitly handles standalone `/odm` without requiring a `/system/odm` symlink.

---

## 3. Why Systemless Mounting Works Despite Early Driver Probe

At first glance, mounting via an APatch module might appear too late for a kernel driver loaded during early init. Boot logs explain why it succeeds reliably:

1. `aw87xxx_dlkm.ko` probes `2-0059` and `2-005b` at `~3.78s` into boot and schedules `aw87xxx_fw_load_init`.
2. When `aw87xxx_acf.bin` is not yet mounted at `3.78s`, `aw87xxx_fw_load_retry` retries repeatedly across a window lasting until `~13.07s` (observed failed attempts around `6.88s`, `8.93s`, `10.94s`, `12.96s` before giving up at `13.07s`).
3. APatch runs `post-fs-data` and executes the metamodule's `metamount.sh` (`magic_mount_rs`) at `~5.9–6.9s` into boot.
4. On the verified boot log after deploying `aw87xxx_firmware`:
   - `6.880s`: transient `-2` (`ENOENT`) while `magic_mount_rs` is finishing mount setup.
   - `6.899s`: `magic_mount_rs` completes mounting `/odm/firmware/aw87xxx_acf.bin`, and on the very next retry (`19 ms` later), both `2-0059` and `2-005b` pass `aw_check_data_v_0_0_0_1` and parse all 6 profiles.

If a future ROM loads `aw87xxx_dlkm` earlier or shortens the retry count so `13s` shrinks below `post-mount` completion time, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
