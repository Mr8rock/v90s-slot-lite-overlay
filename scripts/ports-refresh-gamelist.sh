#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# ES Ports entry: Refresh Gamelists (menu selection IS confirmation; no key reading)

source /userdata/system/v90s-tui.sh
ES_PIDS="$(pidof emulationstation 2>/dev/null || true)"
[ -n "$ES_PIDS" ] && kill -STOP $ES_PIDS 2>/dev/null || true
cleanup() { [ -n "$ES_PIDS" ] && kill -CONT $ES_PIDS 2>/dev/null || true; }
trap cleanup EXIT INT TERM

TUI_LOGFILE=/userdata/system/logs/ports-gamelist.log
PLATFORMS="GBA GBC GB FC SFC"
TOTAL=5
tui_log "=== Refresh Gamelists confirmed via ES menu ==="
python3 /userdata/system/v90s-fbui.py notice "Refresh Gamelists" 1.5 "Updating 5 platforms..."
python3 /userdata/system/v90s-fbui.py progress "Refresh Gamelists" 0 "$TOTAL" "Patching ES paths..."
python3 /userdata/system/patch_es_paths.py >> "$TUI_LOGFILE" 2>&1
done=0; games=0; imgs=0; errors=0
start=$(date +%s)
for plat in $PLATFORMS; do
    python3 /userdata/system/v90s-fbui.py progress "Refresh Gamelists" "$done" "$TOTAL" "Platform: $plat"
    out="$(python3 /userdata/system/gen_gamelists.py --platform "$plat" 2>&1)"
    rc=$?
    echo "$out" >> "$TUI_LOGFILE"
    [ "$rc" -ne 0 ] && errors=$((errors+1))
    n="$(echo "$out" | sed -n 's/^OK [^ ]* \([0-9]*\) games \([0-9]*\) boxfronts.*/\1 \2/p' | tail -1)"
    set -- $n
    games=$((games + ${1:-0})); imgs=$((imgs + ${2:-0}))
    done=$((done+1))
    python3 /userdata/system/v90s-fbui.py progress "Refresh Gamelists" "$done" "$TOTAL" "Finished $plat"
done
python3 /userdata/system/v90s-es-paths.py slot --paths-only >> "$TUI_LOGFILE" 2>&1
elapsed=$(( $(date +%s) - start ))
tui_log "RESULT: $done/$TOTAL platforms, $games games, $imgs boxfronts, errors=$errors, ${elapsed}s"
if [ "$errors" -gt 0 ]; then
    python3 /userdata/system/v90s-fbui.py notice "Finished with Errors" 3 "$errors platform(s) failed" "See $TUI_LOGFILE"
else
    python3 /userdata/system/v90s-fbui.py notice "Done" 3 "$games games, $imgs boxfronts" "Reloading EmulationStation..."
fi
kill -CONT $ES_PIDS 2>/dev/null || true
ES_PIDS=""
kill -TERM $(pidof emulationstation 2>/dev/null) 2>/dev/null || true
sleep 3
exit 0
