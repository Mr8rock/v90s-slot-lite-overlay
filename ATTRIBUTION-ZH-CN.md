# 署名与上游引用（v0.1）

[简体中文](ATTRIBUTION-ZH-CN.md) | English

本项目是板级适配，不是独立原创作品。以下上游项目与作者应予署名。
**本仓库不重新分发任何上游二进制、字体、美术、ROM 或 logo。**

## 上游组件

| 项目 | 作者 / 维护者 | 来源 | 引用版本 | 许可证 |
|---|---|---|---|---|
| KNULLI | KNULLI CFW 团队 | https://github.com/knulli-cfw/knulli-linux | `20260511`（`knulli-a133-powkiddy-v90s-scarab-20260511.img.gz`） | GPL-3.0-or-later（含第三方组件，见上游） |
| slot | Brandon T. Kowalski | https://github.com/slot-cfw/slot | `v1.16.2`（上游最新）；适配基线为 Slot Lite R31 | GPL-3.0-or-later |
| Slot Lite R31 中文版 | B 站 `仲冬临沧November`（[BV1hNCtzREEL](https://www.bilibili.com/video/BV1hNCtzREEL)）（中文 UI、CJK 字体、FC/SFC、LinkSave） | `源码.zip` 与 `Slot-Lite-4x3-640x480.zip`，2026-12-11 | R31（Slot 1.9.0-R31） | GPL-3.0-or-later + 上游字体许可 |
| mGBA | endrift | https://github.com/mgba-emu/mgba | 由上游 slot 内置 | MIT |
| gpSP | Exophase / 上游 slot 集成 | — | 由上游 slot 内置 | GPL-2.0-or-later |
| Gambatte | Gambatte 贡献者 | — | 由上游 slot 内置 | GPL-2.0-or-later |
| libretro / RetroArch | Libretro 团队 | https://github.com/libretro | 仅在线引用缩略图/元数据 | GPL-2.0-or-later |
| Cart Studio / 素材库 | slot-cfw | https://studio.slot-cfw.fyi 、https://art.slot-cfw.fyi | 仅在线查询，不分发 | 上游条款 |
| 中文字体 | 各字体原作者 | 随 Slot Lite R31 分发 | 见上游 `licenses/` | 见上游字体许可 |

## 授权声明

**2026-12-27**，B 站 UP 主 `仲冬临沧November`（[BV1hNCtzREEL](https://www.bilibili.com/video/BV1hNCtzREEL)）授权 **Mr8rock** 发布与再分发 Slot Lite R31 中文版源码及其 V90S 派生适配，条件为保留署名。完整源码仓库：https://github.com/Mr8rock/v90s-slot-lite-full （GPL-3.0-or-later）。

## 适配作者

- V90S 键码适配、开机 logo 防损坏、ES/ROM 共享、启动器、看门狗、文档与测试脚本：**Mr8rock**

## 商标声明

Powkiddy、KNULLI、slot、Nintendo、Game Boy、Game Boy Color、Game Boy Advance、
Anbernic 及全部游戏名称均为各自权利人的商标或注册商标。本仓库不含任何商标图形或版权封面。

## DTB 事实引用

`docs/HARDWARE-V90S-ZH-CN.md` 与 `patches/` 中的 V90S 键码来自
`knulli-cfw/knulli-linux` 的
`board/allwinner/a133/powkiddy-v90s/partitions/boot_package.fex` 中
`/adc_joystick` 节点 `linux,code` 的公开事实观测，未复制上游源代码。
