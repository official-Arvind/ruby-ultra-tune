# Ruby Ultra Tune — v3.0.3

Zero-daemon, demand-driven 120Hz smoothness engine, F2FS/installd freeze fix, and immutable flashlight & hotspot thermal control for **Xiaomi Redmi Note 12 Pro 5G (`ruby` / MT6877 Dimensity 1080 / HyperOS 2.0)**.

> **Device-specific module:** Built specifically for `ruby` (MT6877 / Dimensity 1080). Compatible with **Magisk**, **KernelSU**, and **APatch** (includes native zero-port WebUI).

## Highlights
- **Unbreakable Flashlight & Hotspot Control:** Locks `/sys/class/thermal/thermal_message/temp_state` to `0` via `chattr +i` immutable bind mount so `PowerKeeper` never kills your flashlight or hotspot, while `mi_thermald` stays running for safe charging and hardware thermal protection.
- **Anti-Reset 120Hz Scheduler & PowerHAL Tuning:** Zero static CPU/GPU frequency floors, zero background daemons. Locks `schedutil` rate limits (`0444`) against MediaTek `perfmgr` resets (`1ms / 18ms` Balanced, `1ms / 14ms` Battery, `0.5ms / 25ms` Snappy), pairs `FPSGO` + `GED` dynamic GPU scaling, and overlays `/vendor/etc/powerscntbl.xml` (`UCLAMP_MIN_TA=35` on touch, tightened `PROCESS_CREATE` holds) to prevent CPU0 max-clock pinning and thermal throttling.
- **UI Freeze & I/O Stall Elimination:** Isolates `dex2oat` to little cores `0-5`, raises `vm.watermark_scale_factor=125` and `vm.extra_free_kbytes=65536` to cut synchronous `allocstall` freezes, and tames F2FS urgent-GC (`gc_urgent_sleep_time=250`, `max_victim_search=1024`).
- **Native Zero-Port WebUI:** Live profile switching (Balanced / Battery / Snappy), telemetry dashboard, and one-tap Safe AOT compilation inside KernelSU, APatch, or MMRL.

## Verification Log
After reboot, check `/data/adb/tune/boot_verify.log` — every tuned node logs `OK`, `FAIL`, or `MISS` explicitly.

## License
MIT
