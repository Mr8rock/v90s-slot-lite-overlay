# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# p = "/userdata/system/configs/emulationstation/es_systems.cfg"
s = open(p, encoding="utf-8").read()
a = "<path>/userdata/roms/nes</path>"
b = "<path>/userdata/slot/Games/FC</path>"
c = "<path>/userdata/roms/snes</path>"
d = "<path>/userdata/slot/Games/SFC</path>"
print("nes_hits", s.count(a), "snes_hits", s.count(c))
assert s.count(a) == 1 and s.count(c) == 1
s = s.replace(a, b).replace(c, d)
open(p, "w", encoding="utf-8").write(s)
print("patched")
