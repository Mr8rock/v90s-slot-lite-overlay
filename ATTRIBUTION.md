# Attribution & Upstream References (v0.1)

[简体中文](ATTRIBUTION-ZH-CN.md) | English

This project is a board-level adaptation, not an independent work. The following
upstream projects and authors are credited. **None of their binaries, fonts,
artwork, ROMs, or logos are redistributed in this repository.**

## Upstream components

| Project | Author / Maintainer | Source | Version referenced | License |
|---|---|---|---|---|
| KNULLI | KNULLI CFW team | https://github.com/knulli-cfw/knulli-linux | `20260511` (`knulli-a133-powkiddy-v90s-scarab-20260511.img.gz`) | GPL-3.0-or-later (plus third-party components; see upstream) |
| slot | Brandon T. Kowalski | https://github.com/slot-cfw/slot | `v1.16.2` (upstream latest); adaptation baseline is Slot Lite R31 | GPL-3.0-or-later |
| Slot Lite R31 (Chinese edition) | Bilibili `仲冬临沧November` ([video BV1hNCtzREEL](https://www.bilibili.com/video/BV1hNCtzREEL)) — Chinese UI, CJK fonts, FC/SFC, LinkSave | `源码.zip` & `Slot-Lite-4x3-640x480.zip`, 2026-12-11 | R31 (Slot 1.9.0-R31) | GPL-3.0-or-later + upstream font licenses |
| mGBA | endrift | https://github.com/mgba-emu/mgba | bundled by upstream slot | MIT |
| gpSP | Exophase / upstream slot integration | — | bundled by upstream slot | GPL-2.0-or-later |
| Gambatte | Gambatte contributors | — | bundled by upstream slot | GPL-2.0-or-later |
| libretro / RetroArch | Libretro team | https://github.com/libretro | thumbnails / core metadata referenced online only | GPL-2.0-or-later |
| Cart Studio / art library | slot-cfw | https://studio.slot-cfw.fyi , https://art.slot-cfw.fyi | online lookup only, not redistributed | upstream terms |
| CJK fonts | Original font authors | bundled in Slot Lite R31 | see upstream `licenses/` | see upstream font licenses |

## Authorization

On **2026-12-27**, Bilibili creator `仲冬临沧November`
([BV1hNCtzREEL](https://www.bilibili.com/video/BV1hNCtzREEL)) authorised
**Mr8rock** to publish and redistribute the Slot Lite R31 Chinese edition source
and derived V90S adaptation, with credit preserved. The full source repository is
published at https://github.com/Mr8rock/v90s-slot-lite-full under
GPL-3.0-or-later.

## Adaptation author

- V90S keymap, boot-logo protection, ES/ROM sharing, launcher, watchdog,
  documentation and test scripts: **Mr8rock**

## Trademarks

Powkiddy, KNULLI, slot, Nintendo, Game Boy, Game Boy Color, Game Boy Advance,
Anbernic and all game titles are trademarks or registered trademarks of their
respective owners. No trademarked logo or cover artwork is included.

## DTB-derived facts

The V90S key codes in `docs/HARDWARE-V90S*.md` and `patches/` are factual
observations of the public `/adc_joystick` `linux,code` values in
`board/allwinner/a133/powkiddy-v90s/partitions/boot_package.fex` from
`knulli-cfw/knulli-linux`. No upstream source code is copied into this repo.
