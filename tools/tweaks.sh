#!/system/bin/sh
# Persist UI speed tweaks across reboots (Samsung resets some of these), and
# keep a persistent CPU governor manager running.
PIDF=/data/adb/tweaks.pid
LOG=/data/adb/tweaks.log

log(){ echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

# single-instance -- a bare
# `kill -0 <pid>` isn't enough, since the pidfile from the previous boot never
# gets cleaned up and a low PID number is very likely reused by an unrelated
# process on the next boot, which would silently no-op this whole script.
if [ -f "$PIDF" ]; then
    oldpid=$(cat "$PIDF" 2>/dev/null)
    if [ -n "$oldpid" ] && grep -q "tweaks.sh" "/proc/$oldpid/cmdline" 2>/dev/null; then
        exit 0
    fi
fi
echo $$ > "$PIDF"

while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done
sleep 8

settings put global window_animation_scale 0
settings put global transition_animation_scale 0
settings put global animator_duration_scale 0
# keep f2fs write speed up as the flash fills
sm fstrim 2>/dev/null

# CPU governor: `performance` pins both clusters at their existing validated
# top bin (2301MHz/1800MHz) instead of schedutil scaling down -- but that
# means every wakeup, even a background timer tick with the screen off, runs
# at max clock. Real battery cost for no benefit while idle. So: performance
# only while the screen is actually on/in use; schedutil (scales with real
# load) whenever dozing/asleep. No wait_for_fb_sleep/wake blocking node on
# this kernel, so poll dumpsys power's mWakefulness instead.
set_governor(){
    for p in /sys/devices/system/cpu/cpufreq/policy0 /sys/devices/system/cpu/cpufreq/policy4; do
        echo "$1" > "$p/scaling_governor" 2>/dev/null
    done
}

log "governor loop start"
last=""
while true; do
    wake=$(dumpsys power 2>/dev/null | grep -m1 "mWakefulness=" | sed 's/.*mWakefulness=//')
    if [ "$wake" = "Awake" ]; then
        gov=performance
    else
        gov=schedutil
    fi
    if [ "$gov" != "$last" ]; then
        set_governor "$gov"
        log "screen $wake -> governor $gov"
        last="$gov"
    fi
    sleep 20
done
