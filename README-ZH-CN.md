# V90S Slot Lite 适配层 — v0.1

English | [简体中文](README-ZH-CN.md) ｜ [操作手册 / User Manual](MANUAL-ZH-CN.md)

以 **KNULLI 官方 V90S 固件**为底座、运行 **Slot Lite R31 中文前端**的 Powkiddy V90S 板级适配层。

> **本仓库不包含任何固件镜像、预编译二进制、字体、ROM、BIOS、封面图或商标 logo。**
> 这里只有自研脚本、补丁、配置模板与文档；上游组件请自行从官方渠道获取。

## 项目背景

我是开源掌机爱好者，有一台 Anbernic RG SP，装了 slot 之后很喜欢它简洁、专注 Game Boy 系列的前端风格。后来我入手了一台二手的 Powkiddy V90S —— 这台机器在国内用户不多，固件选择有限。KNULLI（萤火虫）在 V90S 上运行稳定，但缺少 slot 那种「开机即货架」的干脆体验；而 slot 原生基于 BaseOS，并不支持 V90S。

我先用原版 slot 尝试与 KNULLI 结合，中文化遇到障碍，随后发现了 B 站 UP 主 `仲冬临沧November` 的 **Slot Lite** 中文版。它保留了 slot 的简洁风格，补齐了中文、FC/SFC、存档同步等功能，作者也很乐意分享源码。2026-12-27 作者授权我发布与再分发其源码，于是我在 Slot Lite 的基础上完成了 V90S 板级适配。

适配过程并不轻松：V90S 有不少先天硬件限制（无合盖传感器、无 3.5mm 耳机孔、ADC 按键键码与 BaseOS 不同等），反复试错后才稳定下来。最终目标是：用 slot 的风格玩 GBA / GBC / GB / FC / SFC，同时能随时回到 KNULLI 玩其他平台；五个平台的 ROM 在两个系统间只存一份、共享读取，并由脚本自动生成 ES 的 `gamelist.xml`。这些细节调试了大约两天，仍可能有未发现的问题。

我准备了中文版和英文版两个可直接部署的包。听说 V90S 在中国以外的销量更大，也希望全世界的朋友试用后多提意见和建议，一起把这个适配打磨好。

## 分层结构

