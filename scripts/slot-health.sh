#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# # Lightweight slot health logger for diagnosing intermittent freezes on V90S.
# Invoked by slot-bootgame.sh with the slot PID; writes one line every 15s.
PID="$1"
LOG=/userdata/system/logs/slot-health.log
mkdir -p /userdata/system/logs
echo "=== start $(date) pid=$PID ===" >> "$LOG"

while kill -0 "$PID" 2>/dev/null; do
    ts="$(date +%T)"
    up="$(cut -d' ' -f1 /proc/uptime)"
    st="$(ps -o stat=,pcpu=,wchan:22= -p "$PID" 2>/dev/null | tr -s ' ')"
    pf="$(grep -c 'prefetch:' /userdata/slot/Logs/slot-v90s.log 2>/dev/null)"
    tr="$(tail -1 /userdata/slot/Logs/input-trace.log 2>/dev/null | cut -c1-12)"
    fpid="$(pgrep -f 'mount.exfat' | head -1)"
    fw="$( [ -n "$fpid" ] && cat /proc/$fpid/wchan 2>/dev/null )"
    mem="$(awk '/MemAvailable/{print $2}' /proc/meminfo)"
    echo "$ts up=$up slot=[$st] pf=$pf lastinput=$tr exfat=$fw memKB=$mem" >> "$LOG"
    sleep 15
done
echo "=== end $(date) ===" >> "$LOG"
