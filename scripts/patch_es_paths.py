#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# Point ES's 5 GB-family systems at the shared /userdata/slot/Games directories.

import os

CANDIDATES = [
    "/etc/emulationstation/es_systems.cfg",
    "/userdata/system/configs/emulationstation/es_systems.cfg",
]
PAIRS = [
    ("<path>/userdata/roms/gba</path>",  "<path>/userdata/slot/Games/GBA</path>"),
    ("<path>/userdata/roms/gbc</path>",  "<path>/userdata/slot/Games/GBC</path>"),
    ("<path>/userdata/roms/gb</path>",   "<path>/userdata/slot/Games/GB</path>"),
    ("<path>/userdata/roms/nes</path>",  "<path>/userdata/slot/Games/FC</path>"),
    ("<path>/userdata/roms/snes</path>", "<path>/userdata/slot/Games/SFC</path>"),
]

for p in CANDIDATES:
    if not os.path.isfile(p):
        continue
    s = open(p, encoding="utf-8").read()
    out = s
    for a, b in PAIRS:
        out = out.replace(a, b)
    if out != s:
        open(p, "w", encoding="utf-8").write(out)
        print("patched", p)
    else:
        print("already ok", p)
