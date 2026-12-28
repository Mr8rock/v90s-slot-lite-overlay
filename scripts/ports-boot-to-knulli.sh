#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# ES Ports entry: Boot into KNULLI ES by Default (menu selection IS confirmation; no key reading)

source /userdata/system/v90s-tui.sh
ES_PIDS="$(pidof emulationstation 2>/dev/null || true)"
[ -n "$ES_PIDS" ] && kill -STOP $ES_PIDS 2>/dev/null || true
cleanup() { [ -n "$ES_PIDS" ] && kill -CONT $ES_PIDS 2>/dev/null || true; }
trap cleanup EXIT INT TERM

$CFG=/userdata/system/boot-target.conf
TUI_LOGFILE=/userdata/system/logs/ports-boottarget.log
tui_log "=== Boot into KNULLI ES confirmed via ES menu ==="
if printf 'boot_target=knulli\n' > "$CFG" 2>/dev/null; then
    new="$(tr -d '\r\n' < "$CFG")"
    tui_log "OK: wrote boot_target=knulli (readback=$new)"
    python3 /userdata/system/v90s-fbui.py notice "Done" 3 "Boot target: $new" "KNULLI ES will launch on next boot."
else
    tui_log "ERROR: failed to write $CFG"
    python3 /userdata/system/v90s-fbui.py notice "Failed" 4 "Could not write $CFG" "See $TUI_LOGFILE"
fi
