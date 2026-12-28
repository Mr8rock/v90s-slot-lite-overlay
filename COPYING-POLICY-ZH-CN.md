# 许可证边界（v0.1）

English | [简体中文](COPYING-POLICY-ZH-CN.md)

本仓库采用**双许可边界**，同时尊重作者对自研部分使用 MIT 的意愿与上游 GPLv3 的法定义务。

## GPL-3.0-or-later（`LICENSE-GPL-3.0`）

适用于：

- 与上游派生内容合并后的仓库整体；
- `patches/` 下的全部内容——对 `slot-cfw/slot` / Slot Lite R31 源码的修改
  (`crates/slot/src/input/evdev.rs`、`crates/slot/tests/evdev.rs`)，
  依 GPLv3 第 5 条属于 GPL-3.0-or-later 派生作品。

GPLv3 派生作品不能改授 MIT，因此本仓库整体不标注为 MIT。

## MIT（`LICENSE-MIT`）

仅适用于为 V90S 适配原创、且逐一标注 `SPDX-License-Identifier: MIT` 的文件：

- `scripts/boot-custom.sh`
- `scripts/slot-bootgame.sh`
- `scripts/slot-health.sh`
- `scripts/slot-watchdog.sh`
- `scripts/gen_gamelists.py`
- `scripts/patch_es_paths.py`
- `scripts/build-card.sh`
- `scripts/make-overlay-zip.py`
- `src/v90s-boot-bar.c`
- `config/*`、`docs/*`、`tools/*`、`README*.md`、`MANUAL*.md`、`CHANGELOG*.md`、`ATTRIBUTION*.md`

MIT 代码可合法并入 GPLv3 工程，因此下游用户可自由将这些文件与上游 GPL 项目组合。

## 明确不分发的内容

为避免版权与商标侵权，本仓库刻意排除：

- KNULLI `.img.gz` / `.img` 固件镜像及解包出的 rootfs/boot 文件
- Slot Lite / slot 预编译二进制、CJK 字体、SVG/PNG 美术资源
- 自定义开机 logo（含 KNULLI + slot 合成图）
- 一切 ROM、BIOS、即时存档、金手指、封面、卡带贴纸与抓取缩略图
- 修改过的上游二进制（如 patch 过的 `progressbar` 可执行文件）

使用者需从各自官方渠道获取上述内容，并按 `README-ZH-CN.md` 与
`scripts/build-card.sh` 在本地自行组装。
