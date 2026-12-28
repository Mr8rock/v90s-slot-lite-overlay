#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# ES Ports entry: Restore ES ROM Paths (menu selection IS confirmation; no key reading)

source /userdata/system/v90s-tui.sh
ES_PIDS="$(pidof emulationstation 2>/dev/null || true)"
[ -n "$ES_PIDS" ] && kill -STOP $ES_PIDS 2>/dev/null || true
cleanup() { [ -n "$ES_PIDS" ] && kill -CONT $ES_PIDS 2>/dev/null || true; }
trap cleanup EXIT INT TERM

TUI_LOGFILE=/userdata/system/logs/ports-gamelist.log
tui_log "=== Restore ES ROM Paths confirmed via ES menu ==="
python3 /userdata/system/v90s-fbui.py notice "Restoring ES Paths" 1.5 "Pointing to /userdata/roms/*"
python3 /userdata/system/v90s-fbui.py progress "Restoring ES Paths" 1 2 "Rebuilding ES gamelists..."
out="$(python3 /userdata/system/v90s-es-paths.py es 2>&1)"
rc=$?
echo "$out" >> "$TUI_LOGFILE"
python3 /userdata/system/v90s-fbui.py progress "Restoring ES Paths" 2 2 "Done"
tui_log "v90s-es-paths.py es rc=$rc"
if [ "$rc" -ne 0 ]; then
    python3 /userdata/system/v90s-fbui.py notice "Failed" 3 "Could not restore ES paths" "See $TUI_LOGFILE"
else
    python3 /userdata/system/v90s-fbui.py notice "Done" 3 "ES now points to /userdata/roms/*" "Reloading EmulationStation..."
fi
kill -CONT $ES_PIDS 2>/dev/null || true
ES_PIDS=""
kill -TERM $(pidof emulationstation 2>/dev/null) 2>/dev/null || true
sleep 3
exit 0
