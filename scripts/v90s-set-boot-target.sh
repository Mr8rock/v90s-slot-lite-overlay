#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# Robustly write /userdata/system/boot-target.conf with direct + atomic fallback
# and diagnostics on failure. Usage: v90s-set-boot-target.sh slot|knulli

set -u
TARGET="${1:-}"
CFG=/userdata/system/boot-target.conf
LOG=/userdata/system/logs/ports-boottarget.log
mkdir -p "$(dirname "$LOG")" 2>/dev/null || true

if [ "$TARGET" != "slot" ] && [ "$TARGET" != "knulli" ]; then
    echo "$(date '+%F %T') ERROR invalid target '$TARGET'" >> "$LOG" 2>/dev/null
    exit 2
fi

ok=0
if printf 'boot_target=%s\n' "$TARGET" > "$CFG" 2>/dev/null; then
    ok=1
elif printf 'boot_target=%s\n' "$TARGET" > "$CFG.v90stmp" 2>/dev/null && mv -f "$CFG.v90stmp" "$CFG" 2>/dev/null; then
    ok=1
fi

if [ "$ok" -eq 1 ]; then
    readback="$(tr -d '\r\n' < "$CFG" 2>/dev/null)"
    if [ "$readback" = "boot_target=$TARGET" ]; then
        echo "$(date '+%F %T') OK wrote $readback (target=$TARGET)" >> "$LOG" 2>/dev/null
        exit 0
    fi
fi

echo "$(date '+%F %T') ERROR could not write $CFG (target=$TARGET)" >> "$LOG" 2>/dev/null
ls -la "$CFG" "$CFG.v90stmp" >> "$LOG" 2>&1 || true
id >> "$LOG" 2>&1 || true
grep ' /userdata ' /proc/mounts >> "$LOG" 2>&1 || true
exit 1
