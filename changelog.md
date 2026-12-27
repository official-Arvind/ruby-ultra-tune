## v3.3.0 (versionCode 41) — 2026-12-18

## v3.4.0 (versionCode 45) — 2026-12-27
The **Zero-Trade-Off Clean Architecture** release — maximum multitasking, 120Hz fluidity, and true idle battery savings with zero forced clocks, zero aggressive app killing, and zero user-app interference:
- **Enabled Kernel cgroup v2 Cached Apps Freezer (`use_freezer=true`, `10s` debounce) + `max_cached_processes=48`:** Instead of killing background apps (ruining multitasking and wasting battery on cold restarts), cached apps stay resident in RAM/ZRAM for instant resume while cgroup v2 freezes idle cached processes at **0.0% CPU**.
- **Relaxed VM Watermarks (`watermark_scale_factor=50`, `extra_free_kbytes=24576`, `swappiness=60`):** Prevents premature LMKD/empty-process evictions on 6GB/8GB RAM while preserving zero-stutter allocation headroom.
- **100% Clean & Generic — Zero User/Personal Apps Touched:** Stripped all hardcoded third-party/user/personal app rules from `service.sh`. Background restriction and Doze whitelist cleanup now target **only** pure MIUI/Xiaomi system telemetry daemons (`msa.global`, `analytics`, `mipicks`, `discover`, `misightservice`, `aicr`, `guardprovider`, `mirror`).
- **Verified 8-Day Hardware Proof:** `0` SELinux AVC denials across the entire kernel, A55 `57.7%` @ `500 MHz` floor, A78 `62.3%` @ `650 MHz` floor (only `4.0%` @ `2.6 GHz`), GPU `385 MHz` idle floor in all 3 modes.

## v3.3.3 (versionCode 44) — 2026-12-24
Verified side-effects hotfix targeting 6GB RAM LMKD/empty-proc kills, USAP SELinux AVC denials, and MiCloud SoundRecorder DB locks:
- **Eliminated `usap_pool_primary` SELinux AVC Denials:** Removed `dalvik.vm.usap_pool_enabled=true` from `system.prop` after live `dmesg`/`logcat` verified repeated `avc: denied { getopt } path="/dev/socket/usap_pool_primary"` denials across app `FinalizerDaemon` threads.
- **Stopped `empty #15/#16` & LMKD App Evictions:** Raised `max_cached_processes` back to `32` and relaxed `vm.watermark_scale_factor` (`100 → 60`) and `vm.extra_free_kbytes` (`36864 → 24576`) so active/utility apps stop getting prematurely trimmed on 6GB RAM.
- **Fixed `com.android.soundrecorder` `SQLITE_BUSY` Collision:** Moved `com.android.soundrecorder` from `RUN_ANY_IN_BACKGROUND ignore` to `standby-bucket rare` so MiCloud sync never hits database locks.
- **Targeted Protection for Essential Utility Daemons Only:** Keeps `com.jigar.upipaymentalert` and `eu.hxreborn.biometricapplock` (when installed) in Doze whitelist + `active` bucket without whitelisting unnecessary apps.

## v3.3.2 (versionCode 43) — 2026-12-21
Overnight side-effects audit & polish release (zero kernel errors, zero SELinux denials, zero new ANRs/crashes; Launcher jank cut -53% and Gboard p90 cut -65%):
- **Eliminated `empty #13` Cached-App Trimming Side Effect:** Raised `max_cached_processes` from `24 → 28` (14 cached + 14 empty slots) after overnight `logcat -b events` showed `24` (12 empty slots) prematurely trimming background apps at slot `#13`.
- **5 Additional Per-Touch Haptic & SurfaceFlinger Logd Silencers (29 total):** Silenced `vendor.hardware.vibratorfeature`, `VibratorManagerService`, `MiEvent`, `MI-SF`, and `BatteryStatsManagerStub` (which together wrote 639+ debug lines per 5,000 logcat lines on every touch/keystroke).

