#!/system/bin/sh
# ==============================================================================
# Ruby Ultra Tune v3.3.3 — Zero-Lag 120Hz + Mathematical-Limit Battery Engine
# Device: Redmi Note 12 Pro 5G (ruby / MT6877 / Linux 4.19 / HyperOS 2.0)
# License: Personal Use Only — No Redistribution — Attribution Required
# ==============================================================================
MODDIR=${0%/*}
LOG="/data/adb/tune/boot_verify.log"
CONF="/data/adb/tune/webui.conf"
mkdir -p /data/adb/tune

# Skip boot wait only when invoked live via WebUI ("--now")
if [ "$1" != "--now" ]; then
    while [ "$(getprop sys.boot_completed)" != "1" ]; do
        sleep 2
    done
    sleep 5
fi

echo "=== Ruby Ultra Tune v3.3.3 apply: $(date) ===" > "$LOG"

# Load persisted WebUI config once up front (safe defaults for fresh installs)
PROFILE="balanced"
THERMAL_LOCK="1"
FPSGO_RESCUE="1"
GED_SMART="1"
[ -f "$CONF" ] && . "$CONF"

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

# Write & lock schedutil rate limits AFTER disabling FPSGO kernel-space down_throttle override
set_schedutil() {
    local up="$1"
    local dn="$2"
    local up_ns=$((up * 1000))
    local dn_ns=$((dn * 1000))
    local UP_P="/sys/devices/system/cpu/cpufreq/schedutil/up_rate_limit_us"
    local DN_P="/sys/devices/system/cpu/cpufreq/schedutil/down_rate_limit_us"
    w /sys/kernel/fpsgo/fbt/enable_switch_down_throttle 0
    w /proc/perfmgr/boost_ctrl/eas_ctrl/debug_schedplus_up_throttle "$up_ns"
    w /proc/perfmgr/boost_ctrl/eas_ctrl/debug_schedplus_down_throttle "$dn_ns"
    chmod 660 "$UP_P" "$DN_P" 2>/dev/null
    w "$UP_P" "$up"
    w "$DN_P" "$dn"
    chmod 444 "$UP_P" "$DN_P" 2>/dev/null
    echo "OK   schedutil kernel-locked (debug_schedplus + 0444): up=$up down=$dn" >> "$LOG"
}

# Universal Zero-Floor Guarantee: NO mode may ever raise CPU/GPU minimum floors or static boosts
enforce_zero_floors() {
    w /proc/ppm/policy/hard_userlimit_min_cpu_freq "0 -1"
    w /proc/ppm/policy/hard_userlimit_min_cpu_freq "1 -1"
    w /proc/ppm/policy/hard_userlimit_max_cpu_freq "0 -1"
    w /proc/ppm/policy/hard_userlimit_max_cpu_freq "1 -1"
    w /sys/module/ged/parameters/gpu_cust_boost_freq 0
    w /dev/stune/top-app/schedtune.boost 0
    w /dev/stune/foreground/schedtune.boost 0
    w /dev/stune/background/schedtune.boost 0
    [ -e /proc/perfmgr/boost_ctrl/eas_ctrl/perfserv_ta_boost ] && w /proc/perfmgr/boost_ctrl/eas_ctrl/perfserv_ta_boost 0
    echo "OK   zero-floor guard enforced (A55=500MHz A78=650MHz GPU=385MHz stune=0)" >> "$LOG"
}

# ==============================================================================
# 1. FLASHLIGHT & HOTSPOT THERMAL-KILL LOCK (KEEP mi_thermald RUNNING FOR SAFETY)
# ==============================================================================
ZERO_TS="/data/adb/tune/zero_temp_state"
if [ "$THERMAL_LOCK" = "0" ]; then
    umount /sys/class/thermal/thermal_message/temp_state 2>/dev/null
    chattr -i "$ZERO_TS" 2>/dev/null
    echo "OK   temp_state lock disabled by user config (stock thermal behavior)" >> "$LOG"
elif [ -e /sys/class/thermal/thermal_message/temp_state ]; then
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
# 3. CPU, EAS & CPUSETS — ISOLATE BACKGROUND JITTER, ZERO STATIC FLOORS
# ==============================================================================
w /proc/sys/kernel/sched_energy_aware 1
w /proc/sys/kernel/sched_child_runs_first 0
w /proc/sys/kernel/sched_schedstats 0
w /proc/sys/kernel/sched_migration_cost_ns 500000
w /proc/sys/kernel/sched_nr_migrate 8
w /proc/sys/kernel/perf_cpu_time_max_percent 5

w /dev/cpuset/background/cpus 0-2
w /dev/cpuset/system-background/cpus 0-3
w /dev/cpuset/foreground/cpus 0-7
w /dev/cpuset/top-app/cpus 0-7

w /dev/stune/top-app/schedtune.prefer_idle 1
w /dev/stune/foreground/schedtune.prefer_idle 0
w /dev/stune/background/schedtune.prefer_idle 0

if [ -d /proc/perfmgr/boost_ctrl/eas_ctrl ]; then
    w /proc/perfmgr/boost_ctrl/eas_ctrl/sched_big_task_rotation 1
fi
w /proc/perfmgr/syslimiter/syslimiter_force_disable 1

# ==============================================================================
# 4. FPSGO & GED GPU BASE — DEMAND-DRIVEN FRAME RESCUE & DYNAMIC DVFS
# ==============================================================================
w /sys/kernel/fpsgo/common/fpsgo_enable 1
if [ "$FPSGO_RESCUE" = "0" ]; then
    w /sys/kernel/fpsgo/fbt/boost_ta 0
    w /sys/kernel/fpsgo/fbt/ultra_rescue 0
    w /sys/kernel/fpsgo/fstb/adopt_low_fps 1
    w /sys/kernel/fpsgo/fstb/margin_mode_gpu 0
else
    w /sys/kernel/fpsgo/fbt/boost_ta 1
    w /sys/kernel/fpsgo/fbt/ultra_rescue 1
    w /sys/kernel/fpsgo/fstb/adopt_low_fps 0
    w /sys/kernel/fpsgo/fstb/margin_mode_gpu 1
fi

w /sys/module/ged/parameters/gpu_cust_upbound_freq 950000
w /sys/module/ged/parameters/ged_boost_enable 1
w /sys/module/ged/parameters/enable_gpu_boost 1
w /sys/module/ged/parameters/gpu_dvfs_enable 1
if [ "$GED_SMART" = "0" ]; then
    w /sys/module/ged/parameters/ged_smart_boost 0
else
    w /sys/module/ged/parameters/ged_smart_boost 1
fi

# ==============================================================================
# 5. SINGLE-PASS PROFILE APPLY (UNIVERSAL ZERO-FLOOR GUARANTEE)
# ==============================================================================
enforce_zero_floors
case "$PROFILE" in
    battery)
        set_schedutil 1000 16000
        GPU_THR=60
        w /sys/kernel/fpsgo/fbt/light_loading_policy 15
        w /sys/kernel/fpsgo/fstb/margin_mode_dbnc_a 9
        w /sys/kernel/fpsgo/fstb/margin_mode_gpu_dbnc_a 9
        w /proc/sys/kernel/sched_min_granularity_ns 1500000
        w /proc/sys/kernel/sched_wakeup_granularity_ns 1200000
        PROF_DESC="battery: zero-floor, 1.0ms/16ms, LLP=15, dbnc=9, cfs=1.5/1.2ms"
        ;;
    snappy)
        set_schedutil 500 25000
        GPU_THR=52
        w /sys/kernel/fpsgo/fbt/light_loading_policy 0
        w /sys/kernel/fpsgo/fstb/margin_mode_dbnc_a 5
        w /sys/kernel/fpsgo/fstb/margin_mode_gpu_dbnc_a 5
        w /proc/sys/kernel/sched_min_granularity_ns 1000000
        w /proc/sys/kernel/sched_wakeup_granularity_ns 600000
        PROF_DESC="snappy: zero-floor, 0.5ms/25ms, LLP=0, dbnc=5, cfs=1.0/0.6ms"
        ;;
    *)
        PROFILE="balanced"
        set_schedutil 750 20000
        GPU_THR=55
        w /sys/kernel/fpsgo/fbt/light_loading_policy 8
        w /sys/kernel/fpsgo/fstb/margin_mode_dbnc_a 7
        w /sys/kernel/fpsgo/fstb/margin_mode_gpu_dbnc_a 7
        w /proc/sys/kernel/sched_min_granularity_ns 1500000
        w /proc/sys/kernel/sched_wakeup_granularity_ns 1000000
        PROF_DESC="balanced: zero-floor, 0.75ms/20ms, LLP=8, dbnc=7, cfs=1.5/1.0ms"
        ;;
esac
[ "$GED_SMART" = "0" ] && GPU_THR=72
w /sys/module/ged/parameters/g_fb_dvfs_threshold "$GPU_THR"
echo "OK   profile=$PROF_DESC GPU_thr=$GPU_THR" >> "$LOG"

# ==============================================================================
# 6. F2FS / UFS / VM — 6GB ZERO-ALLOCSTALL WATERMARKS (NO KSWAPD0 SPIN)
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

w /proc/sys/vm/swappiness 60
w /proc/sys/vm/vfs_cache_pressure 80
w /proc/sys/vm/dirty_background_ratio 3
w /proc/sys/vm/dirty_ratio 10
w /proc/sys/vm/dirty_writeback_centisecs 200
w /proc/sys/vm/dirty_expire_centisecs 500
w /proc/sys/vm/watermark_scale_factor 60
w /proc/sys/vm/extra_free_kbytes 24576
w /proc/sys/vm/stat_interval 15
w /proc/sys/vm/page-cluster 0

# ==============================================================================
# 7. BATTERY VAMPIRE KILLERS — ANDROID 14 PERSISTENT 5m DEEP DOZE & CACHED CAP
# ==============================================================================
/system/bin/device_config set_sync_disabled_for_tests none 2>/dev/null
/system/bin/device_config put activity_manager max_cached_processes 32 2>/dev/null

settings put global wifi_scan_always_enabled 0 2>/dev/null
settings put global ble_scan_always_enabled 0 2>/dev/null
settings put global fast_connect_ble_scan_mode 0 2>/dev/null
settings put global is_fastconnect_scan_enable 0 2>/dev/null

/system/bin/device_config put device_idle light_after_inactive_to 60000 2>/dev/null
/system/bin/device_config put device_idle light_pre_idle_to 60000 2>/dev/null
/system/bin/device_config put device_idle light_idle_to 300000 2>/dev/null
/system/bin/device_config put device_idle inactive_to 300000 2>/dev/null
/system/bin/device_config put device_idle sensing_to 0 2>/dev/null
/system/bin/device_config put device_idle locating_to 0 2>/dev/null
/system/bin/device_config put device_idle motion_inactive_to 300000 2>/dev/null
/system/bin/device_config put device_idle idle_after_inactive_to 0 2>/dev/null
/system/bin/device_config put device_idle idle_pending_to 60000 2>/dev/null
/system/bin/device_config put device_idle max_idle_pending_to 120000 2>/dev/null
/system/bin/device_config put device_idle idle_to 1800000 2>/dev/null
/system/bin/device_config put device_idle max_idle_to 21600000 2>/dev/null
settings put global device_idle_constants "light_after_inactive_to=60000,light_pre_idle_to=60000,light_idle_to=300000,inactive_to=300000,sensing_to=0,locating_to=0,location_accuracy=20.0,motion_inactive_to=300000,idle_after_inactive_to=0,idle_pending_to=60000,max_idle_pending_to=120000,idle_to=1800000,max_idle_to=21600000" 2>/dev/null
echo "OK   max_cached=32 wifi/ble/fastconnect_scan=0 device_config_deep_doze=5m" >> "$LOG"

# ==============================================================================
# 8. NETWORK, UI, PHANTOM LOCK, DOZE BLOAT PURGE & LOGD SILENCING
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

# Lock device_config persistently & verify actual lock state
/system/bin/device_config set_sync_disabled_for_tests persistent 2>/dev/null
if [ "$(/system/bin/device_config get_sync_disabled_for_tests 2>/dev/null)" = "persistent" ]; then
    echo "OK   device_config_sync_lock=persistent (verified)" >> "$LOG"
else
    echo "FAIL device_config_sync_lock <- persistent" >> "$LOG"
fi

# Purge MIUI ad/telemetry/bloat packages from user Deep Doze whitelist
for _pkg in com.miui.msa.global com.miui.analytics com.xiaomi.mipicks com.miui.player com.xiaomi.discover com.xiaomi.aicr com.miui.misightservice com.miui.guardprovider com.xiaomi.mirror com.jio.myjio; do
    dumpsys deviceidle whitelist -$_pkg >/dev/null 2>&1
done
echo "OK   doze_whitelist_bloat_purged" >> "$LOG"

# Re-enforce background restrictions on telemetry/clickstream/sync bloat (HyperOS resets appops daily)
_bg_cnt=0
for _pkg in com.jio.myjio com.miui.misightservice com.miui.guardprovider com.xiaomi.aicr com.xiaomi.mirror com.google.android.apps.photos com.dubox.drive; do
    if pm list packages -e 2>/dev/null | grep -qx "package:$_pkg"; then
        cmd appops set "$_pkg" RUN_ANY_IN_BACKGROUND ignore >/dev/null 2>&1
        am set-standby-bucket "$_pkg" restricted >/dev/null 2>&1
        _bg_cnt=$((_bg_cnt + 1))
    fi
done
# Keep Truecaller live caller-ID functional while curbing idle background churn
for _rare_pkg in com.truecaller com.android.soundrecorder; do
    if pm list packages -e 2>/dev/null | grep -qx "package:$_rare_pkg"; then
        am set-standby-bucket "$_rare_pkg" rare >/dev/null 2>&1
        _bg_cnt=$((_bg_cnt + 1))
    fi
done
# Protect ONLY essential background utility daemons from Doze/LMK eviction
for _keep_pkg in com.jigar.upipaymentalert eu.hxreborn.biometricapplock; do
    if pm list packages -e 2>/dev/null | grep -qx "package:$_keep_pkg"; then
        dumpsys deviceidle whitelist +"$_keep_pkg" >/dev/null 2>&1
        am set-standby-bucket "$_keep_pkg" active >/dev/null 2>&1
    fi
done
if pm list packages -d 2>/dev/null | grep -qx "package:com.miui.daemon"; then
    am force-stop com.miui.daemon >/dev/null 2>&1
fi
echo "OK   bg_bloat_restricted=$_bg_cnt (appops+standby_bucket)" >> "$LOG"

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
    "$RP" log.tag.AutofillManager E 2>/dev/null
    "$RP" log.tag.MiuiTelephonyDFS E 2>/dev/null
    "$RP" log.tag.skia E 2>/dev/null
    "$RP" log.tag.backgroundBlur E 2>/dev/null
    "$RP" log.tag.libPerfCtl E 2>/dev/null
    "$RP" log.tag.MIUIInput E 2>/dev/null
    "$RP" log.tag.GreezeManager E 2>/dev/null
    "$RP" log.tag.PerfMTKStubImpl E 2>/dev/null
    "$RP" log.tag.GestureStubView_Right E 2>/dev/null
    "$RP" log.tag.whetstone.activity E 2>/dev/null
    "$RP" log.tag.BufferQueueDebug S 2>/dev/null
    "$RP" persist.log.tag.libPowerHal S 2>/dev/null
    "$RP" persist.log.tag.mtkpower_client S 2>/dev/null
    "$RP" persist.log.tag.mtkpower@impl S 2>/dev/null
    "$RP" persist.log.tag.misight S 2>/dev/null
    "$RP" persist.log.tag.BufferQueueProducer E 2>/dev/null
    "$RP" persist.log.tag.BufferQueueDump E 2>/dev/null
    "$RP" persist.log.tag.GraphicBuffer E 2>/dev/null
    "$RP" persist.log.tag.SurfaceControl E 2>/dev/null
    "$RP" persist.log.tag.PowerHalMgrImpl E 2>/dev/null
    "$RP" persist.log.tag.PowerHalMgrServiceImpl E 2>/dev/null
    "$RP" log.tag.vendor.hardware.vibratorfeature E 2>/dev/null
    "$RP" log.tag.VibratorManagerService E 2>/dev/null
    "$RP" log.tag.MiEvent E 2>/dev/null
    "$RP" log.tag.MI-SF E 2>/dev/null
    "$RP" log.tag.BatteryStatsManagerStub E 2>/dev/null
    echo "OK   resetprop dex2oat-threads=4 bg=2 + 29 hot-path & persist logd silencers" >> "$LOG"
fi

exit 0
