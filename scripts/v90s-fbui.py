#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mr8rock (V90S adaptation author)
# See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
#
# Blue/white framebuffer TUI for Powkiddy V90S KNULLI Ports scripts.
# Zero external deps beyond PIL. Fail-safe: any error or timeout = CANCEL.
# Exit codes: 0 = confirmed, 1 = cancelled/timeout, 2 = TUI error.

import os, sys, select, struct, time, mmap, glob, fcntl, termios, traceback, subprocess, atexit
from PIL import Image, ImageDraw, ImageFont

W, H = 640, 480
BLUE = (10, 62, 150)
BLUE_DARK = (6, 42, 108)
WHITE = (255, 255, 255)
CYAN = (0, 205, 225)
RED = (180, 40, 40)

FB = "/dev/fb0"
ERRLOG = "/userdata/system/logs/fbui-error.log"
FONTS = "/usr/share/fonts/dejavu"
_fb_fd = None
_fb_size = None

f_title = ImageFont.truetype(FONTS + "/DejaVuSansMono-Bold.ttf", 26)
f_body = ImageFont.truetype(FONTS + "/DejaVuSansMono.ttf", 21)
f_small = ImageFont.truetype(FONTS + "/DejaVuSansMono.ttf", 17)

def err(msg):
    try:
        os.makedirs(os.path.dirname(ERRLOG), exist_ok=True)
        with open(ERRLOG, "a", encoding="utf-8") as f:
            f.write("%s %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), msg))
    except OSError:
        pass
    print(msg, file=sys.stderr)

def fb_init():
    """Open fb0 and determine its mmap length from FBIOGET_VSCREENINFO."""
    global _fb_fd, _fb_size
    if _fb_fd is None:
        _fb_fd = os.open(FB, os.O_RDWR)
    if _fb_size is None:
        try:
            # struct fb_var_screeninfo: xres@0, yres@4, xres_virtual@8,
            # yres_virtual@12, bits_per_pixel@24
            vi = fcntl.ioctl(_fb_fd, termios.FBIOGET_VSCREENINFO, b"\0" * 160)
            xv, yv, bpp = struct.unpack_from("<III", vi, 8)
            _fb_size = xv * yv * (bpp // 8)
        except Exception:
            _fb_size = W * H * 4 * 2
    return _fb_fd, _fb_size

def frame_base():
    img = Image.new("RGB", (W, H), BLUE)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W - 1, 66], fill=BLUE_DARK)
    d.rectangle([0, H - 48, W - 1, H - 1], fill=BLUE_DARK)
    return img, d

def show(img):
    """KNULLI's fbdev rejects write(2) but permits mmap(2); paint every frame."""
    fd, size = fb_init()
    r, g, b, a = img.convert("RGBA").split()
    data = Image.merge("RGBA", (b, g, r, a)).tobytes()
    frame = W * H * 4
    mm = mmap.mmap(fd, size)
    try:
        for off in range(0, size - frame + 1, frame):
            mm[off:off + frame] = data
    finally:
        mm.close()

WAIT_FILE = "/tmp/v90s-tui-waiting"
ANS_FILE = "/tmp/v90s-tui-answer"

def begin_input():
    """Use triggerhappy's A/B bridge (ES grabs evdev, so only thd sees keys)."""
    try:
        os.remove(ANS_FILE)
    except OSError:
        pass
    open(WAIT_FILE, "w").close()
    atexit.register(end_input)

def end_input():
    for p in (WAIT_FILE, ANS_FILE):
        try:
            os.remove(p)
        except OSError:
            pass

def poll_answer(timeout):
    """Return 'A', 'B', or None within timeout seconds."""
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            val = open(ANS_FILE, encoding="utf-8").read().strip()
            if val in ("A", "B"):
                return val
        except OSError:
            pass
        time.sleep(0.1)
    return None

def show_busy(title):
    """Immediate feedback the moment the user confirms."""
    img, d = frame_base()
    d.text((24, 18), title, font=f_title, fill=WHITE)
    d.text((24, 120), "Executing...", font=f_body, fill=WHITE)
    d.rectangle([24, 200, W - 24, 246], fill=CYAN)
    d.text((24, 268), "Please wait", font=f_title, fill=BLUE_DARK)
    show(img)

