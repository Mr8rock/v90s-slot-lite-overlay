#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# ES Ports menu entry: run AFTER copying ROMs / covers into /userdata/slot/Games
# and /userdata/slot/Labels. Patches ES nes/snes paths and regenerates
# gamelist.xml for GBA, GBC, GB, FC, SFC with boxfront links.

LOG=/userdata/system/logs/refresh-gamelist.log
mkdir -p /userdata/system/logs
{
    echo "=== refresh-gamelist $(date) ==="
    python3 /userdata/system/patch_es_paths.py
    python3 /userdata/system/gen_gamelists.py
    echo "=== done $(date) ==="
} >> "$LOG" 2>&1
sleep 2
exit 0
