/* SPDX-License-Identifier: MIT
Copyright (c) 2026 Mr8rock (V90S adaptation author)
See LICENSE-MIT. Upstream KNULLI / slot components are NOT redistributed here.
 */
/*
 * Minimal one-shot progress bar for slot-lite-v90s.
 * Paints a single frame (both buffers identically) on /dev/fb0 and exits.
 * No loop, no page flip, no repaint -> no flicker.
 *
 * Build: zig cc -target aarch64-linux-gnu -static -O2 v90s-boot-bar.c -o boot-splash
 */
#include <fcntl.h>
#include <linux/fb.h>
#include <stdint.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>

#define W 640
#define H 480

/* fbdev rgba 8/16,8/8,8/0,8/24 -> memory bytes [B, G, R, A] */
static inline uint32_t RGB(int r, int g, int b) {
    return 0xff000000u | ((uint32_t)(r & 255) << 16) |
           ((uint32_t)(g & 255) << 8) | (uint32_t)(b & 255);
}

static void fill_rect(uint32_t *fb, int stride, int yoff,
                      int x0, int y0, int w, int h, uint32_t c) {
    for (int y = y0; y < y0 + h; y++) {
        if (y < 0 || y >= H) continue;
        uint32_t *row = fb + (y + yoff) * stride;
        for (int x = x0; x < x0 + w; x++) {
            if (x < 0 || x >= W) continue;
            row[x] = c;
        }
    }
}

int main(void) {
    int fd = open("/dev/fb0", O_RDWR);
    if (fd < 0) return 1;

    struct fb_var_screeninfo vi;
    struct fb_fix_screeninfo fi;
    if (ioctl(fd, FBIOGET_VSCREENINFO, &vi) || ioctl(fd, FBIOGET_FSCREENINFO, &fi)) {
        close(fd); return 2;
    }
    if (vi.bits_per_pixel != 32 || vi.xres < W || vi.yres < H) {
        close(fd); return 3;
    }
    size_t mapsize = fi.smem_len;
    uint8_t *mem = mmap(NULL, mapsize, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (mem == MAP_FAILED) { close(fd); return 4; }

    uint32_t *fb = (uint32_t *)mem;
    int stride = fi.line_length / 4;
    int dual = (vi.yres_virtual >= H * 2 &&
                mapsize >= (size_t)(H * 2) * fi.line_length) ? 1 : 0;

    uint32_t bg = RGB(10, 14, 12);
    uint32_t track = RGB(32, 44, 38);
    uint32_t emerald = RGB(52, 214, 132);
    uint32_t head = RGB(150, 255, 202);

    int bx = 120, by = 234, bw = 400, bh = 8;
    int fill = 280; /* 70% static progress */

    for (int pass = 0; pass < (dual ? 2 : 1); pass++) {
        int yoff = pass * H;
        fill_rect(fb, stride, yoff, 0, 0, W, H, bg);
        fill_rect(fb, stride, yoff, bx, by, bw, bh, track);
        fill_rect(fb, stride, yoff, bx, by, fill, bh, emerald);
        fill_rect(fb, stride, yoff, bx + fill - 3, by, 3, bh, head);
    }

    munmap(mem, mapsize);
    close(fd);
    return 0;
}
