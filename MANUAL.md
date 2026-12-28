# Powkiddy V90S Slot Lite User Manual

English | [简体中文](MANUAL-ZH-CN.md)

Applies to **v0.1.3** ｜ Base: KNULLI `20260511` (powkiddy-v90s) ｜ Frontend: Slot Lite R31 Chinese edition

> This manual describes how to assemble, use and maintain your own device. This
> project distributes no firmware images, ROMs, BIOSes, cover art or trademarked
> logos; obtain those from their respective official sources.

---

## Contents

1. [Hardware & Prerequisites](#1-hardware--prerequisites)
2. [Installation](#2-installation)
3. [Daily Operation](#3-daily-operation)
4. [ROM & Artwork Sharing](#4-rom--artwork-sharing)
5. [Audio Setup (Important)](#5-audio-setup-important)
6. [USB Online Debugging (ADB)](#6-usb-online-debugging-adb)
7. [Sleep, Power Saving & Freeze Recovery](#7-sleep-power-saving--freeze-recovery)
8. [Troubleshooting Quick Reference](#8-troubleshooting-quick-reference)
9. [Upgrading & Rollback](#9-upgrading--rollback)
10. [License & Credits](#10-license--credits)

---

## 1. Hardware & Prerequisites

| Item | Detail |
|---|---|
| Device | Powkiddy V90S (A133 Plus, 640×480, 4:3, clamshell, no analog stick) |
| Hardware limits | **No lid/Hall sensor**, **no 3.5 mm jack**, no built-in Wi-Fi |
| TF card | **Single-card mode**: one TF card in TF1 holds KNULLI, Slot Lite, ROMs and labels; **no second card (TF2) needed**. 16 GB+ recommended (8 GB minimum) |
| Base image | [KNULLI `20260511`](https://github.com/knulli-cfw/knulli-linux/releases/tag/20260511) → `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` |
| Frontend | Slot Lite R31 Chinese edition source & build (based on [slot-cfw/slot](https://github.com/slot-cfw/slot), GPL-3.0-or-later) |
| This project | [v90s-slot-lite-overlay](https://github.com/Mr8rock/v90s-slot-lite-overlay) v0.1.1+ incremental package |
| Tools | Rufus / balenaEtcher, `zig` (cross-compiler), ADB (optional) |

**USB port roles (counter-intuitive)**:

- **DC port**: Device mode, ADB debugging, **also power input**. Always use this for debugging.
- **OTG port**: Host mode, USB Wi-Fi dongle / storage, **no VBUS output**. Connecting to a PC gives `VID_0000&PID_0001` port reset failure (Code 43).

---

## 2. Installation

### 2.1 Write the official base image

1. Use Rufus / balenaEtcher to write `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` to TF1 (no pre-formatting needed).
2. Boot once and let KNULLI / EmulationStation finish initialisation, then power off.

### 2.2 Prepare Slot Lite R31

1. Obtain Slot Lite R31 Chinese source and build the `slot` binary (aarch64 static).
2. Apply the keymap patches (upstream BaseOS default remains intact):
   ```sh
   git apply patches/v90s-keymap-src.patch
   git apply patches/v90s-keymap-test.patch
   ```
3. Place the result under `userdata/slot/`: `System/slot`, `System/bezels/`, `Games/{GBA,GBC,GB,FC,SFC}/`, `Labels/{GBA,GBC,GB,FC,SFC}/`, `Config/`.

### 2.3 Apply the incremental overlay

With the card in a USB reader (Windows):

```sh
unzip v90s-slot-lite-overlay-v0.1.1.zip
cd overlay
# assuming G: is the boot partition and H: is userdata
./install-overlay.sh /g /h
```

On Linux / WSL pass the actual mount points. `scripts/build-card.sh` does the same.

### 2.4 Compile the one-shot progress bar (optional)

```sh
zig cc -target aarch64-linux-gnu -static -O2 \
    docs/v90s-boot-bar.c -o <userdata>/slot/System/boot-splash
chmod 755 <userdata>/slot/System/boot-splash
```

It paints one static framebuffer frame and exits (no loop, no page flip), preventing
flicker on slot entry. Delete `boot-splash` if you prefer no transition.

### 2.5 Configure knulli.conf and boot target

In `userdata/system/knulli.conf`:

```ini
system.usbmode=adb
audio.volume=100
audio.volume.boost=100
audio.headphone=7
global.bootgame.path=/userdata/system/slot-bootgame.sh
global.bootgame.cmd=bash /userdata/system/slot-bootgame.sh
```

In `userdata/system/boot-target.conf`:

```ini
boot_target=slot
```

Use `boot_target=knulli` to boot into EmulationStation instead.

### 2.6 Generate ES gamelists

Boot into ES, then run on the device (or via ADB):

```sh
python3 /userdata/system/gen_gamelists.py
python3 /userdata/system/patch_es_paths.py
```

`patch_es_paths.py` makes the minimal two-line change pointing ES `nes`/`snes` to
`/userdata/slot/Games/FC|SFC`; `gen_gamelists.py` creates `gamelist.xml` for all
five platforms.

---

## 3. Daily Operation

| Task | Action |
|---|---|
| Boot into slot | `boot_target=slot`, or ES Ports → "进入 slot Lite 中文" |
| Boot into ES | `boot_target=knulli`, or ES Ports → "开机默认进萤火虫 ES" |
| Return to ES from slot | Main menu → "退出到萤火虫 ES" (just below "关于") |
| Switch shelves | `L1` / `R1` on the slot shelf (previous / next platform); `L2` Favorites, `R2` Recents |
| Adjust volume | Hardware Vol± keys or ES menu SYSTEM VOLUME (both unified) |
| Sleep / wake | Short-press Power (slot doze: dark screen with faint glow); short-press again to wake |
| Long-press Power | 1 s opens the power menu (reboot / shutdown) |
| Closing the lid | **No sensor — no automatic sleep**; press Power manually |

The "Lid auto power-off (3 min)" setting is inert without a sensor; leave it off.

---

## 4. ROM & Artwork Sharing

Slot and ES share one copy of each ROM:

```
/userdata/slot/
├── Games/
│   ├── GBA/<title>.gba
│   ├── GBC/<title>.gbc
│   ├── GB/<title>.gb
│   ├── FC/<title>.zip          # contains .nes
│   ├── SFC/<title>.zip         # contains .sfc
│   └── <PLATFORM>/media/<title>/boxfront.png   # ES boxfront
├── Labels/
│   ├── <PLATFORM>/<title>.png  # slot cartridge label
│   └── cart_shell.txt          # per-cart shell colour/finish (optional)
└── Config/
    ├── bootlogo.bmp             # MUST be byte-identical to /boot/bootlogo.bmp
    └── slot.state
```

**Key rules**:

- ROM stem and label stem must match **exactly** (including Chinese characters and spaces).
- Whenever you replace `/boot/bootlogo.bmp`, also copy the same file to
  `/userdata/slot/Config/bootlogo.bmp`, otherwise slot rewrites `/boot` and
  corrupts the logo.
- ES `gba`/`gbc`/`gb`/`nes`/`snes` already point to these directories; rerun
  `gen_gamelists.py` after adding games.
- Per-cart shell colour/transparency: one line per game in `Labels/cart_shell.txt`:
  `<title> = auto|notched|rounded RRGGBB solid|clear|glitter` (`clear` = translucent).
  Visual editing is available via the external Cart Studio (https://studio.slot-cfw.fyi).
- Online label library: `https://art.slot-cfw.fyi/index.json` (CRC32 lookup).
  Slot's label downloader uses it first, falling back to libretro box art.

---

## 5. Audio Setup (Important)

**The single most important V90S rule:**

- ALSA `digital volume` **MUST remain `0`**. On this codec any non-zero value
  mutes the DAC entirely (verified: 0 → audible, 63 → silent, 0 → audible).
- Keep KNULLI's **stock** audio stack. Do **not** patch `/usr/bin/knulli-audio`,
  `/usr/bin/volume-button`, WirePlumber config, or add `S28v90saudio` /
  volume-sync daemons.
- Only set `knulli.conf`:
  - `audio.volume=100` (PipeWire soft mixer, 0–100)
  - `audio.headphone=7` (V90S has no jack; this is the built-in speaker gain, 0–7)
- To test silence: in ES run `paplay /usr/share/sounds/stereo-test.wav`. If silent
  with `digital volume=0`, check the speaker/hardware — do **not** raise
  `digital volume`.

---

## 6. USB Online Debugging (ADB)

1. Ensure `system.usbmode=adb` in `knulli.conf`.
2. Connect the PC to the **DC port** (not OTG).
3. On PC, `adb devices` should show `0123456789 device`; `adb shell` gives root.

Useful commands:

```sh
adb devices
adb shell "cat /proc/uptime; grep ' /boot ' /proc/mounts"
adb shell "md5sum /boot/bootlogo.bmp /userdata/slot/Config/bootlogo.bmp"
adb shell "tail -20 /userdata/slot/Logs/slot-v90s.log"
adb shell "tail -20 /userdata/system/logs/slot-watchdog.log"
adb shell "amixer -c 0 sget 'digital volume'"
adb shell "XDG_RUNTIME_DIR=/var/run pactl list sinks-raw | head -1"
adb reboot
```

- On `VID_0000&PID_0001 port reset failed`: hard-reset with a 10–15 s Power hold,
  then reseat the DC cable or try another USB port/cable.
- Framebuffer grabs (`cat /dev/fb0`) are only approximate because slot uses EGL
  double buffering; judge corruption by `/boot` mount state and logo MD5.

---

## 7. Sleep, Power Saving & Freeze Recovery

- **No lid sensor**: closing the lid does not sleep. Short-press Power to enter
  slot doze (backlight drops to floor 8/255, a faint glow).
- While slot runs, `S50triggerhappy` and `S96idlewatcher-daemon` are stopped and
  restored on exit, preventing KNULLI's 5-minute dim / 15-minute suspend from
  interrupting slot.
- The v2 watchdog handles stalls that no key can wake:
  - Dark screen (brightness ≤20) for **>200 s** → kill slot and auto-relaunch;
  - New key input followed by **>60 s** of continuous FUSE IO wait → kill slot
    and auto-relaunch;
  - Logs: `/userdata/system/logs/slot-watchdog.log`, `slot-health.log`.
- For a whole-system freeze (even `adb reboot` unresponsive, USB reset failure),
  hold Power for 10–15 s to hard-reset.

---

## 8. Troubleshooting Quick Reference

| Symptom | Check / Fix |
|---|---|
| Corrupted boot logo | `grep ' /boot ' /proc/mounts` must be `ro`; both `bootlogo.bmp` MD5s must match; verify `/boot/boot-custom.sh` contains the S65values4boot bind mount |
| Flicker on slot entry | Verify `slot-bootgame.sh` has `kill -STOP $ES_PIDS`; verify `boot-splash` is the one-shot static build |
| Menu / buttons misbehave | Verify `SLOT_KEYMAP=v90s` and `patches/v90s-keymap-src.patch`; inspect `Logs/input-trace.log` |
| Chinese ROM names garbled | Use Slot Lite R31 Chinese edition (embedded CJK fonts), not upstream slot |
| No sound at all | `digital volume` must be `0`; `audio.volume=100`, `audio.headphone=7`; test with `paplay`; never modify the stock audio stack |
| ES → slot crashes immediately | `userdata/roms/ports/slot-manual.sh` must call `bash /userdata/system/slot-bootgame.sh manual` |
| ES GBA/FC/SFC covers missing | Run `gen_gamelists.py`; check `Games/<PLATFORM>/media/<title>/boxfront.png` and `<image>` in `gamelist.xml` |
| Frozen, keys do nothing | Watchdog recovers within 200 s; hard-reset if the whole system is frozen |
| ADB not connecting | Use the **DC** port; check `system.usbmode=adb`; hard-reset and reseat |

---

## 9. Upgrading & Rollback

- **Upgrade overlay**: download the newer incremental zip, extract and run
  `./install-overlay.sh <boot> <userdata>`. Back up `userdata/system/` and
  `/boot/boot-custom.sh` first.
- **Rollback to official baseline**: run `tools/rollback-stable.bat` (Windows
  reader), or restore `/boot/boot-custom.sh` to the boot-logo-only version in
  `scripts/boot-custom.sh` and remove extra audio patches.
- **Upgrade KNULLI base**: back up `/boot/bootlogo.bmp`, `/boot/boot-custom.sh`
  and `userdata/system/knulli.conf`, reflash the official image, then reapply
  this overlay package.

---

## 10. License & Credits

Dual-licensed: the repository as a whole and `patches/` are
**GPL-3.0-or-later** (following upstream `slot-cfw/slot`); original scripts, C
source, configuration templates and documentation are **MIT** (each marked
`SPDX-License-Identifier: MIT`).

Full upstream attribution, version references and non-redistribution policy are
in `ATTRIBUTION.md` and `COPYING-POLICY.md`.

The "slot" name is used under the upstream fork naming policy: GB/GBC/GBA only,
feature parity with a tagged slot release except for hardware constraints, and
explicitly unofficial.
