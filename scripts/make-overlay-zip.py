#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# Build a copyright-clean incremental overlay zip for Powkiddy V90S.
# Contains ONLY original scripts, patches, config templates and documentation.
# No firmware, no binaries, no fonts, no ROMs, no cover art, no logos.
#
# Usage: python3 scripts/make-overlay-zip.py [output.zip]

import os, sys, stat, zipfile

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "dist", "v90s-slot-lite-overlay-v0.1.3.zip")

INSTALL_SH = """#!/bin/sh
# SPDX-License-Identifier: MIT
# Incremental overlay installer. Usage: ./install-overlay.sh <boot-mount> <userdata-mount>
set -eu
BOOT="${1:-}"
UD="${2:-}"
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -d "$BOOT" ] && [ -d "$UD" ] || {
    echo "Usage: $0 <boot-mount> <userdata-mount>" >&2; exit 1;
}
[ -f "$BOOT/bootlogo.bmp" ] || { echo "Not a KNULLI boot partition" >&2; exit 1; }
mkdir -p "$UD/system" "$UD/roms/ports"
cp -f "$HERE/boot/boot-custom.sh" "$BOOT/boot-custom.sh"
cp -f "$HERE/userdata/system/"* "$UD/system/"
cp -f "$HERE/userdata/roms/ports/slot-manual.sh" "$UD/roms/ports/slot-manual.sh"
chmod 755 "$BOOT/boot-custom.sh" "$UD/system/"*.sh "$UD/system/"*.py "$UD/roms/ports/slot-manual.sh"
echo "Overlay installed. On device run: python3 /userdata/system/gen_gamelists.py && python3 /userdata/system/patch_es_paths.py"
echo "Compile docs/v90s-boot-bar.c with zig cc -target aarch64-linux-gnu -static -O2 to /userdata/slot/System/boot-splash"
"""

items = []
def add(rel_src, arcname, mode=None):
    items.append((os.path.join(HERE, rel_src), arcname, mode))

add("scripts/boot-custom.sh", "overlay/boot/boot-custom.sh", 0o755)
for f in ("slot-bootgame.sh", "slot-health.sh", "slot-watchdog.sh",
          "gen_gamelists.py", "patch_es_paths.py"):
    add("scripts/" + f, "overlay/userdata/system/" + f, 0o755)
add("config/knulli.conf.example", "overlay/userdata/system/knulli.conf.additions", 0o644)
for f in ("v90s-keymap-src.patch", "v90s-keymap-test.patch"):
    add("patches/" + f, "overlay/patches/" + f, 0o644)
for f in ("README.md", "README-ZH-CN.md", "MANUAL.md", "MANUAL-ZH-CN.md",
          "CHANGELOG.md", "CHANGELOG-ZH-CN.md",
          "ATTRIBUTION.md", "ATTRIBUTION-ZH-CN.md", "COPYING-POLICY.md",
          "COPYING-POLICY-ZH-CN.md", "LICENSE-MIT", "LICENSE-GPL-3.0"):
    add(f, "overlay/docs/" + f, 0o644)
add("src/v90s-boot-bar.c", "overlay/docs/v90s-boot-bar.c", 0o644)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
    for src, arc, mode in items:
        data = open(src, "rb").read()
        zi = zipfile.ZipInfo(arc)
        zi.compress_type = zipfile.ZIP_DEFLATED
        zi.external_attr = (mode | stat.S_IFREG) << 16
        zi.create_system = 3
        z.writestr(zi, data)
    zi = zipfile.ZipInfo("overlay/install-overlay.sh")
    zi.compress_type = zipfile.ZIP_DEFLATED
    zi.external_attr = (0o755 | stat.S_IFREG) << 16
    zi.create_system = 3
    z.writestr(zi, INSTALL_SH.encode("utf-8"))

print("Built", OUT, os.path.getsize(OUT), "bytes,", len(items) + 1, "files")
