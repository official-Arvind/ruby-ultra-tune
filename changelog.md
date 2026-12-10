## v3.1.0 (versionCode 35)
- **Kernel Master Lock for `schedutil` Rate Limits:** Locked `/proc/perfmgr/boost_ctrl/eas_ctrl/debug_schedplus_{up,down}_throttle` (nanoseconds) alongside `fpsgo/fbt/enable_switch_down_throttle=0` and `0444` permissions so MediaTek `perfmgr`/`FPSGO` can no longer override `down_rate_limit_us` back to `1000us` in kernel space.
- **Battery-Mode A55 1800 MHz Efficiency-Knee Ceiling:** Enforces `/proc/ppm/policy/hard_userlimit_max_cpu_freq "0 1800000"` in Battery mode (keeping little cores off the inefficient `2000 MHz` top OPP with zero 120Hz impact) and automatically uncaps (`"0 -1"`) in Balanced and Snappy modes, both on boot and live via WebUI.
- **Zero-Lag Battery Profile:** Tuned Battery mode to `up=1000us / down=12000us` (1.44 frames @ 120Hz = zero frame-gap clock drops), `g_fb_dvfs_threshold=70`, and `fpsgo/fbt/light_loading_policy=35` (Balanced=`20`, Snappy=`0`).
- **Fixed 6GB RAM `kswapd0` Spin Loop & ZRAM Thrashing:** Recalibrated `vm.watermark_scale_factor=40`, `vm.extra_free_kbytes=24576`, `vm.swappiness=60`, `vm.vfs_cache_pressure=100` (+133.5 MB active RAM by dropping total `high` watermark from 210.6 MB to 77.1 MB).
- **Idle Battery Vampire Killers:** Disabled always-on background WiFi & BLE scanning (`wifi_scan_always_enabled=0`, `ble_scan_always_enabled=0`) and tuned Light Doze (1m) / Deep Doze (5m) constants.
- **Audio Screen-Off Power Fix:** Lowered `powerscntbl.xml` headphone/speaker/USB audio CPU0 floor from `1200 MHz` to `740 MHz`.

## v3.0.3 (versionCode 34)
- Published as an immutable GitHub release for KernelSU Modules (`modules.kernelsu.org`) indexing.
- Added MIT `LICENSE`, KernelSU `module.yaml` (schema v1), and MMRL `common/repo.json` metadata.
- Updated `README.md` with explicit `ruby` / MT6877 device-specific documentation.

### v3.0.2
- **Locked `schedutil` Against `perfmgr` Zero-Resets:** Live audit caught MediaTek `perfmgr` silently resetting `up/down_rate_limit_us` to `0`; now locked `0444` after applying (`1000us / 18000us` Balanced, `1000us / 14000us` Battery, `500us / 25000us` Snappy) in both `service.sh` and WebUI.
- **Eliminated 2.0 GHz Touch/Spawn Energy Spikes (`powerscntbl.xml`):** Lowered `MTKPOWER_HINT_APP_TOUCH` `UCLAMP_MIN_TA` from `100` to `35` (and `PROCESS_CREATE` hold from `6000ms/30000ms` to `1500ms/4000ms`), fixing 33.6% CPU0 max-clock pinning and premature Big-core thermal throttling (`2150 MHz`).
- **Cut Synchronous Direct Reclaim Freezes (`allocstall`):** Raised `vm.watermark_scale_factor` from `50` to `125` (~69 MB async `kswapd0` cushion) and `vm.extra_free_kbytes` to `65536` (64 MB) to stop 65ms UI stalls.
- **Tamed F2FS Urgent-GC I/O Stalls:** Set `gc_urgent_sleep_time=250` (from `50ms`) and `max_victim_search=1024` (from `4096`) on `dm-52`.
- **Fixed WebUI Safe AOT Button Bug:** Replaced double quotes with template literals in `compileCoreApps()` so `${MODDIR}` resolves properly.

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
