# `aw87xxx_firmware` Module Template

This directory contains the verified `module.prop` metadata for the minimal APatch firmware module.

## Installed Layout

When packaged with `scripts/package-module.sh`, the resulting `aw87xxx_firmware-v1.0.zip` contains **only**:

```text
aw87xxx_firmware/
├── module.prop
└── system/
    └── odm/
        └── firmware/
            └── aw87xxx_acf.bin
```

`aw87xxx_acf.bin` is excluded from Git for copyright/redistribution reasons and is injected during local packaging from your verified `firmware/aw87xxx_acf.bin` (`2340` bytes, SHA-256 `a36245905d7359c98ee2e0217a6df5a1ecae05ee6248c3479db9aead666d4a5b`).

## Why `system/odm/firmware/aw87xxx_acf.bin`?

Magic Mount RS (`v4.2.0-980`) defines `("odm", false)` in `BUILTIN_PARTITIONS` (`src/framework/mount/collect.rs`), which scans `<module>/system/odm/` and mounts it onto `/odm` even when `/system/odm` does not exist on the ROM. No `.replace` or `.remove` markers are used, preserving existing `/odm/firmware/tp` touchpanel firmware.
