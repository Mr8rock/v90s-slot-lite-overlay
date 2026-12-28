# V90S Slot Lite Overlay — v0.1

[简体中文](README-ZH-CN.md) | English ｜ [User Manual / 操作手册](MANUAL.md)

A board-level adaptation overlay that runs **Slot Lite R31 (Chinese frontend)** on the
**Powkiddy V90S** on top of the official **KNULLI** firmware.

> **This repository contains no firmware images, no prebuilt binaries, no fonts,
> no ROMs, no BIOSes, no cover art, and no trademarked logos.** It is an overlay
> of original scripts, patches, configuration templates and documentation. You
> supply the upstream components yourself from their official sources.

## Background

I'm an open-source handheld enthusiast. On my Anbernic RG SP I installed `slot`
and fell for its clean, Game Boy-focused shelf UI. I later bought a second-hand Powkiddy
V90S — a much less common device with few firmware options, especially in China.
KNULLI ("Firefly") runs well on it, but lacks that instant-shelf simplicity; stock
`slot` is built for BaseOS and does not support V90S.

I first tried combining upstream `slot` with KNULLI, but hit Chinese-localisation
problems. That led me to **Slot Lite**, the Chinese edition by Bilibili creator
`仲冬临沧November`. It keeps slot's clean style while adding Chinese UI, FC/SFC,
save sync and more — and the author was happy to share the source. On
**2026-12-27** he authorised me to publish and redistribute it, so I built the
V90S board adaptation on top of Slot Lite.

The adaptation was not easy: V90S has real hardware quirks (no lid/Hall sensor,
no 3.5 mm jack, ADC gamepad codes differing from BaseOS), and it took many
iterations to stabilise. The goal is to play GBA / GBC / GB / FC / SFC in slot's
clean style while still being able to drop back into KNULLI for everything else,
sharing a single copy of ROMs across both systems and generating ES `gamelist.xml`
automatically. I spent about two days on these details; there may still be issues
I haven't found.

I prepared both Chinese and English ready-to-deploy packages. I hear V90S actually
sells more outside China, so I'd love feedback from users worldwide to help polish
this adaptation.

## What this is

