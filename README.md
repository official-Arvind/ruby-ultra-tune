# Ruby Ultra Tune — v3.3.0

Zero-daemon, demand-driven 120Hz smoothness & mathematical-limit battery engine for **Xiaomi Redmi Note 12 Pro 5G (`ruby` / MT6877 Dimensity 1080 / HyperOS 2.0 / Android 14)**.

> **Device-specific module:** Built specifically for `ruby` (MT6877 / Dimensity 1080). Compatible with **Magisk**, **KernelSU**, and **APatch** (includes native zero-port WebUI).

## Universal Zero-Floor Philosophy
Unlike generic performance modules that pin high minimum CPU/GPU clocks and cook your battery at idle, **no mode in Ruby Ultra Tune can ever raise the minimum CPU or GPU floor**:
- **CPU Min Floor (All Modes):** `hard_userlimit_min_cpu_freq` unlocked (`-1 / -1` → **`500 MHz`** A55 / **`650 MHz`** A78)
- **GPU Min Floor (All Modes):** `gpu_cust_boost_freq = 0` → **`385 MHz`** Mali-G68 idle OPP
- **Static Boosts (All Modes):** `schedtune.boost = 0`, `perfserv_ta_boost = 0`
- **Active Wipe Guard (`enforce_zero_floors`):** Every boot and live WebUI profile switch actively clears any stale CPU/GPU floor left behind by MIUI or games.

## Profiles (100% Demand-Driven, Zero Static Floors)

| Knob | `battery` (Max SoT) | `balanced` (Daily) | `snappy` (Peak 120Hz) |
|---|---|---|---|
| **CPU Min / Max (A55 · A78)** | `500–2000` · `650–2600 MHz` | `500–2000` · `650–2600 MHz` | `500–2000` · `650–2600 MHz` |
| **GPU Min Floor (`gpu_cust_boost_freq`)** | `0` (`385 MHz` idle) | `0` (`385 MHz` idle) | `0` (`385 MHz` idle) |
| **`schedutil` Ramp Up / Decay** | `1.00 ms` / `16 ms` | `0.75 ms` / `20 ms` | `0.50 ms` / `25 ms` |
| **GED GPU Ramp (`g_fb_dvfs_threshold`)** | `60` | `55` | `52` |
| **FPSGO `light_loading_policy`** | `15%` | `8%` | `0%` |
| **FPSGO CPU/GPU Rescue Debounce** | `9` frames (`75 ms`) | `7` frames (`58 ms`) | `5` frames (`41 ms`) |
| **CFS Granularity (`min` / `wakeup`)** | `1.5 ms` / `1.2 ms` | `1.5 ms` / `1.0 ms` | `1.0 ms` / `0.6 ms` |

## Highlights
- **GMS Phenotype `device_config` Persistent Lock:** Enforces real Android 14 **5-minute Deep Doze** (`device_idle`), **`max_cached_processes=32`** (down from HyperOS's `1000`), and `max_phantom_processes` unlock, then locks `device_config set_sync_disabled_for_tests persistent` so Google Play Services can never silently reset them.
- **Automatic Doze Whitelist Bloat Purge:** Strips MIUI ad/telemetry/bloat packages (`miui.msa.global`, `miui.analytics`, `xiaomi.mipicks`, `miui.player`, `xiaomi.discover`, `xiaomi.aicr`) from the Deep Doze whitelist on boot.
- **Unbreakable Flashlight & Hotspot Control:** Locks `/sys/class/thermal/thermal_message/temp_state` to `0` via `chattr +i` immutable bind mount so `PowerKeeper` never kills your flashlight or hotspot, while `mi_thermald` stays running for safe charging and hardware thermal protection.
- **Anti-Reset 120Hz Scheduler & PowerHAL Tuning:** Disables FPSGO's kernel-space down-throttle override (`enable_switch_down_throttle=0`), locks `debug_schedplus_*` + `schedutil` (`0444`), pairs `FPSGO` frame-deadline rescue + `GED` smart GPU scaling, and overlays `/vendor/etc/powerscntbl.xml` to stop CPU0 max-clock pinning.
- **6 GB RAM Zero-Allocstall VM & F2FS Tuning:** Calibrated `swappiness=70`, `vfs_cache_pressure=85`, `watermark_scale_factor=70`, and `extra_free_kbytes=36864` alongside `4 GB` LZ4 ZRAM + tamed F2FS urgent-GC (`gc_urgent_sleep_time=250`, `max_victim_search=1024`) to cut `allocstall` freezes without waking `kswapd0` into a spin loop.
- **Native Zero-Port WebUI:** Live profile switching (`Battery` / `Balanced` / `Snappy`), telemetry dashboard, and one-tap Safe AOT compilation inside KernelSU, APatch, or MMRL.

## Verification Log
After boot or live re-apply, check `/data/adb/tune/boot_verify.log` — every tuned node logs `OK`, `FAIL`, or `MISS` explicitly (`107 OK / 0 FAIL / 0 MISS` on `ruby` HyperOS 2.0).

## License
**Personal Use Only — No Redistribution — Attribution Required** (`Copyright (c) 2026 Arvind Ji`).
- **Allowed:** Use and modify for your own personal, non-commercial use.
- **Not Allowed:** Re-uploading, mirroring, repackaging, or sharing modified/unmodified copies or ZIPs anywhere. Share **only** the original repository link (`https://github.com/official-Arvind/ruby-ultra-tune`).
- **Credit Required:** Any public mention, showcase, or use must credit **Arvind Ji** with a direct link to this repository.

See [`LICENSE`](LICENSE) for full terms.