| 层 | 来源 | 职责 |
|---|---|---|
| 底座 | [KNULLI `20260511`](https://github.com/knulli-cfw/knulli-linux/releases/tag/20260511) — `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` | A133 Plus 内核、显示、电源、声卡、USB gadget、EmulationStation |
| 前端 | Slot Lite R31 中文版（基于 [slot-cfw/slot](https://github.com/slot-cfw/slot)，GPL-3.0-or-later） | GBA / GBC / GB 专用中文货架前端 |
| 本仓库 | v0.1 适配层 | V90S 键码补丁、开机 logo 防损坏、ES/ROM 共享、启动器、看门狗、文档 |

## 适配内容

- **V90S 键码（`SLOT_KEYMAP=v90s`）**：按 KNULLI V90S DTB `/adc_joystick` 的 11 个 Linux 标准键码映射，上游 BaseOS 默认行为保持不变。见 `patches/v90s-keymap-src.patch` 与 `patches/v90s-keymap-test.patch`。
- **开机 logo 防损坏**：`scripts/boot-custom.sh` 用 `/dev/null` bind mount 屏蔽 `/etc/init.d/S65values4boot`，避免关机时 remount `/boot` 写 FAT32 导致花屏。
- **ROM 与封面共享**：ES 的 `gba`/`gbc`/`gb`/`nes`/`snes` 指向 `/userdata/slot/Games/{GBA,GBC,GB,FC,SFC}`；slot 用 `Labels/<PLATFORM>/<stem>.png`，ES 用 `Games/<PLATFORM>/media/<stem>/boxfront.png`。`scripts/gen_gamelists.py` 与 `scripts/patch_es_paths.py` 生成 gamelist 和 ES 路径修改。
- **干净启动器**：`scripts/slot-bootgame.sh` 停止 KNULLI `triggerhappy` 与 `idlewatcher`，slot 占用 `/dev/fb0` 期间冻结 ES 渲染（`SIGSTOP`/`SIGCONT`），支持 `boot_target.conf`（`slot`/`knulli`），异常退出自动重启。
- **单次静态进度条**：`src/v90s-boot-bar.c` 只写一帧 framebuffer 后退出，不循环、不页翻转，避免与 EGL 争抢导致狂闪。
- **假死看门狗 v2**：`scripts/slot-watchdog.sh` + `scripts/slot-health.sh` 同时覆盖黑屏 doze 卡死（>200 秒）与亮屏 FUSE 阻塞（有输入后 >60 秒）。
- **Ports 菜单**：`slot-manual.sh` 调用 `bash /userdata/system/slot-bootgame.sh manual`。

## 重要硬件与音频结论

- **V90S 没有合盖（Hall）传感器，也没有 3.5mm 耳机孔。** 两套系统的合盖策略均为空设置；ALSA 中的 `Headphone` 控件实际是内置喇叭电平。
- **切勿把 ALSA `digital volume` 设为非 0。** 这颗 codec 上任何非 0 值都会导致 DAC 静音（实测见 `docs/HARDWARE-V90S-ZH-CN.md`）。保持 KNULLI 原版音频栈，只配置 `knulli.conf` 的 `audio.volume`（0–100）与 `audio.headphone=7`。
- **调试口是 DC 口，不是 OTG 口。** DC = Device/ADB + 供电输入；OTG = Host、不输出 VBUS。在 `knulli.conf` 设置 `system.usbmode=adb` 开启。

完整实测记录见 `docs/HARDWARE-V90S-ZH-CN.md`（中文）与 `docs/HARDWARE-V90S-EN.md`（英文）。

## 增量补丁包（v0.1.3）

**v0.1.3 GitHub Release** 附带一个合规的增量补丁包 `v90s-slot-lite-overlay-v0.1.3.zip`，只含本项目自研或修改的文件：boot-custom.sh、启动器、健康记录器与看门狗、ES 共享脚本、Ports 入口、键码补丁、配置模板、单次进度条 C 源码与中英文档/操作手册。**不含**任何固件镜像、二进制、字体、ROM、封面或 logo。

把它覆盖到已刷好官方 KNULLI 镜像的 TF 卡上：

```sh
unzip v90s-slot-lite-overlay-v0.1.3.zip
cd overlay
./install-overlay.sh /boot挂载点 /userdata挂载点
```

也可用 `python3 scripts/make-overlay-zip.py` 自行重新生成补丁包。

## 快速开始

1. 将官方 `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` 写入 TF1 卡（最小 8 GB，建议 16 GB+），开机初始化一次。
2. 从上游源码构建 Slot Lite R31，应用 `patches/v90s-keymap-src.patch` 与 `patches/v90s-keymap-test.patch`，将产物 `slot` 及其 `System/`、`Games/`、`Labels/`、`Config/` 目录放到 `/userdata/slot/`。
3. 部署本仓库脚本：
   - `scripts/boot-custom.sh` → `/boot/boot-custom.sh`（chmod 755）
   - `scripts/slot-bootgame.sh` → `/userdata/system/slot-bootgame.sh`（chmod 755）
   - `scripts/slot-health.sh`、`scripts/slot-watchdog.sh` → `/userdata/system/`
   - 在设备上运行 `scripts/gen_gamelists.py` 与 `scripts/patch_es_paths.py`
4. 编译单次进度条：`zig cc -target aarch64-linux-gnu -static -O2 src/v90s-boot-bar.c -o /userdata/slot/System/boot-splash`（或使用 `scripts/build-card.sh`）。
5. 设置 `/userdata/system/knulli.conf`：
   ```
   system.usbmode=adb
   audio.volume=100
   audio.headphone=7
   global.bootgame.path=/userdata/system/slot-bootgame.sh
   global.bootgame.cmd=bash /userdata/system/slot-bootgame.sh
   ```
6. 设置 `/userdata/system/boot-target.conf` 为 `boot_target=slot` 或 `boot_target=knulli`。
7. 重启。ES Ports 中的 `boot-to-slot.sh` / `boot-to-knulli.sh` 由官方镜像提供；`slot-manual.sh` 需指向 `bash /userdata/system/slot-bootgame.sh manual`。

## 目录结构

```
LICENSE-GPL-3.0     GPL-3.0-or-later（仓库基线 / 上游派生部分）
LICENSE-MIT         MIT（仅自研适配脚本与文档）
COPYING-POLICY.*    许可证边界说明
ATTRIBUTION.*       上游署名、来源与版本引用
README*.md          本说明（中 / 英）
CHANGELOG*.md       版本记录（中 / 英）
patches/            针对 Slot Lite R31 源码的 GPL-3.0-or-later 补丁
scripts/            MIT 自研适配脚本
src/                MIT 自研 C 源码（单次进度条）
config/             MIT 配置模板
docs/               MIT 硬件与调试记录
```

## 署名

- V90S 适配、脚本与文档：**Mr8rock**（https://github.com/Mr8rock）
- Slot Lite R31 中文版：B 站 `仲冬临沧November`（[BV1hNCtzREEL](https://www.bilibili.com/video/BV1hNCtzREEL)），于 **2026-12-27** 授权再分发
- 完整源码仓库：https://github.com/Mr8rock/v90s-slot-lite-full

## 许可证

采用双许可：

- **GPL-3.0-or-later**：适用于仓库整体与 `patches/`（源自 `slot-cfw/slot`，GPL-3.0-or-later，依 GPLv3 第 5 条）。
- **MIT**：适用于为 V90S 适配原创的脚本、C 源码、配置模板与文档（每个文件均标注 `SPDX-License-Identifier: MIT`）。

KNULLI、slot / Slot Lite、mGBA、gpSP、Gambatte、libretro 及各字体作者保留各自作品的完整权利。本仓库不重新分发任何上游二进制、字体、美术、ROM 或 logo。详见 `ATTRIBUTION-ZH-CN.md` 与 `COPYING-POLICY-ZH-CN.md`。

"slot" 名称遵循上游 fork 命名政策：仅支持 Game Boy 系列、与已发布版本功能对等（硬件限制除外）、明确标注非官方且不与上游有关联。
