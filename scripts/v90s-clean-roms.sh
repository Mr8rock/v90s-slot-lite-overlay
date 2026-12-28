#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# Remove ALL KNULLI bundled SAMPLE ROMs, their artwork/media, sample subfolders
# and gamelist.xml, keeping ONLY:
#   - /userdata/roms/emulators/*        (PPSSPP.sh, ScummVM.sh, gamelist, images)
#   - /userdata/roms/tools/*            (gamelist, images, .sh)
#   - /userdata/roms/ports/*.sh, gamelist.xml, _info.txt
#   - _info.txt in every system dir, .keep placeholders, *license* notes
# Usage: bash /userdata/system/v90s-clean-roms.sh [--dry-run|--apply]
# Default is --dry-run. Never touches /userdata/slot.

set -u
ROMS=/userdata/roms
LOG=/userdata/system/logs/ports-clean.log
APPLY=0
[ "${1:-}" = "--apply" ] && APPLY=1
mkdir -p "$(dirname "$LOG")"

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }

log "=== clean-roms (whitelist) apply=$APPLY ==="
echo "=== clean-roms (whitelist) apply=$APPLY ==="
echo "Target: $ROMS (never touches /userdata/slot)"
echo "Keeping: emulators/, tools/, Ports *.sh + gamelist.xml, _info.txt, .keep, licenses"

removed=0
kept=0
act() {
    local label="$1" path="$2"
    if [ "$APPLY" -eq 1 ]; then
        rm -rf -- "$path" 2>/dev/null
        log "DEL  $label"
    else
        echo "DEL  $label"
    fi
    removed=$((removed + 1))
}
keep() { kept=$((kept + 1)); log "KEEP $1"; }

for dir in "$ROMS"/*; do
    [ -d "$dir" ] || continue
    sys="$(basename "$dir")"

    # Emulators and tools directories are fully preserved
    if [ "$sys" = "emulators" ] || [ "$sys" = "tools" ]; then
        keep "$sys/ (full preserved dir)"
        continue
    fi

    for item in "$dir"/* "$dir"/.[!.]*; do
        [ -e "$item" ] || continue
        name="$(basename "$item")"
        low="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')"

        if [ "$sys" = "ports" ]; then
            case "$low" in
                *.sh|gamelist.xml|_info.txt) keep "$sys/$name"; continue ;;
            esac
            act "$sys/$name" "$item"
            continue
        fi

        case "$low" in
            _info.txt|.keep) keep "$sys/$name"; continue ;;
            *license*|*licence*) keep "$sys/$name"; continue ;;
        esac

        act "$sys/$name" "$item"
    done
done
echo "=== summary: $removed removals, $kept kept (apply=$APPLY) ==="
log "=== summary: $removed removals, $kept kept (apply=$APPLY) ==="
