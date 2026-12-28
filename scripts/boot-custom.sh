#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# # KNULLI V90S /boot/boot-custom.sh — DIAGNOSTIC: official audio baseline.
# Only the bootlogo corruption fix is active; all V90S audio patches disabled.

if ! mount -o bind /dev/null /etc/init.d/S65values4boot >/dev/null 2>&1; then
    for key in wifi.enabled wifi.ssid wifi.key wifi2.ssid wifi2.key wifi3.ssid wifi3.key \
               wifi.hidden.ssid wifi.hidden.key wifi.adhoc.ssid wifi.adhoc.key \
               splash.screen.enabled system.timezone es.resolution system.hostname; do
        val="$(/usr/bin/knulli-settings-get "$key" 2>/dev/null)"
        [ -n "$val" ] && /usr/bin/knulli-settings-set -f /boot/knulli-boot.conf "$key" "$val" >/dev/null 2>&1
    done
fi

# Ensure MENU -> Slot Lite and A/B TUI bridge triggers survive reboot
TH=/etc/triggerhappy/triggers.d/multimedia_keys.conf
if [ -f "$TH" ]; then
    grep -q 'v90s-menu-key.sh' "$TH" || printf 'BTN_MODE 1 /userdata/system/v90s-menu-key.sh\n' >> "$TH"
    grep -q 'v90s-tui-a.sh' "$TH" || printf 'BTN_GAMEPAD 1 /userdata/system/v90s-tui-a.sh\nBTN_B 1 /userdata/system/v90s-tui-b.sh\n' >> "$TH"
fi

exit 0
