# Changelog

## v0.1.6 (2026-12-28)

- Fixed `Boot into Slot Lite / KNULLI ES by Default` failure: the deployed script had a stray `$` in `$CFG=/userdata/system/boot-target.conf`, leaving `$CFG` empty. Both entries now call `v90s-set-boot-target.sh` (direct + atomic write with readback verification and diagnostics).
- Fixed MENU key working only once: moved the debounce write after the ES-idle check (2s), added `v90s-ensure-triggers.sh` to keep `BTN_MODE` bindings in both `multimedia_keys.conf` and `multimedia_keys_disabled.conf`, and re-ensure/restart `thd` on Slot exit.
- Documented the **single-card setup**: everything lives on one TF card in TF1, no second card required; corrected earlier dual-TF statements in hardware docs and manuals.
- Normalised remaining helper scripts to LF.

## v0.1.5 (2026-12-28)

Consolidated adaptation-script update after full on-device testing. Mirrored
identically across the Chinese and English runtime packages.

### Boot & Logo Corruption
- Converted `boot-custom.sh` from CRLF to LF, fixing the `#!/bin/sh\r` failure that
  prevented the `S65values4boot` bind mount and corrupted `/boot/bootlogo.bmp`;
  all scripts are LF and deployment enforces LF normalisation.
- Added `fix-boot.sh`: on-device `fsck.fat` repair, official logo restore from
  `bootlogo.baseos.bmp`, and three-way logo MD5 alignment.
- `boot-custom.sh` now persists triggerhappy bindings (MENU key and TUI helpers)
  across reboots.

### ES Paths & Gamelists
- Added `v90s-es-paths.py`: persistent userdata override at
  `/userdata/system/configs/emulationstation/es_systems.cfg` for all 5 systems,
  with `slot` / `es` bidirectional switching and gamelist rebuild (1453 games /
  1453 covers from `Labels/<PLATFORM>/<stem>.png`).
- `gen_gamelists.py` uses absolute Labels paths and atomic writes;
  `patch_es_paths.py` fixes all 5 systems (previously only nes/snes).

### Blue/White Framebuffer Ports TUI
- Added `v90s-fbui.py`: `mmap` dual-buffer drawing directly on `/dev/fb0` with
  blue/white confirm, progress, result and "entering" pages. Because ES grabs
  evdev during Ports scripts, menu selection is the confirmation and scripts
  never read keys — zero hangs.
- Added 5 Ports entries with English names/descriptions: Launch Slot Lite / Boot
  into Slot Lite by Default / Boot into KNULLI ES by Default / Refresh Gamelists /
  Restore ES ROM Paths.
- Retained `v90s-tui.sh`, `v90s-tui-a.sh`, `v90s-tui-b.sh`,
  `v90s-tui-answer.sh` and triggerhappy bridge scripts.

### MENU Key, Volume & Timezone
- Added `v90s-menu-key.sh`: `BTN_MODE` launches Slot Lite only when ES is idle in
  its menu; detects frozen ES and emulator processes so gameplay is never
  disturbed; 5-second debounce.
- Added `v90s-sync-volume.sh`: `knulli.conf`'s `audio.volume` as source of truth;
  unsuspends the PipeWire sink before writing (`set-sink-volume` is silently
  ignored while SUSPENDED), then syncs `audio.volume` and `pactl`;
  `slot-bootgame.sh` syncs on entry and exit.
- `apply-config.ps1` writes `system.timezone=Asia/Shanghai` into `knulli.conf`
  to match Slot's timezone.

### Content Cleanup & Restoration
- Added `v90s-clean-roms.sh`: whitelist fully preserves `emulators/`, `tools/`,
  `ports/`, `_info.txt`, `.keep` and license notes; removes only bundled sample
  ROMs and artwork.
- Restored `emulators/gamelist.xml` and 4 images from
  `/usr/share/knulli/datainit/roms/emulators/`.

## v0.1.4 (2026-12-27)

- Standardised adaptation credit to **Mr8rock** across all scripts, C source,
  licenses and attribution documents.
- Recorded the **2026-12-27** redistribution authorization from Bilibili creator
  `仲冬临沧November` in `ATTRIBUTION.md` / `ATTRIBUTION-ZH-CN.md`.
- Linked the full source repository `Mr8rock/v90s-slot-lite-full`.

## v0.1.3 (2026-12-27)

- Corrected Slot Lite R31 attribution to Bilibili creator `仲冬临沧November`
  and added the upstream video reference `BV1hNCtzREEL`; clarified exact source
  package names (`源码.zip` / `Slot-Lite-4x3-640x480.zip`, 2026-12-11).

## v0.1.2 (2026-12-27)

- Added bilingual user manual (`MANUAL.md` / `MANUAL-ZH-CN.md`): installation,
  daily operation, ROM/artwork sharing, audio rules, ADB debugging, sleep and
  freeze recovery, troubleshooting and rollback.
- Included the manuals in the incremental overlay zip and linked them from both
  READMEs.

## v0.1.1 (2026-12-27)

- Added `scripts/make-overlay-zip.py` (MIT) to build a copyright-clean incremental
  overlay zip from this repository.
- Published `v90s-slot-lite-overlay-v0.1.1.zip` as a GitHub Release asset:
  only original scripts, patches, config template, C source and bilingual docs;
  no firmware, binaries, fonts, ROMs, cover art or logos.
- Documented incremental package installation in `README.md` / `README-ZH-CN.md`.

## v0.1 (2026-12-27)

First public overlay release for Powkiddy V90S.

### Added
- `patches/v90s-keymap-src.patch` and `patches/v90s-keymap-test.patch`: runtime
  `SLOT_KEYMAP=v90s` keymap derived from the official KNULLI V90S DTB, with
  regression tests and upstream BaseOS default preserved.
- `scripts/boot-custom.sh`: bind-mount `/dev/null` over `/etc/init.d/S65values4boot`
  to prevent shutdown-time FAT32 boot-logo corruption. No audio patches.
- `scripts/slot-bootgame.sh`: launcher with ES freeze, `triggerhappy`/`idlewatcher`
  suspension, `boot_target.conf`, and abnormal-exit restart.
- `scripts/slot-health.sh` and `scripts/slot-watchdog.sh`: freeze diagnostics and
  v2 watchdog (dark doze >200 s; lit FUSE IO stall >60 s after input).
- `src/v90s-boot-bar.c`: one-shot static progress bar (MIT).
- `scripts/gen_gamelists.py` and `scripts/patch_es_paths.py`: ES/ROM sharing setup.
- `scripts/build-card.sh`: local assembly helper (does not download or bundle
  any third-party binary).
- Bilingual documentation (English / 简体中文), attribution, and dual-license
  policy.

### Notes / Known limitations
- V90S has no lid sensor and no 3.5 mm headphone jack; lid policies are inert.
- ALSA `digital volume` MUST remain `0` on this codec; non-zero values mute the
  DAC. Keep KNULLI's stock audio stack and configure `audio.volume` /
  `audio.headphone` in `knulli.conf` only.
- Occasional USB enumeration failures on the DC port require a hard power reset.
- No upstream firmware, binaries, fonts, artwork, ROMs or logos are included.
