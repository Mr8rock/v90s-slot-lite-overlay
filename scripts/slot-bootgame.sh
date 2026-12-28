#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
# # KNULLI V90S launcher for Slot Lite R31 — stable baseline.
# Install at /userdata/system/slot-bootgame.sh on the KNULLI userdata partition.
#
# - Called by global.bootgame at boot: honours /userdata/system/boot-target.conf
# - Called with "manual" from ES Ports: always launches slot
# - Stops KNULLI triggerhappy while slot runs so the power button uses slot's
#   fast doze/wake instead of KNULLI's system-wide suspend
# - Exit to ES via main menu "退出到萤火虫 ES" (right below "关于")
# - No boot splash: slot owns /dev/fb0 from the start, zero flicker
set -u

SLOT_ROOT=/userdata/slot
LOG="$SLOT_ROOT/Logs/slot-v90s.log"
CFG=/userdata/system/boot-target.conf
MANUAL=0
[ "${1:-}" = "manual" ] && MANUAL=1

mkdir -p "$SLOT_ROOT/Logs"

if [ "$MANUAL" -eq 0 ] && [ -f "$CFG" ]; then
    target="$(sed -n 's/^boot_target=//p' "$CFG" | head -1 | tr -d '\r')"
    if [ "$target" = "knulli" ]; then
        echo "boot_target=knulli -> ES $(date)" >> "$LOG"
        exit 0
    fi
fi

TH_DAEMON=/etc/init.d/S50triggerhappy
if [ -x "$TH_DAEMON" ]; then
    "$TH_DAEMON" stop >/dev/null 2>&1
fi

# Stop KNULLI's idle battery saver while slot runs. It would otherwise dim the
# screen at 5 min and call knulli-suspend at 15 min, bypassing slot's own
# doze/autosave/power-off logic. Slot manages idle power itself via the power
# button; V90S has no lid sensor so both systems' lid policies are inert.
IDLE_DAEMON=/etc/init.d/S96idlewatcher-daemon
if [ -x "$IDLE_DAEMON" ]; then
    "$IDLE_DAEMON" stop >/dev/null 2>&1
fi

# Freeze EmulationStation's EGL rendering while slot owns /dev/fb0.
# When entering slot from ES (manual Ports entry), ES keeps repainting the
# framebuffer and fights slot for it -> violent flicker / alternating screens.
ES_PIDS="$(pidof emulationstation 2>/dev/null || true)"

cleanup() {
    if [ -n "$ES_PIDS" ]; then
        kill -CONT $ES_PIDS 2>/dev/null || true
    fi
    if [ -x "$IDLE_DAEMON" ]; then
        "$IDLE_DAEMON" start >/dev/null 2>&1
    fi
    # Re-ensure MENU key triggerhappy binding after Slot exits (thd may restart
    # with a different config while ES is reloading).
    if [ -x /userdata/system/v90s-ensure-triggers.sh ]; then
        /userdata/system/v90s-ensure-triggers.sh
        TH_CONF="$(tr '\0' ' ' < /proc/$(pidof thd)/cmdline 2>/dev/null | sed -n 's/.*--triggers \([^ ]*\).*/\1/p')"
        [ -n "$TH_CONF" ] || TH_CONF=/etc/triggerhappy/triggers.d/multimedia_keys.conf
        kill -TERM $(pidof thd) 2>/dev/null || true
        sleep 0.4
        /usr/sbin/thd --daemon --triggers "$TH_CONF" --socket /var/run/thd.socket \
            --pidfile /var/run/thd.pid /dev/input/event0 /dev/input/event1 \
            /dev/input/event2 /dev/input/event3 /dev/input/event4 >/dev/null 2>&1 || true
    fi
    if [ -x "$TH_DAEMON" ]; then
        "$TH_DAEMON" start >/dev/null 2>&1
    fi
    # Restore ES/PipeWire volume after Slot releases the audio device
    SYSVOL="$(/usr/bin/knulli-settings-get audio.volume 2>/dev/null | tr -d '\r\n')"
    [ -n "$SYSVOL" ] && /userdata/system/v90s-sync-volume.sh "$SYSVOL" >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM
if [ -n "$ES_PIDS" ]; then
    kill -STOP $ES_PIDS 2>/dev/null || true
fi

export SLOT_ROOT
export SLOT_KEYMAP=v90s
export BASEOS_PLATFORM=a133
export BASEOS_TARGET=v90s
export BASEOS_MODEL=V90S
export IS_DSOS=0
export SLOT_TRACE_INPUT=1
export ALSA_CONFIG_PATH=/usr/share/alsa/alsa.conf

cd "$SLOT_ROOT"

# Sync KNULLI system volume into Slot state before launch (ES -> Slot).
# Use knulli.conf as source of truth (PipeWire sink can read 0 right after boot).
SYSVOL="$(/usr/bin/knulli-settings-get audio.volume 2>/dev/null | tr -d '\r\n')"
if [ -n "$SYSVOL" ] && [ "$SYSVOL" -ge 1 ] 2>/dev/null && [ "$SYSVOL" -le 100 ] 2>/dev/null; then
    STATE="$SLOT_ROOT/Config/slot.state"
    [ -f "$STATE" ] && sed -i "s/^volume=.*/volume=$SYSVOL/; s/^volume_hp=.*/volume_hp=$SYSVOL/" "$STATE"
    /userdata/system/v90s-sync-volume.sh "$SYSVOL" >/dev/null 2>&1 || true
    echo "volume sync ES->Slot: $SYSVOL" >> "$LOG"
fi

echo "===== slot-lite-v90s $(date) manual=$MANUAL =====" >> "$LOG"
echo "keymap=$SLOT_KEYMAP panel=4x3" >> "$LOG"

# Minimal one-shot progress bar: single framebuffer write, then exit.
if [ -x "$SLOT_ROOT/System/boot-splash" ]; then
    "$SLOT_ROOT/System/boot-splash" >/dev/null 2>&1
fi

for attempt in 1 2 3; do
    /lib/ld-linux-aarch64.so.1 "$SLOT_ROOT/System/slot" >> "$LOG" 2>&1 &
    SLOTPID=$!
    if [ -x /userdata/system/slot-health.sh ]; then
        start-stop-daemon -S -b -m -p /var/run/slot-health.pid -x /bin/sh -- \
            /userdata/system/slot-health.sh "$SLOTPID" >/dev/null 2>&1
    fi
    if [ -x /userdata/system/slot-watchdog.sh ]; then
        start-stop-daemon -S -b -m -p /var/run/slot-watchdog.pid -x /bin/sh -- \
            /userdata/system/slot-watchdog.sh "$SLOTPID" >/dev/null 2>&1
    fi
    wait "$SLOTPID"
    RC=$?
    start-stop-daemon -K -q -p /var/run/slot-health.pid >/dev/null 2>&1
    start-stop-daemon -K -q -p /var/run/slot-watchdog.pid >/dev/null 2>&1
    echo "slot exited rc=$RC attempt=$attempt $(date)" >> "$LOG"
    # rc=0 means user chose "退出到萤火虫 ES"; abnormal exit gets one auto-relaunch.
    [ "$RC" -eq 0 ] && break
    sleep 1
done
exit 0
