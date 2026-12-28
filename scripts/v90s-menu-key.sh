#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# MENU (BTN_MODE) short press -> launch Slot Lite ONLY when ES is idle in its
# menu. Never fires while a game, emulator, or Slot itself is running.

LOG=/userdata/system/logs/menu-key.log
COOLDOWN=/tmp/v90s-menu-key.last
mkdir -p "$(dirname "$LOG")"

ES_PIDS="$(pidof emulationstation 2>/dev/null || true)"
[ -z "$ES_PIDS" ] && exit 0

# ES is SIGSTOP'd whenever a game or Slot owns the display -> do not interfere
for p in $ES_PIDS; do
    st="$(awk '{print $3}' /proc/"$p"/stat 2>/dev/null)"
    [ "$st" = "T" ] && exit 0
done

# Any emulator or Slot process alive -> gameplay, do not interfere
if pgrep -f 'emulatorlauncher|configgen|retroarch|libretro|/usr/bin/mgba|/usr/bin/gpsp|/usr/bin/fceumm|/usr/bin/snes9x|/usr/bin/ppsspp|/usr/bin/scummvm|/usr/bin/dosbox|/usr/bin/mupen|/usr/bin/flycast|/usr/bin/melonds|/userdata/slot/System/slot' >/dev/null 2>&1; then
    exit 0
fi

# Debounce only when we are actually about to launch (never lock out idle presses)
now="$(date +%s)"
if [ -f "$COOLDOWN" ]; then
    last="$(cat "$COOLDOWN" 2>/dev/null || echo 0)"
    [ $(( now - last )) -lt 2 ] && exit 0
fi
echo "$now" > "$COOLDOWN"

echo "$(date '+%Y-%m-%d %H:%M:%S') MENU -> launch Slot Lite (ES idle)" >> "$LOG"
exec bash /userdata/system/slot-bootgame.sh manual