## v3.3.1 (versionCode 42) — 2026-12-20
Targeted follow-up from the 48-hour post-`v3.3.0` deep forensic audit:
- **Fixed `persist.log.tag.*` PowerHAL Silencer Override:** HyperOS sets `persist.log.tag.libPowerHal=I`, `mtkpower_client=I`, `mtkpower@impl=I`, `BufferQueueProducer=I`, `SurfaceControl=I`, `GraphicBuffer=I`, and `misight=D`, which take precedence over `log.tag.*` in Android `liblog` (causing 1,138+ PowerHAL spam lines per 5,000 logcat lines). Now overrides `persist.log.tag.*` directly in both `system.prop` and `service.sh` (24 silencers total).
- **Disabled Xiaomi FastConnect Background BLE Scanner:** Sets `fast_connect_ble_scan_mode=0` and `is_fastconnect_scan_enable=0` on boot (normal Bluetooth/earbuds pairing & audio unaffected).
- **Expanded Persistent Background-Bloat Restrictions:** Added `com.dubox.drive` (TeraBox — caught holding sensors 2h 41m in background) and `com.android.soundrecorder` (Xiaomi Cloud sync wakelocks) to `RUN_ANY_IN_BACKGROUND ignore` + `standby-bucket restricted`, and placed `com.truecaller` into `standby-bucket rare` (keeping live caller-ID intact).

Full-device 5-day telemetry & log forensic audit (`dumpsys batterystats`, `gfxinfo` across 144,920 SystemUI/Launcher frames, `vmstat`/PSI, `alarm`, `logcat`, `dmesg`) targeting real 120Hz micro-jank, 6GB RAM page-fault churn, and HyperOS background bloat resets:
- **SystemUI & Launcher 120Hz GPU Ramp Tuning (Zero Idle Floor Preserved):** Lowered `g_fb_dvfs_threshold` from `64 → 60` (`battery`) and `58 → 55` (`balanced`) while keeping `385 MHz` idle floor locked in all modes, directly targeting SystemUI slow GPU draw commands (`10.5%` jank / `6,694` slow GPU draws caught in 5-day `gfxinfo`).
- **6GB RAM Anti-Allocstall & Anti-ZRAM-Churn VM Tuning:** Tuned `vm.swappiness` `70 → 60`, `vm.vfs_cache_pressure` `85 → 80`, `vm.watermark_scale_factor` `70 → 100`, and `max_cached_processes` `32 → 24` to slash `allocstall_normal` (`35,827`) and major page faults (`40.4M`) without starving multitasking.
- **Persistent HyperOS Background-Bloat & Clickstream Lock:** Re-enforces `RUN_ANY_IN_BACKGROUND ignore` + `standby-bucket restricted` on boot for installed telemetry/clickstream offenders (`com.jio.myjio`, `com.miui.misightservice`, `com.miui.guardprovider`, `com.xiaomi.aicr`, `com.xiaomi.mirror`, `com.google.android.apps.photos`), expands Doze whitelist purge, and stops stale disabled `com.miui.daemon` processes.
- **14 Hot-Path Logd Silencers:** Silenced top frame/scroll/PowerHAL/telemetry logcat spammers (`AutofillManager`, `MiuiTelephonyDFS`, `skia`, `backgroundBlur`, `libPerfCtl`, `MIUIInput`, `GreezeManager`, `BufferQueueProducer`, `libPowerHal`, `mtkpower@impl`, `misight`) in both `system.prop` and `service.sh` while keeping `Error`/`Fatal` logs intact.

## v3.2.0 (versionCode 40) - 2026-12-13
- **Single-Pass Architecture (`service.sh`):** Reads `webui.conf` once up front, eliminating redundant double-writes of `schedutil`/`enforce_zero_floors`, preventing unnecessary `temp_state` mount/unmount cycles when `THERMAL_LOCK=0`, and ensuring fresh installs cleanly apply full `balanced` FPSGO debounce (`7/7`).
- **Instant Live Re-Apply (`--now`):** WebUI's **Re-Apply Tune** button now invokes `service.sh --now`, skipping the 5-second boot-settle sleep for instant live re-application and telemetry refresh.
- **WebUI Race Fix:** Cancels pending `pollTimer` ticks during profile/toggle clicks so UI pills never flicker back mid-write.
- **Verified Sync Lock & Safe AOT:** Actively verifies `device_config get_sync_disabled_for_tests == persistent` in `boot_verify.log`, and extends `safe_aot.sh` skip list with `wmods`, `snapenhance`, `morphe`, and `revanced`.
- **License Included in Release ZIP:** Custom Personal Use Only (No Redistribution, Attribution Required) `LICENSE` now ships inside every release ZIP.

## v3.1.4 (versionCode 39) - 2026-12-13
- **Full Demand-Driven `snappy` Mode (Zero Static Floors):** Unlocks 4 verified zero-idle-cost MT6877 responsiveness knobs across all 3 profiles — FPSGO CPU & GPU frame-rescue debounce (`margin_mode_dbnc_a` & `margin_mode_gpu_dbnc_a`: `9`/`7`/`5` frames), and CFS scheduler preemption granularity (`sched_min_granularity_ns` `1.5`/`1.5`/`1.0ms`, `sched_wakeup_granularity_ns` `1.2`/`1.0`/`0.6ms`) — while keeping `enforce_zero_floors()` (`500/650/385 MHz` idle, `schedtune.boost=0`) strictly active in every mode.
- **Full Repo & WebUI Sync:** Synced `webroot/index.html`, `README.md`, `customize.sh`, `system.prop`, `module.yaml`, `module.prop`, `update.json`, and `changelog.md` cleanly before release.

