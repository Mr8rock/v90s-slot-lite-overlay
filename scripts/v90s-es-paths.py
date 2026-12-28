#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# Manage the userdata ES systems override so KNULLI reboot never resets paths.
# Usage: v90s-es-paths.py slot|es
#   slot: 5 systems -> /userdata/slot/Games/{GBA,GBC,GB,FC,SFC}, gamelists from slot
#   es:   5 systems -> /userdata/roms/{gba,gbc,gb,nes,snes}, gamelists from ES roms

import os, sys, shutil, time, xml.sax.saxutils as sx

SRC = "/etc/emulationstation/es_systems.cfg"
DST = "/userdata/system/configs/emulationstation/es_systems.cfg"
LOGFILE = "/userdata/system/logs/ports-gamelist.log"

# (ES system name, slot platform, ES rom dir)
SYSTEMS = [
    ("gba",  "GBA", "/userdata/roms/gba"),
    ("gbc",  "GBC", "/userdata/roms/gbc"),
    ("gb",   "GB",  "/userdata/roms/gb"),
    ("nes",  "FC",  "/userdata/roms/nes"),
    ("snes", "SFC", "/userdata/roms/snes"),
]
EXTS = {".gba", ".gbc", ".gb", ".zip", ".nes", ".sfc", ".smc", ".7z"}

def log(msg):
    os.makedirs(os.path.dirname(LOGFILE), exist_ok=True)
    with open(LOGFILE, "a", encoding="utf-8") as f:
        f.write("%s %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), msg))
    print(msg, flush=True)

def write_systems_override(mode):
    os.makedirs(os.path.dirname(DST), exist_ok=True)
    # Always rebuild from the clean upstream template so switching is reversible
    shutil.copy2(SRC, DST)
    s = open(DST, encoding="utf-8").read()
    for name, plat, es_dir in SYSTEMS:
        slot_dir = "/userdata/slot/Games/%s" % plat
        old = "<path>%s</path>" % es_dir
        new = "<path>%s</path>" % (slot_dir if mode == "slot" else es_dir)
        s = s.replace(old, new)
        if mode == "es":
            # Restore any previously slot-pointed path back to the ES rom dir
            s = s.replace("<path>%s</path>" % slot_dir, old)
    open(DST, "w", encoding="utf-8").write(s)
    log("wrote %s override (%s)" % (DST, mode))

def write_gamelist(folder, label_dir=None):
    if not os.path.isdir(folder):
        return 0, 0
    rows = []
    for fn in sorted(os.listdir(folder)):
        try:
            if os.path.splitext(fn)[1].lower() not in EXTS:
                continue
            stem = os.path.splitext(fn)[0]
            img = None
            if label_dir:
                p = os.path.join(label_dir, stem + ".png")
                if os.path.isfile(p):
                    img = p
            rows.append((fn, stem, img))
        except OSError:
            continue
    lines = ['<?xml version="1.0"?>', "<gameList>"]
    for fn, stem, img in rows:
        lines.append("  <game>")
        lines.append("    <path>./%s</path>" % sx.escape(fn))
        lines.append("    <name>%s</name>" % sx.escape(stem))
        if img:
            lines.append("    <image>%s</image>" % sx.escape(img))
        lines.append("  </game>")
    lines.append("</gameList>")
    target = os.path.join(folder, "gamelist.xml")
    tmp = target + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    os.replace(tmp, target)
    return len(rows), sum(1 for r in rows if r[2])

def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "slot"
    if mode not in ("slot", "es"):
        print("usage: v90s-es-paths.py slot|es", file=sys.stderr)
        sys.exit(2)
    write_systems_override(mode)
    if "--paths-only" in sys.argv:
        log("MODE %s paths-only DONE" % mode)
        return
    total = imgs = 0
    for name, plat, es_dir in SYSTEMS:
        folder = ("/userdata/slot/Games/%s" % plat) if mode == "slot" else es_dir
        label_dir = ("/userdata/slot/Labels/%s" % plat) if mode == "slot" else None
        n, im = write_gamelist(folder, label_dir)
        total += n
        imgs += im
        log("  %s %s: %d games %d images" % (name, folder, n, im))
    log("MODE %s DONE: %d games %d images" % (mode, total, imgs))

if __name__ == "__main__":
    main()
