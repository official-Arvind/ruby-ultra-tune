#!/system/bin/sh
# ==============================================================================
# Ruby Ultra Tune v3.0.2 Stable — Smooth Demand-Driven Engine + F2FS & Reclaim Fix
# Device: Redmi Note 12 Pro 5G (ruby / MT6877 / Linux 4.19 / HyperOS 2.0)
# ==============================================================================
MODDIR=${0%/*}
LOG="/data/adb/tune/boot_verify.log"
mkdir -p /data/adb/tune

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done
sleep 5

echo "=== Ruby Ultra Tune v3.0.2 Stable boot apply: $(date) ===" > "$LOG"

w() {
    local path="$1"
    local val="$2"
    if [ -e "$path" ]; then
        if echo "$val" > "$path" 2>/dev/null; then
            echo "OK   $path = $val" >> "$LOG"
        else
            echo "FAIL $path <- $val" >> "$LOG"
        fi
    else
        echo "MISS $path" >> "$LOG"
    fi
}

# Helper to write & lock schedutil rate limits against perfmgr zero-resets
set_schedutil() {
    local up="$1"
    local dn="$2"
    local UP_P="/sys/devices/system/cpu/cpufreq/schedutil/up_rate_limit_us"
    local DN_P="/sys/devices/system/cpu/cpufreq/schedutil/down_rate_limit_us"
    chmod 660 "$UP_P" "$DN_P" 2>/dev/null
    w "$UP_P" "$up"
    w "$DN_P" "$dn"
    chmod 444 "$UP_P" "$DN_P" 2>/dev/null
    echo "OK   schedutil locked (0444): up=$up down=$dn" >> "$LOG"
}

# ==============================================================================
# 1. FLASHLIGHT & HOTSPOT THERMAL-KILL LOCK (KEEP mi_thermald RUNNING FOR SAFETY)
# ==============================================================================
ZERO_TS="/data/adb/tune/zero_temp_state"
if [ -e /sys/class/thermal/thermal_message/temp_state ]; then
    if ! mount | grep -q "thermal_message/temp_state"; then
        chattr -i "$ZERO_TS" 2>/dev/null
        echo 0 > "$ZERO_TS"
        chmod 444 "$ZERO_TS"
        chattr +i "$ZERO_TS" 2>/dev/null
        mount --bind "$ZERO_TS" /sys/class/thermal/thermal_message/temp_state 2>/dev/null
    else
        chattr +i "$ZERO_TS" 2>/dev/null
    fi
    echo "OK   temp_state locked immutable = $(cat /sys/class/thermal/thermal_message/temp_state 2>/dev/null)" >> "$LOG"
fi
[ "$(getprop init.svc.mi_thermald)" != "running" ] && start mi_thermald 2>/dev/null
settings put system miui_hotspot_auto_off 0 2>/dev/null
settings put secure thermal_temp_state_value 0 2>/dev/null

# ==============================================================================
# 2. MTK PPM — SYSTEM BOOST + HARDWARE THERMAL SAFETY
# ==============================================================================
w /proc/ppm/policy_status "4 1"
w /proc/ppm/policy_status "9 1"

# ==============================================================================
# 3. CPU, EAS & SCHEDUTIL — SMOOTH PROGRESSIVE SCALING (LOCKED AGAINST PERFMGR)
# ==============================================================================
# 1ms ramp, 18ms smooth decay (~2.16 frames at 120Hz; prevents clock sawtooth)
set_schedutil 1000 18000

w /proc/sys/kernel/sched_energy_aware 1
w /proc/sys/kernel/sched_child_runs_first 0
w /proc/sys/kernel/sched_schedstats 0
w /proc/sys/kernel/sched_min_granularity_ns 1500000
w /proc/sys/kernel/sched_wakeup_granularity_ns 1000000
w /proc/sys/kernel/sched_migration_cost_ns 500000
w /proc/sys/kernel/sched_nr_migrate 8
w /proc/sys/kernel/perf_cpu_time_max_percent 5

# ==============================================================================
# 4. CPUSETS & SCHEDTUNE — ISOLATE BACKGROUND JITTER, ZERO STATIC FLOORS
# ==============================================================================
w /dev/cpuset/background/cpus 0-2
w /dev/cpuset/system-background/cpus 0-3
w /dev/cpuset/foreground/cpus 0-7
w /dev/cpuset/top-app/cpus 0-7

w /dev/stune/top-app/schedtune.boost 0
w /dev/stune/top-app/schedtune.prefer_idle 1
w /dev/stune/foreground/schedtune.boost 0
w /dev/stune/foreground/schedtune.prefer_idle 0
w /dev/stune/background/schedtune.boost 0
w /dev/stune/background/schedtune.prefer_idle 0

if [ -d /proc/perfmgr/boost_ctrl/eas_ctrl ]; then
    w /proc/perfmgr/boost_ctrl/eas_ctrl/perfserv_ta_boost 0
    w /proc/perfmgr/boost_ctrl/eas_ctrl/sched_big_task_rotation 1
fi
w /proc/perfmgr/syslimiter/syslimiter_force_disable 1

# ==============================================================================
# 5. FPSGO & GED GPU — FRAME-DEADLINE RESCUE + COOL 385 MHz IDLE FLOOR
# ==============================================================================
w /sys/kernel/fpsgo/common/fpsgo_enable 1
w /sys/kernel/fpsgo/fbt/boost_ta 1
w /sys/kernel/fpsgo/fbt/ultra_rescue 1
w /sys/kernel/fpsgo/fstb/adopt_low_fps 0
w /sys/kernel/fpsgo/fstb/margin_mode_gpu 1

# 0 = release custom boost floor down to OPP 37 (385 MHz / 264 mW idle)
w /sys/module/ged/parameters/gpu_cust_boost_freq 0
w /sys/module/ged/parameters/gpu_cust_upbound_freq 950000
w /sys/module/ged/parameters/ged_boost_enable 1
w /sys/module/ged/parameters/enable_gpu_boost 1
w /sys/module/ged/parameters/gpu_dvfs_enable 1
w /sys/module/ged/parameters/ged_smart_boost 1
w /sys/module/ged/parameters/g_fb_dvfs_threshold 62

# ==============================================================================
# 6. F2FS / UFS / VM — PREVENT DEADLOCK, URGENT-GC STALLS & DIRECT RECLAIM
# ==============================================================================
for s in /sys/block/sd*/queue/scheduler; do
    [ -f "$s" ] && w "$s" deadline
done
for d in /sys/block/sd*/queue/iosched; do
    if [ -d "$d" ]; then
        w "$d/fifo_batch" 4
        w "$d/writes_starved" 1
        w "$d/read_expire" 150
        w "$d/write_expire" 1500
    fi
done
for q in /sys/block/dm-*/queue/read_ahead_kb; do
    [ -f "$q" ] && w "$q" 128
done

for f in /sys/fs/f2fs/dm-*; do
    if [ -d "$f" ]; then
        w "$f/iostat_enable" 0
        w "$f/cp_interval" 200
        w "$f/min_fsync_blocks" 20
        w "$f/gc_idle" 1
        w "$f/gc_urgent_sleep_time" 250
        w "$f/max_victim_search" 1024
    fi
done

# Async kswapd0 runway (~69 MB watermark gap + 64 MB extra_free) to prevent allocstall UI freezes
w /proc/sys/vm/swappiness 80
w /proc/sys/vm/vfs_cache_pressure 70
w /proc/sys/vm/dirty_background_ratio 3
w /proc/sys/vm/dirty_ratio 10
w /proc/sys/vm/dirty_writeback_centisecs 200
w /proc/sys/vm/dirty_expire_centisecs 500
w /proc/sys/vm/watermark_scale_factor 125
w /proc/sys/vm/extra_free_kbytes 65536
w /proc/sys/vm/stat_interval 10
w /proc/sys/vm/page-cluster 0

# ==============================================================================
# 7. NETWORK, UI, DEX2OAT & LOGD SILENCING (ZERO BATTERY COST)
# ==============================================================================
w /proc/sys/net/ipv4/tcp_slow_start_after_idle 0
w /proc/sys/net/ipv4/tcp_fastopen 3
w /proc/sys/net/ipv4/tcp_autocorking 0
w /proc/sys/net/ipv4/tcp_ecn 0

settings put global window_animation_scale 0.8 2>/dev/null
settings put global transition_animation_scale 0.8 2>/dev/null
settings put global animator_duration_scale 0.8 2>/dev/null
/system/bin/device_config put activity_manager max_phantom_processes 2147483647 2>/dev/null
setprop persist.sys.fflag.override.settings_enable_monitor_phantom_procs false 2>/dev/null

# Enforce dex2oat thread caps AFTER Xiaomi system_perf_init finishes
RP=""
for b in /data/adb/ap/bin/resetprop /data/adb/ksu/bin/resetprop /data/adb/magisk/resetprop; do
    [ -x "$b" ] && RP="$b" && break
done
if [ -n "$RP" ]; then
    "$RP" dalvik.vm.dex2oat-threads 4 2>/dev/null
    "$RP" dalvik.vm.bg-dex2oat-threads 2 2>/dev/null
    "$RP" log.tag.gralloc4 S 2>/dev/null
    "$RP" log.tag.VibratorManagerServiceImpl S 2>/dev/null
    "$RP" log.tag.MBrainLocalService S 2>/dev/null
    echo "OK   resetprop dex2oat-threads=4 bg=2 + logd silencers" >> "$LOG"
fi

# Apply persisted WebUI overrides if present
if [ -f /data/adb/tune/webui.conf ]; then
    . /data/adb/tune/webui.conf
    case "$PROFILE" in
        battery)  set_schedutil 1000 14000; w /sys/module/ged/parameters/g_fb_dvfs_threshold 68 ;;
        balanced) set_schedutil 1000 18000; w /sys/module/ged/parameters/g_fb_dvfs_threshold 62 ;;
        snappy)   set_schedutil 500 25000;  w /sys/module/ged/parameters/g_fb_dvfs_threshold 55 ;;
    esac
    if [ "$THERMAL_LOCK" = "0" ]; then
        umount /sys/class/thermal/thermal_message/temp_state 2>/dev/null
        chattr -i /data/adb/tune/zero_temp_state 2>/dev/null
    fi
    if [ "$FPSGO_RESCUE" = "0" ]; then
        w /sys/kernel/fpsgo/fbt/boost_ta 0
        w /sys/kernel/fpsgo/fbt/ultra_rescue 0
        w /sys/kernel/fpsgo/fstb/adopt_low_fps 1
        w /sys/kernel/fpsgo/fstb/margin_mode_gpu 0
    fi
    if [ "$GED_SMART" = "0" ]; then
        w /sys/module/ged/parameters/ged_smart_boost 0
        w /sys/module/ged/parameters/g_fb_dvfs_threshold 80
    fi
fi

exit 0
