#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# Local overlay installer for a TF card that ALREADY has the official KNULLI
# V90S image and a Slot Lite R31 tree written by the user.
#
# Usage:
#   ./build-card.sh /path/to/mounted/boot /path/to/mounted/userdata
#
# Example (Windows Git Bash with card letters):
#   ./build-card.sh /g /h
#
# This script never downloads or writes any firmware image, ROM, font,
# artwork, or upstream binary.

set -eu
BOOT="${1:-}"
USERDATA="${2:-}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"

if [ -z "$BOOT" ] || [ -z "$USERDATA" ]; then
    echo "Usage: $0 <boot-partition-mount> <userdata-partition-mount>" >&2
    echo "Example: $0 /g /h" >&2
    exit 1
fi

for d in "$BOOT" "$USERDATA"; do
    [ -d "$d" ] || { echo "Missing mount: $d" >&2; exit 1; }
done
[ -f "$BOOT/bootlogo.bmp" ] || { echo "Not a KNULLI boot partition: $BOOT" >&2; exit 1; }
[ -d "$USERDATA/slot/System" ] || { echo "Slot tree not found under $USERDATA/slot" >&2; exit 1; }

# 1) Boot customization (only the boot-logo corruption fix)
cp -f "$HERE/scripts/boot-custom.sh" "$BOOT/boot-custom.sh"
chmod 755 "$BOOT/boot-custom.sh"

# 2) Launcher + health/watchdog
mkdir -p "$USERDATA/system"
cp -f "$HERE/scripts/slot-bootgame.sh" "$USERDATA/system/slot-bootgame.sh"
cp -f "$HERE/scripts/slot-health.sh" "$USERDATA/system/slot-health.sh"
cp -f "$HERE/scripts/slot-watchdog.sh" "$USERDATA/system/slot-watchdog.sh"
chmod 755 "$USERDATA/system/"*.sh

# 3) ES entry script (if Ports exists)
if [ -f "$USERDATA/roms/ports/gamelist.xml" ]; then
    printf '#!/bin/bash\nbash /userdata/system/slot-bootgame.sh manual\n' \
        > "$USERDATA/roms/ports/slot-manual.sh"
    chmod 755 "$USERDATA/roms/ports/slot-manual.sh"
fi

# 4) Compile one-shot progress bar if aarch64 zig is available
if command -v zig >/dev/null 2>&1 && [ -f "$HERE/src/v90s-boot-bar.c" ]; then
    zig cc -target aarch64-linux-gnu -static -O2 \
        "$HERE/src/v90s-boot-bar.c" -o "$USERDATA/slot/System/boot-splash"
    chmod 755 "$USERDATA/slot/System/boot-splash"
    echo "Compiled one-shot boot-splash"
else
    echo "zig not found: compile src/v90s-boot-bar.c on a host with zig, or remove boot-splash."
fi

# 5) Gamelists (run on device after booting, or with python3 here if paths are relative)
echo "Overlay installed."
echo "Next on device:"
echo "  python3 /userdata/system/gen_gamelists.py"
echo "  python3 /userdata/system/patch_es_paths.py"
echo "  (copy scripts/gen_gamelists.py and scripts/patch_es_paths.py to /userdata/system/ first)"
echo "Then set knulli.conf and boot-target.conf per README."