def cmd_confirm(args):
    title = args[0] if args else "Confirm"
    lines = args[1:]
    # Manual confirmation ONLY: only A confirms. Timeout cancels (never confirms)
    # so an unreadable key can never leave the device stuck on this screen.
    auto = int(os.environ.get("V90S_FBUI_TIMEOUT", "30"))
    img, d = frame_base()
    d.text((24, 18), title, font=f_title, fill=WHITE)
    y = 88
    for line in lines:
        d.text((24, y), line[:48], font=f_body, fill=WHITE)
        y += 32
    d.rectangle([24, H - 116, W - 24, H - 64], fill=CYAN)
    d.text((36, H - 106), "A / ENTER : Confirm", font=f_small, fill=BLUE_DARK)
    d.text((36, H - 82),  "B / ESC   : Cancel (auto in %ds)" % auto, font=f_small, fill=BLUE_DARK)
    show(img)

    begin_input()
    start = time.time()
    while True:
        k = poll_answer(min(0.2, max(0.1, auto - (time.time() - start))))
        if k == "A":
            end_input()
            show_busy("Confirmed")
            return 0
        if k == "B":
            return 1
        if auto > 0 and time.time() - start >= auto:
            return 1

def cmd_enter(args):
    """Pure blue 'entering' splash when launching Slot Lite; no key reading."""
    title = args[0] if args else "Launching Slot Lite"
    img, d = frame_base()
    d.text((24, 18), title, font=f_title, fill=WHITE)
    d.text((24, 160), "Entering Slot Lite...", font=f_body, fill=WHITE)
    d.rectangle([24, 220, W - 24, 266], fill=CYAN)
    d.text((24, 290), "Please wait", font=f_small, fill=WHITE)
    show(img)
    time.sleep(0.4)

def cmd_notice(args):
    """Show a blue/white feedback page for N seconds; no key reading at all."""
    title = args[0] if args else "Working"
    try:
        duration = float(args[1])
    except (IndexError, ValueError):
        duration = 3.0
    lines = args[2:]
    img, d = frame_base()
    d.text((24, 18), title, font=f_title, fill=WHITE)
    y = 96
    for line in lines:
        d.text((24, y), line[:48], font=f_body, fill=WHITE)
        y += 34
    d.rectangle([24, H - 92, W - 24, H - 56], fill=CYAN)
    d.text((36, H - 84), "Returning to ES...", font=f_small, fill=BLUE_DARK)
    show(img)
    time.sleep(duration)

def cmd_result(args):
    title = args[0] if args else "Done"
    lines = args[1:]
    img, d = frame_base()
    d.text((24, 18), title, font=f_title, fill=WHITE)
    y = 96
    for line in lines:
        d.text((24, y), line[:48], font=f_body, fill=WHITE)
        y += 34
    d.rectangle([24, H - 104, W - 24, H - 60], fill=CYAN)
    d.text((38, H - 94), "Press A / B to return to ES", font=f_small, fill=BLUE_DARK)
    show(img)
    begin_input()
    start = time.time()
    # Wait for user acknowledgement; 30s safety cap only closes the result page.
    while time.time() - start < 30:
        if poll_answer(0.2) is not None:
            break

def cmd_progress(args):
    title = args[0] if args else "Working"
    done = int(args[1]) if len(args) > 1 else 0
    total = int(args[2]) if len(args) > 2 else 5
    detail = args[3] if len(args) > 3 else ""
    pct = done * 100 // total if total else 0
    img, d = frame_base()
    d.text((24, 18), title, font=f_title, fill=WHITE)
    d.text((24, 120), detail[:48], font=f_body, fill=WHITE)
    d.rectangle([24, 200, W - 24, 246], fill=BLUE_DARK)
    bw = int((W - 48) * pct // 100)
    if bw > 0:
        d.rectangle([24, 200, 24 + bw, 246], fill=CYAN)
    d.text((24, 268), "%d / %d   %d%%" % (done, total, pct), font=f_title, fill=WHITE)
    show(img)

def cmd_clear(args):
    show(frame_base()[0])

if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "clear"
    args = sys.argv[2:]
    try:
        if cmd == "confirm":
            sys.exit(cmd_confirm(args))
        elif cmd == "enter":
            cmd_enter(args)
        elif cmd == "notice":
            cmd_notice(args)
        elif cmd == "result":
            cmd_result(args)
        elif cmd == "progress":
            cmd_progress(args)
        else:
            cmd_clear(args)
    except Exception:
        err("TUI ERROR in cmd=%s:\n%s" % (cmd, traceback.format_exc()))
        sys.exit(2)
