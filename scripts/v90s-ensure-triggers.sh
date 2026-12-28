#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# Ensure MENU -> Slot Lite and A/B TUI bindings exist in every thd config variant.
for TH in /etc/triggerhappy/triggers.d/multimedia_keys.conf \
          /etc/triggerhappy/triggers.d/multimedia_keys_disabled.conf; do
    [ -f "$TH" ] || continue
    grep -q 'v90s-menu-key.sh' "$TH" || printf 'BTN_MODE 1 /userdata/system/v90s-menu-key.sh\n' >> "$TH"
    grep -q 'v90s-tui-a.sh' "$TH" || printf 'BTN_GAMEPAD 1 /userdata/system/v90s-tui-a.sh\nBTN_B 1 /userdata/system/v90s-tui-b.sh\n' >> "$TH"
done
exit 0
