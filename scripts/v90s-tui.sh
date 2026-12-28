#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# Shared blue/white ANSI TUI for V90S KNULLI Ports scripts.
# Zero dependencies: no dialog, no whiptail, no ncurses.
# Works over /dev/tty (or /dev/tty1 fallback) under EmulationStation.

TUI_TTY=/dev/tty
[ -w "$TUI_TTY" ] || TUI_TTY=/dev/tty1

TUI_RESET=$'\033[0m'
TUI_BLUE=$'\033[44;97m'
TUI_TITLE=$'\033[1;44;97m'
TUI_HL=$'\033[1;46;30m'
TUI_DIM=$'\033[1;44;97m'
TUI_WARN=$'\033[41;97m'
TUI_CLEAR=$'\033[2J\033[H'
TUI_WIDTH=46

TUI_LOGFILE="${TUI_LOGFILE:-/userdata/system/logs/ports.log}"

tui_log() {
    mkdir -p "$(dirname "$TUI_LOGFILE")"
    echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$TUI_LOGFILE"
}

tui_line() {
    local s="$1"
    printf '%s%-*s%s\n' "$TUI_BLUE" "$TUI_WIDTH" "$s" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
}

tui_blank() {
    printf '%s%*s%s\n' "$TUI_BLUE" "$TUI_WIDTH" '' "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
}

tui_head() {
    local title="$1"
    printf '%s' "$TUI_CLEAR" > "$TUI_TTY" 2>/dev/null
    printf '%s%*s%s\n' "$TUI_TITLE" "$TUI_WIDTH" '' "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    printf '%s%-*s%s\n' "$TUI_TITLE" "$TUI_WIDTH" "  $title" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    printf '%s%*s%s\n' "$TUI_TITLE" "$TUI_WIDTH" '' "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    tui_blank
}

tui_footer() {
    printf '%s%*s%s\n' "$TUI_TITLE" "$TUI_WIDTH" '' "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
}

# Read one key from TTY with timeout (seconds). Returns key in TUI_KEY, empty on timeout.
tui_getkey() {
    local timeout="${1:-1}"
    TUI_KEY=''
    [ -r "$TUI_TTY" ] || return 1
    IFS= read -r -s -n 1 -t "$timeout" TUI_KEY < "$TUI_TTY" 2>/dev/null || true
    return 0
}

# Confirm screen. Args: TITLE, line1, line2, ...  Optional env TUI_AUTOCONFIRM (seconds, default 8)
# Returns 0 = confirmed, 1 = cancelled.
tui_confirm() {
    local title="$1"; shift
    local auto="${TUI_AUTOCONFIRM:-8}"
    local i
    tui_head "$title"
    for i in "$@"; do
        printf '%s  %-*s%s\n' "$TUI_BLUE" "$((TUI_WIDTH-2))" "$i" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    done
    tui_blank
    printf '%s  [ENTER / A] Confirm    [ESC / B] Cancel%s\n' \
        "$TUI_HL" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    printf '%s  Auto-confirm in %ss%s\n' "$TUI_BLUE" "$auto" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    tui_footer

    local start=$(date +%s) key
    while :; do
        tui_getkey 1
        key="$TUI_KEY"
        case "$key" in
            ''|$'\r'|$'\n'|' '|'a'|'A') return 0 ;;
            $'\033'|'b'|'B'|'q'|'Q') return 1 ;;
        esac
        [ $(( $(date +%s) - start )) -ge "$auto" ] && return 0
    done
}

# Progress bar. Args: label, done, total, detail
tui_progress() {
    local label="$1" done="$2" total="$3" detail="${4:-}"
    local pct=0 bars=0 width=32
    [ "$total" -gt 0 ] && pct=$(( done * 100 / total ))
    [ "$total" -gt 0 ] && bars=$(( pct * width / 100 ))
    local filled='' empty=''
    printf -v filled '%*s' "$bars" ''
    printf -v empty '%*s' "$((width-bars))" ''
    filled="${filled// /#}"
    empty="${empty// /-}"
    printf '\033[1G\033[2K%s %-16s %s%s%s %3d%%\n' \
        "$TUI_BLUE" "$label" "$TUI_HL" "$filled" "$empty" "$pct" > "$TUI_TTY" 2>/dev/null
    [ -n "$detail" ] && printf '\033[1G\033[2K%s   %-*s%s\n' \
        "$TUI_BLUE" "$((TUI_WIDTH-3))" "${detail:0:42}" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
}

# Result screen. Args: TITLE, line1, line2, ...
# Waits up to 4 s or any key.
tui_result() {
    local title="$1"; shift
    tui_head "$title"
    local i
    for i in "$@"; do
        printf '%s  %-*s%s\n' "$TUI_BLUE" "$((TUI_WIDTH-2))" "$i" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    done
    tui_blank
    printf '%s  Press any key to continue...%s\n' "$TUI_HL" "$TUI_RESET" > "$TUI_TTY" 2>/dev/null
    tui_footer
    tui_getkey 4 || true
}