## v3.1.3 (versionCode 38) - 2026-12-13
- **Universal Zero-Floor Guarantee (`enforce_zero_floors`):** Every profile (`battery`, `balanced`, `snappy`) explicitly resets and locks out static CPU/GPU floors (`hard_userlimit_min_cpu_freq` `-1/-1` = `500/650 MHz`, `gpu_cust_boost_freq=0` = `385 MHz`, `schedtune.boost=0`, `perfserv_ta_boost=0`) both on boot and on live WebUI switches — guaranteeing zero idle battery tax in ANY mode and wiping any stale MIUI boost floors.
- **Recalibrated `balanced` & `snappy` Profiles:** Distinct zero-floor tuning — `battery` (`1.00ms/16ms`, GPU `thr=64`, `LLP=15`), `balanced` (`0.75ms/20ms`, GPU `thr=58`, `LLP=8`), `snappy` (`0.50ms/25ms`, GPU `thr=52`, `LLP=0`).
- **WebUI `toggleGed()` Fix:** Respects the active profile's GPU DVFS threshold (`64`/`58`/`52`) instead of hardcoding `64`.

## v3.1.2 (versionCode 37) - 2026-12-13
- **Fix GMS Phenotype `device_config` Reset:** Persistently lock `device_config` (`set_sync_disabled_for_tests persistent`) after writing `device_idle` (5m Deep Doze), `max_cached_processes=32`, and `max_phantom_processes` so Google Play Services can never silently revert them back to stock HyperOS (`64.5m` Doze / `1000` cached apps).
- **Automatic Doze Whitelist Bloat Purge:** Strips MIUI ad/telemetry/bloat packages (`miui.msa.global`, `miui.analytics`, `xiaomi.mipicks`, `miui.player`, `xiaomi.discover`, `xiaomi.aicr`) from the Deep Doze whitelist on boot.

## v3.1.1 (versionCode 36)
- **Android 14 Real 5-Min Deep Doze Fix (`device_config`):** Writes all 12 idle timers directly to `device_config put device_idle` (`light_after_inactive_to=60000`, `inactive_to=300000`, `sensing_to=0`, `locating_to=0`, `idle_after_inactive_to=0`) so `DeviceIdleController` actually enters Deep Doze in `5m` instead of HyperOS's `64.5m` default.
- **Cached Process Hoarding Cap (`1000 -> 32`):** Sets `device_config put activity_manager max_cached_processes 32` (`CUR_TRIM_CACHED_PROCESSES=5`) to stop RAM starvation while coexisting cleanly with HyperOS's native `millet` cgroup2 freezer (zero binder deadlock).
- **Zero-Jank / Lower-Watt GPU Curve (`GED`):** Re-enabled `ged_smart_boost=1` with `g_fb_dvfs_threshold=64` (Battery) / `60` (Balanced) / `55` (Snappy) and `72` fallback (down from `80`), stopping 120Hz `Slow issue draw commands` and `950 MHz (1,223 mW)` panic spikes while keeping idle floor at `385 MHz (239 mW)`.
- **Unlocked A55 Race-to-Idle & 16ms `schedutil` Lock:** Removed the `1,800 MHz` A55 ceiling that pinned little cores for 31.7% of uptime, locked Battery `schedutil` to `up=1000us / down=16000us` (`1.92` frames @ 120Hz), and lowered `fpsgo/fbt/light_loading_policy` from `35` to `15` (Balanced `10`).
- **6GB Zero-`allocstall` VM Calibration:** Raised `vm.watermark_scale_factor=70`, `vm.extra_free_kbytes=36864`, `vm.swappiness=70`, and `vm.vfs_cache_pressure=85` to eliminate direct reclaim (`allocstall`) and compaction stalls without waking `kswapd0` into a spin loop.
- **Trimmed `powerscntbl.xml` Over-Boosting:** Cut `MTKPOWER_HINT_PROCESS_CREATE` hold from `1500/4000ms` to `600/1500ms` and trimmed `APP_TOUCH` / `UX_SCROLLING` floors to `C0=900 MHz / C1=910 MHz` (`UCLAMP_MIN_TA=30`).
- **WebUI Sync:** Synced `webroot/index.html` profile presets and GED toggle with `v3.1.1` parameters.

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
