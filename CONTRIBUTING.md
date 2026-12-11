# Contributing

Contributions that improve accuracy, clarity, script portability, or compatibility notes for other Realme 10 Pro 5G (`RMX3660` / `luigi`) ROMs are welcome.

## Rules for Contributors

1. **No proprietary firmware or OTA files:** Never commit `aw87xxx_acf.bin`, `payload.bin`, `.img` partitions, `.ko` kernel modules, or stock OTA `.zip` files.
2. **No personal data or secrets:** Never commit ADB device serial numbers, IP addresses, Wi-Fi details, private keys, or personal home-directory paths.
3. **Verify everything on real hardware or source code:** Clearly mark verified observations vs. hypotheses. Include exact device model, ROM version, kernel version, root solution, and `dmesg` snippets when reporting behavior on a different ROM.
4. **Keep scripts read-only by default:** Diagnostic scripts must never reboot the device, flash partitions, delete modules, change SELinux enforcement, or write to I2C registers.
