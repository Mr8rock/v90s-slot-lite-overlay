#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# # V90S slot freeze watchdog (v2).
#
# Case A (dark doze): backlight at floor brightness (faint glow) for > DARK_LIMIT
#   seconds -> slot is stuck in doze / power-off-on-FUSE, no key can recover it.
# Case B (lit UI freeze): a new key input was seen in input-trace.log, but slot
#   remains stuck in FUSE IO wait (request_wait_answer / __wait_on_buffer /
#   wait_on_page_bit) for > STUCK_LIMIT seconds without recovering.
# In both cases kill slot so slot-bootgame.sh relaunches it cleanly at the shelf.
#
# Invoked by slot-bootgame.sh with the slot PID; stopped on clean slot exit.

PID="$1"
LOG=/userdata/system/logs/slot-watchdog.log
PARAM=/sys/kernel/debug/dispdbg/param
TRACE=/userdata/slot/Logs/input-trace.log
DARK_LIMIT=200
STUCK_LIMIT=60
DARK_BRIGHTNESS=20

echo "=== watchdog v2 start $(date) pid=$PID ===" >> "$LOG"
dark_since=0
fuse_hits=0
last_input=""
input_seen_at=0

while kill -0 "$PID" 2>/dev/null; do
    bl="$(cat "$PARAM" 2>/dev/null || echo 255)"
    case "$bl" in ''|*[!0-9]*) bl=255 ;; esac
    now="$(date +%s)"
    wch="$(cat /proc/$PID/wchan 2>/dev/null || echo none)"
    fpid="$(pgrep -f 'mount.exfat' | head -1)"
    fw="$( [ -n "$fpid" ] && cat /proc/$fpid/wchan 2>/dev/null )"
    cur_input="$(tail -1 "$TRACE" 2>/dev/null || echo '')"

    # Case A: stuck dark (doze that never wakes or times out)
    if [ "$bl" -le "$DARK_BRIGHTNESS" ]; then
        if [ "$dark_since" -eq 0 ]; then
            dark_since="$now"
            echo "$(date +%T) DARK_START bl=$bl wchan=$wch" >> "$LOG"
        elif [ $((now - dark_since)) -ge "$DARK_LIMIT" ]; then
            echo "$(date +%T) FREEZE_DARK bl=$bl dark=$((now - dark_since))s wchan=$wch -> killing slot $PID" >> "$LOG"
            kill -9 "$PID" 2>/dev/null
            break
        fi
    else
        if [ "$dark_since" -ne 0 ]; then
            echo "$(date +%T) DARK_END bl=$bl after=$((now - dark_since))s" >> "$LOG"
            dark_since=0
        fi
    fi

    # Case B: lit UI frozen in FUSE IO after a key input
    if [ -n "$cur_input" ] && [ "$cur_input" != "$last_input" ]; then
        last_input="$cur_input"
        input_seen_at="$now"
        fuse_hits=0
    fi
    stuck=0
    case "$wch$fw" in
        *request_wait_answer*|*__wait_on_buffer*|*wait_on_page_bit*) stuck=1 ;;
    esac
    if [ "$stuck" -eq 1 ]; then
        fuse_hits=$((fuse_hits + 1))
    else
        fuse_hits=0
    fi
    if [ "$input_seen_at" -gt 0 ] && [ "$fuse_hits" -ge 4 ] && \
       [ $((now - input_seen_at)) -ge "$STUCK_LIMIT" ]; then
        echo "$(date +%T) FREEZE_LIT bl=$bl wchan=$wch exfat=$fw since_input=$((now - input_seen_at))s -> killing slot $PID" >> "$LOG"
        kill -9 "$PID" 2>/dev/null
        break
    fi
    [ "$fuse_hits" -eq 4 ] && echo "$(date +%T) FUSE_WARN bl=$bl wchan=$wch exfat=$fw" >> "$LOG"

    sleep 10
done
echo "=== watchdog end $(date) ===" >> "$LOG"