| Layer | Source | Role |
|---|---|---|
| Base OS | [KNULLI `20260511`](https://github.com/knulli-cfw/knulli-linux/releases/tag/20260511) — `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` | A133 Plus kernel, display, power, sound, USB gadget, EmulationStation |
| Frontend | Slot Lite R31 (Chinese edition, based on [slot-cfw/slot](https://github.com/slot-cfw/slot), GPL-3.0-or-later) | GBA / GBC / GB dedicated Chinese shelf UI |
| This repo | v0.1 overlay | V90S keymap patch, boot-logo protection, ES/ROM sharing, launcher, watchdog, docs |

## Adaptations included

- **V90S keymap (`SLOT_KEYMAP=v90s`)**: maps the 11 standard Linux `BTN_*` codes declared in
  the KNULLI V90S DTB `/adc_joystick` node. Upstream BaseOS mapping is preserved as default.
  See `patches/v90s-keymap-src.patch` and `patches/v90s-keymap-test.patch`.
- **Boot-logo corruption protection**: `scripts/boot-custom.sh` bind-mounts `/dev/null` over
  `/etc/init.d/S65values4boot` so shutdown never remounts `/boot` rw or rewrites FAT32.
- **ROM & artwork sharing**: ES `gba` / `gbc` / `gb` / `nes` / `snes` point to
  `/userdata/slot/Games/{GBA,GBC,GB,FC,SFC}`; slot uses `Labels/<PLATFORM>/<stem>.png`;
  ES uses `Games/<PLATFORM>/media/<stem>/boxfront.png`. `scripts/gen_gamelists.py` and
  `scripts/patch_es_paths.py` generate the gamelists and the two ES path edits.
- **Clean launcher**: `scripts/slot-bootgame.sh` stops KNULLI `triggerhappy` and
  `idlewatcher`, freezes ES rendering (`SIGSTOP`/`SIGCONT`) while slot owns `/dev/fb0`,
  supports `boot_target.conf` (`slot` / `knulli`), and auto-restarts on abnormal exit.
- **One-shot progress bar**: `src/v90s-boot-bar.c` paints a single static framebuffer
  frame and exits (no animation loop, no page flip) to avoid framebuffer contention.
- **Freeze watchdog v2**: `scripts/slot-watchdog.sh` + `scripts/slot-health.sh` recover
  both dark-doze stalls and lit-FUSE-IO stalls (>200 s dark, or >60 s FUSE wait after input).
- **Ports menu**: `slot-manual.sh` calls `bash /userdata/system/slot-bootgame.sh manual`.

## Important hardware / audio notes

- **V90S has no lid (Hall) sensor and no 3.5 mm headphone jack.** Both systems' lid
  policies are inert; `Headphone` in ALSA is actually the built-in speaker gain.
- **Do NOT set ALSA `digital volume` to anything other than `0`.** On this codec,
  any non-zero value mutes the DAC (see `docs/HARDWARE-V90S.md`). Keep KNULLI's stock
  audio stack; set only `knulli.conf` `audio.volume` (0–100) and `audio.headphone=7`.
- **USB debug port is DC**, not OTG. DC = Device/ADB + power input; OTG = Host, no VBUS.
  Enable with `system.usbmode=adb` in `knulli.conf`.

See `docs/HARDWARE-V90S.md` (中文) and `docs/HARDWARE-V90S-EN.md` (English) for full
measured details.

## Incremental overlay package (v0.1.3)

A copyright-clean zip (`v90s-slot-lite-overlay-v0.1.3.zip`) is attached to the
**v0.1.3 GitHub Release**. It contains only the files we authored or patched —
boot-custom.sh, launcher, health/watchdog, ES helpers, Ports entry, keymap
patches, config template, one-shot bar C source, and bilingual docs. It contains
**no** firmware image, binary, font, ROM, cover art, or logo.

To apply it to a TF card that already has the official KNULLI image:

```sh
unzip v90s-slot-lite-overlay-v0.1.3.zip
cd overlay
./install-overlay.sh /path/to/boot /path/to/userdata
```

Or rebuild the package yourself with `python3 scripts/make-overlay-zip.py`.

## Quick start

1. Write the official `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` to a TF1 card
   (8 GB minimum, 16 GB+ recommended). Boot once to let KNULLI initialise.
2. Build Slot Lite R31 from upstream sources and apply `patches/v90s-keymap-src.patch`
   and `patches/v90s-keymap-test.patch`. Place the resulting `slot` binary in
   `/userdata/slot/System/slot` with its `System/`, `Games/`, `Labels/`, `Config/` tree.
3. Copy overlay scripts:
   - `scripts/boot-custom.sh` → `/boot/boot-custom.sh` (chmod 755)
   - `scripts/slot-bootgame.sh` → `/userdata/system/slot-bootgame.sh` (chmod 755)
   - `scripts/slot-health.sh`, `scripts/slot-watchdog.sh` → `/userdata/system/`
   - `scripts/gen_gamelists.py`, `scripts/patch_es_paths.py` → run on device
4. Compile the one-shot bar with `zig cc -target aarch64-linux-gnu -static -O2
   src/v90s-boot-bar.c -o /userdata/slot/System/boot-splash` (or use `scripts/build-card.sh`).
5. Set `/userdata/system/knulli.conf`:
   ```
   system.usbmode=adb
   audio.volume=100
   audio.headphone=7
   global.bootgame.path=/userdata/system/slot-bootgame.sh
   global.bootgame.cmd=bash /userdata/system/slot-bootgame.sh
   ```
6. Set `/userdata/system/boot-target.conf` to `boot_target=slot` or `boot_target=knulli`.
7. Reboot. The boot options in ES Ports (`boot-to-slot.sh`, `boot-to-knulli.sh`) remain
   provided by the upstream image; `slot-manual.sh` must point to
   `bash /userdata/system/slot-bootgame.sh manual`.

## Repository layout

```
LICENSE-GPL-3.0     GPL-3.0-or-later (repository baseline / upstream derivatives)
LICENSE-MIT         MIT (original adaptation scripts & docs only)
COPYING-POLICY.*    Exact license boundary
ATTRIBUTION.*       Upstream credits, sources, version references
README*.md          This document (EN / ZH-CN)
CHANGELOG*.md       Release notes (EN / ZH-CN)
patches/            GPL-3.0-or-later patches against Slot Lite R31 sources
scripts/            MIT original overlay scripts
src/                MIT original C source (one-shot progress bar)
config/             MIT configuration templates
docs/               MIT hardware & debug notes
```

## Credits

- V90S adaptation, scripts and documentation: **Mr8rock** (https://github.com/Mr8rock)
- Slot Lite R31 Chinese edition: Bilibili `仲冬临沧November`
  ([BV1hNCtzREEL](https://www.bilibili.com/video/BV1hNCtzREEL)), who authorised
  redistribution on **2026-12-27**.
- Full source repository: https://github.com/Mr8rock/v90s-slot-lite-full

## Licensing

Dual-licensed by design:

- **GPL-3.0-or-later** for the repository as a whole and for `patches/` (derivatives of
  `slot-cfw/slot`, GPL-3.0-or-later, per GPLv3 §5).
- **MIT** for the original scripts, C source, configuration templates and documentation
  written specifically for this V90S adaptation (each marked `SPDX-License-Identifier: MIT`).

Upstream KNULLI, slot / Slot Lite, mGBA, gpSP, Gambatte, libretro, and font authors retain
all rights to their respective works. No upstream binary, font, artwork, ROM or logo is
redistributed in this repository. See `ATTRIBUTION.md` and `COPYING-POLICY.md`.

"slot" is used under the upstream fork naming policy: GB/GBC/GBA only, feature parity
with a tagged slot release except for hardware constraints, and explicitly unofficial.
