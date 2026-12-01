# Ruby Ultra Tune — v3.0 Stable

Zero-daemon, demand-driven 120Hz smoothness engine, F2FS/installd freeze fix, and immutable flashlight & hotspot thermal control for **Xiaomi Redmi Note 12 Pro 5G (`ruby` / MT6877 Dimensity 1080 / HyperOS 2.0)**.

## Highlights
- **Unbreakable Flashlight & Hotspot Control:** Locks `/sys/class/thermal/thermal_message/temp_state` to `0` via `chattr +i` immutable bind mount so `PowerKeeper` never kills your flashlight or hotspot, while `mi_thermald` stays running for safe charging & hardware thermal protection.
- **Zero-Jitter 120Hz Without Battery Drain:** Zero static CPU/GPU frequency floors, zero background daemons. Uses MediaTek `PPM_POLICY_SYS_BOOST`, `FPSGO` frame-deadline rescue, `GED` dynamic GPU scaling (385 MHz cool idle -> 950 MHz on load), progressive `schedutil` (`1ms / 20ms`), and a systemless `/vendor/etc/powerscntbl.xml` scroll-boost overlay.
- **Play Store Install + Gallery Freeze Fix:** Eliminates `walk_component` F2FS D-state deadlocks by isolating `dex2oat` to little cores `0-5` (`256m` heap), tuning F2FS checkpoints & dirty writeback, prioritizing UFS reads over background writes, and enabling `usap_pool_enabled=true`.

## Verification Log
After reboot, check `/data/adb/tune/boot_verify.log` — every tuned node logs `OK`, `FAIL`, or `MISS` explicitly.
