#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# ES Ports entry: Launch Slot Lite (menu selection IS confirmation)

source /userdata/system/v90s-tui.sh
TUI_LOGFILE=/userdata/system/logs/ports-launch.log
ES_PIDS="$(pidof emulationstation 2>/dev/null || true)"
[ -n "$ES_PIDS" ] && kill -STOP $ES_PIDS 2>/dev/null || true
cleanup() { [ -n "$ES_PIDS" ] && kill -CONT $ES_PIDS 2>/dev/null || true; }
trap cleanup EXIT INT TERM

tui_log "=== Launch Slot Lite confirmed via ES menu ==="
python3 /userdata/system/v90s-fbui.py enter "Launching Slot Lite"
[ -n "$ES_PIDS" ] && kill -CONT $ES_PIDS 2>/dev/null || true
ES_PIDS=""
exec bash /userdata/system/slot-bootgame.sh manual
