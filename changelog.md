### v3.0.1
- **Eliminated `kswapd0` ZRAM Thrashing:** Tuned `vm.watermark_scale_factor=50`, `vm.swappiness=80`, and `vm.vfs_cache_pressure=70` after 2-week `/proc/vmstat` audit caught 836M `kswapd0` scans.
- **Enforced `dex2oat` Thread Caps Past `system_perf_init`:** Added `system_perf_init.dex2oat-threads=4` / `bg=2` in `system.prop` plus post-boot `resetprop` in `service.sh` so Xiaomi's early-boot daemon can't revert `dex2oat-threads` to `6`.
- **Silenced `logd` Spam:** Added `log.tag.gralloc4=S`, `log.tag.VibratorManagerServiceImpl=S`, and `log.tag.MBrainLocalService=S` to cut `logd` CPU burn.
- **Fixed WebUI Battery Profile Ramp & Added Safe AOT Helper (`scripts/safe_aot.sh`):** Tightened Battery profile to `1000us / 10000us / thr 70` (cutting SystemUI jank from 20.23% to 10.88% and Launcher jank to 4.20%) and added a Safe AOT button that compiles only uncompiled 3rd-party apps while skipping all system apps, Xposed/LSPosed modules, root managers, and hooked/overlay apps.

### v3.0 Stable
- **Zero-Daemon Demand-Driven 120Hz Engine:** Removed Game Mode daemon & watchdogs; enabled `PPM_POLICY_SYS_BOOST`, `FPSGO` frame-deadline rescue, `GED` dynamic GPU scaling (385 MHz idle -> 950 MHz load), and `/vendor/etc/powerscntbl.xml` scroll/install tuning.
- **Immutable Flashlight & Hotspot Thermal Lock:** Locks `/sys/class/thermal/thermal_message/temp_state` to `0` via `chattr +i` bind mount while keeping `mi_thermald` running for safe charging.
- **F2FS / `installd` Full-Phone Freeze Fix:** Safe F2FS checkpoints (`cp_interval=200`, `min_fsync_blocks=20`), read-first UFS `deadline` tuning, trickle dirty writeback (`dirty_ratio=10`), and `dex2oat` little-core isolation (`0-5`, `256m` heap, `usap_pool_enabled=true`).
- **Native Zero-Port APatch/KernelSU WebUI:** Live hardware telemetry, persisted profiles, toggles, and boot log viewer with zero open ports.
