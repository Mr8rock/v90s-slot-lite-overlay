#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# ES Ports entry: Boot into KNULLI ES by Default (menu selection IS confirmation)

source /userdata/system/v90s-tui.sh
TUI_LOGFILE=/userdata/system/logs/ports-boottarget.log
ES_PIDS="$(pidof emulationstation 2>/dev/null || true)"
[ -n "$ES_PIDS" ] && kill -STOP $ES_PIDS 2>/dev/null || true
cleanup() { [ -n "$ES_PIDS" ] && kill -CONT $ES_PIDS 2>/dev/null || true; }
trap cleanup EXIT INT TERM

tui_log "=== Boot into KNULLI ES by Default confirmed via ES menu ==="
if /userdata/system/v90s-set-boot-target.sh knulli; then
    new="$(tr -d '\r\n' < /userdata/system/boot-target.conf 2>/dev/null)"
    tui_log "OK: boot target now $new"
    python3 /userdata/system/v90s-fbui.py notice "Done" 3 "Boot target: $new" "KNULLI ES will launch on next boot."
else
    tui_log "ERROR: failed to set boot target, see $TUI_LOGFILE"
    python3 /userdata/system/v90s-fbui.py notice "Failed" 4 "Could not set boot target" "See $TUI_LOGFILE"
fi
