# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# import os, xml.sax.saxutils as sx

ROOT = "/userdata/slot/Games"
EXTS = {".gba", ".gbc", ".gb", ".zip", ".nes", ".sfc", ".smc"}

for plat in ("GBA", "GBC", "GB", "FC", "SFC"):
    d = os.path.join(ROOT, plat)
    if not os.path.isdir(d):
        continue
    rows = []
    for fn in sorted(os.listdir(d)):
        if os.path.splitext(fn)[1].lower() not in EXTS:
            continue
        stem = os.path.splitext(fn)[0]
        img = "./media/%s/boxfront.png" % stem
        if not os.path.isfile(os.path.join(d, "media", stem, "boxfront.png")):
            img = None
        rows.append((fn, stem, img))
    lines = ['<?xml version="1.0"?>', "<gameList>"]
    for fn, stem, img in rows:
        lines.append("  <game>")
        lines.append("    <path>./%s</path>" % sx.escape(fn))
        lines.append("    <name>%s</name>" % sx.escape(stem))
        if img:
            lines.append("    <image>%s</image>" % sx.escape(img))
        lines.append("  </game>")
    lines.append("</gameList>")
    with open(os.path.join(d, "gamelist.xml"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(plat, "games", len(rows), "with boxfront", sum(1 for r in rows if r[2]))
