#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# Generates ES gamelist.xml for the 5 shared platforms, atomically per platform.
# Prints one progress line per platform so the TUI can show live status.

import os, sys, time, xml.sax.saxutils as sx

ROOT = "/userdata/slot/Games"
EXTS = {".gba", ".gbc", ".gb", ".zip", ".nes", ".sfc", ".smc"}
PLATFORMS = ("GBA", "GBC", "GB", "FC", "SFC")

only = None
if len(sys.argv) >= 3 and sys.argv[1] == "--platform":
    only = sys.argv[2]

t0 = time.time()
total_games = 0
total_images = 0
done_platforms = 0

for plat in PLATFORMS:
    if only and plat != only:
        continue
    d = os.path.join(ROOT, plat)
    if not os.path.isdir(d):
        print("SKIP %s (no dir)" % plat, flush=True)
        continue
    rows = []
    try:
        names = sorted(os.listdir(d))
    except OSError as e:
        print("ERROR %s: %s" % (plat, e), flush=True)
        continue
    for fn in names:
        try:
            if os.path.splitext(fn)[1].lower() not in EXTS:
                continue
            stem = os.path.splitext(fn)[0]
            # Artwork lives in the shared Labels/<PLATFORM>/<stem>.png tree
            label = "/userdata/slot/Labels/%s/%s.png" % (plat, stem)
            media = os.path.join(d, "media", stem, "boxfront.png")
            img = label if os.path.isfile(label) else (media if os.path.isfile(media) else None)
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
    target = os.path.join(d, "gamelist.xml")
    tmp = target + ".tmp"
    try:
        with open(tmp, "w", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n")
        os.replace(tmp, target)
    except OSError as e:
        print("ERROR %s write: %s" % (plat, e), flush=True)
        try:
            os.remove(tmp)
        except OSError:
            pass
        continue
    nimg = sum(1 for r in rows if r[2])
    total_games += len(rows)
    total_images += nimg
    done_platforms += 1
    print("OK %s %d games %d boxfronts" % (plat, len(rows), nimg), flush=True)

print("DONE %d platforms %d games %d boxfronts %.1fs" %
      (done_platforms, total_games, total_images, time.time() - t0), flush=True)
