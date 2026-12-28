#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# Keep knulli.conf audio.volume and PipeWire sink volume in sync with Slot.
V="$1"
[ -n "$V" ] || exit 0
/usr/bin/knulli-settings-set audio.volume "$V" >/dev/null 2>&1 || true
# PipeWire ignores set-sink-volume while SUSPENDED; unsuspend and let it settle
# before setting directly (knulli-audio internal probes can re-trigger suspend).
pactl suspend-sink @DEFAULT_SINK@ 0 >/dev/null 2>&1 || true
sleep 0.3
pactl set-sink-volume @DEFAULT_SINK@ "${V}%" >/dev/null 2>&1 || true
exit 0
