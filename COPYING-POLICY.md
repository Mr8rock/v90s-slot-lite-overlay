# Licensing Policy (v0.1)

[简体中文](COPYING-POLICY-ZH-CN.md) | English

This repository uses a **dual-license boundary** to respect both the author's
wish (MIT for original adaptation work) and upstream GPLv3 obligations.

## GPL-3.0-or-later (`LICENSE-GPL-3.0`)

Applies to:

- The repository as a whole when combined with upstream-derived material.
- Everything under `patches/` — modifications to `slot-cfw/slot` /
  Slot Lite R31 source (`crates/slot/src/input/evdev.rs`,
  `crates/slot/tests/evdev.rs`), which are GPL-3.0-or-later derivatives
  under GPLv3 §5.

A GPLv3 derivative work cannot be relicensed as MIT. Therefore this repository
is not labelled MIT as a whole.

## MIT (`LICENSE-MIT`)

Applies ONLY to original files written for this V90S adaptation, each marked
`SPDX-License-Identifier: MIT`:

- `scripts/boot-custom.sh`
- `scripts/slot-bootgame.sh`
- `scripts/slot-health.sh`
- `scripts/slot-watchdog.sh`
- `scripts/gen_gamelists.py`
- `scripts/patch_es_paths.py`
- `scripts/build-card.sh`
- `scripts/make-overlay-zip.py`
- `src/v90s-boot-bar.c`
- `config/*`, `docs/*`, `tools/*`, `README*.md`, `MANUAL*.md`, `CHANGELOG*.md`, `ATTRIBUTION*.md`

MIT-licensed code is also compatible with being merged into a GPLv3 work, so
downstream users may combine these files with the upstream GPL project freely.

## Not redistributed

To avoid copyright and trademark infringement, this repository deliberately
excludes:

- KNULLI `.img.gz` / `.img` firmware images and any extracted rootfs/boot files
- Slot Lite / slot prebuilt binaries, CJK fonts, and SVG/PNG artwork
- Custom boot logos (including composite KNULLI + slot logos)
- All ROMs, BIOSes, save states, cheats, cover art, cartridge labels, and
  scraped thumbnails
- Modified upstream binaries such as patched `progressbar` executables

Users obtain those from their respective official sources and assemble locally
using `scripts/build-card.sh` and the instructions in `README.md`.
