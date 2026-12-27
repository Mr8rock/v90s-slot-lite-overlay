# Changelog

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
