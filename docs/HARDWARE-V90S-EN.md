# Powkiddy V90S Hardware Facts (ADB-verified)

[简体中文](HARDWARE-V90S-ZH-CN.md) | English

This document records measured V90S hardware facts and is the sole reference for
this adaptation. **Do not infer hardware capabilities from partial bitmasks or a
single trace.**

## Specifications

| Item | Detail |
|---|---|
| SoC | Allwinner A133 Plus, quad Cortex-A53 1.8–2.0 GHz |
| GPU | PowerVR GE8300 (not Mali) |
| RAM | 1 GB DDR3 |
| Display | 3.5" IPS, 640×480, 4:3, 60 Hz |
| Form factor | Clamshell, dual hinge |
| Storage | **Single-card mode**: one TF card in TF1 holds KNULLI, Slot Lite, ROMs and labels; no second card needed |
| Controls | D-pad, A/B/X/Y, L1/R1/L2/R2, Select, Start, Menu(Mode), Power, Vol±, Reset |
| Absent | Analog sticks, L3/R3, Bluetooth, built-in Wi-Fi (USB dongle), 3.5 mm jack, **lid/Hall sensor** |
| Other | Rumble motor, AXP2202 PMIC |

## Authoritative key codes

Source: `knulli-cfw/knulli-linux`,
`board/allwinner/a133/powkiddy-v90s/partitions/boot_package.fex`,
DTB at offset `0xaa000`, `/adc_joystick` (`adc-joypad`, `adc_gamepad`,
`joypad-vendor = 0x133`, `poll-interval = 10`).

| Node | Label | `linux,code` | Linux name | slot Btn |
|---|---|---|---|---|
| button@0 | Button A | 0x130 | BTN_SOUTH | A |
| button@1 | Button B | 0x131 | BTN_EAST | B |
| button@2 | Button X | 0x133 | BTN_NORTH | X |
| button@3 | Button Y | 0x134 | BTN_WEST | Y |
| button@8 | Upper Left | 0x136 | BTN_TL | L1 |
| button@9 | Upper Right | 0x137 | BTN_TR | R1 |
| button@10 | Lower Left | 0x138 | BTN_TL2 | L2 |
| button@11 | Lower Right | 0x139 | BTN_TR2 | R2 |
| button@12 | Select | 0x13a | BTN_SELECT | Select |
| button@13 | Start | 0x13b | BTN_START | Start |
| button@17 | Mode | 0x13c | BTN_MODE | Menu |

D-pad: `EV_ABS` `ABS_HAT0X = 0x10`, `ABS_HAT0Y = 0x11`.
Codes `0x132` and `0x135` do not exist in the DTB.

Upstream slot BaseOS uses compact custom codes (`0x132`=Y, `0x134`=L1,
`0x136`=Select, ...): only A/B/X coincide with V90S. Hence `SLOT_KEYMAP=v90s`
selects `v90s_code_to_btn()` at runtime while leaving upstream default intact.

## USB port roles (counter-intuitive, measured)

| Port | Controller | Role | Use | VBUS |
|---|---|---|---|---|
| **DC** | `5100000.udc-controller` (`usbc0@0`, `usb_port_type=0`) | Device | ADB debugging | Power input |
| **OTG** | `5200000.ehci1` + `5200000.ohci1` (`usbc1@0`) | Host | USB Wi-Fi dongle / storage | No VBUS output |

ADB must use the **DC** port; OTG produces `VID_0000&PID_0001` port reset
failure (Code 43). Enable via `system.usbmode=adb` in `knulli.conf`; gadget
enumerates as `USB\VID_1D6B&PID_0104` (`sun50iw10`), root access.

## Audio: keep KNULLI's stock stack (measured conclusion)

- **V90S has no 3.5 mm headphone jack.** `/sys/class/extcon/extcon0/state` is
  always `HEADPHONE=0`. ALSA's `Headphone` control (0–7) is actually the
  built-in speaker gain; `HpSpeaker` is the speaker amplifier switch.
- **ALSA `digital volume` MUST stay `0`.** On this `sunxi-internal-codec`,
  writing any non-zero value mutes the DAC entirely. Boot log shows
  `sunxi-internal-codec codec: dac digital volume get failed`.
  Three-segment verification (BGM off, only `digital volume` changed):
  `0` → 1 beep heard, `63` → 2 beeps silent, `0` → 3 beeps heard (4 total).
- Known-good baseline: `digital volume=0`, `LINEOUT volume=0`,
  `Headphone=7`, `pactl sink=100%`, `audio.volume=100`, `audio.headphone=7`.
  Both stock volume keys (`100→95→100`) and ES software slider work.
- Do **not** patch `/usr/bin/knulli-audio`, `/usr/bin/volume-button`,
  `/etc/wireplumber/wireplumber.conf.d/51-builtinspeaker.conf`, or add
  `S28v90saudio` / volume-sync daemons.

## Lid / sleep / power saving

`/proc/bus/input/devices` contains no `EV_SW` / `SW_LID` device. Therefore
KNULLI `system.lid=suspend` and slot's `LidOff` (3 min) are both inert.
KNULLI `idlewatcher` (`idle=300`, `extended=900`) is stopped while slot runs
and restored on exit. In slot, short-press Power triggers `doze()` (backlight
to floor 8/255, a faint glow), and doze timeout powers off. The v2 watchdog
recovers stalls that no key can wake.

## Per-cart shell appearance

Slot supports per-game shell colour / finish via
`Labels/cart_shell.txt`: `ROM stem = auto|notched|rounded RRGGBB solid|clear|glitter`.
`clear` shows the cart interior at 80% opacity. The visual Cart Studio editor
lives at https://studio.slot-cfw.fyi (external website, not bundled).
