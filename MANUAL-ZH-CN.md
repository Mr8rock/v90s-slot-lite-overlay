# Powkiddy V90S Slot Lite 操作手册

[English](MANUAL.md) | 简体中文

适用版本：**v0.1.3** ｜ 底座：KNULLI `20260511`（powkiddy-v90s）｜ 前端：Slot Lite R31 中文版

> 本手册只描述如何组装、使用和维护你自己的设备。项目不提供任何固件镜像、ROM、BIOS、封面或商标图形，请从各自官方渠道获取。

---

## 目录

1. [硬件与准备](#1-硬件与准备)
2. [安装步骤](#2-安装步骤)
3. [日常操作](#3-日常操作)
4. [ROM 与封面共享](#4-rom-与封面共享)
5. [声音设置（重要）](#5-声音设置重要)
6. [USB 在线调试（ADB）](#6-usb-在线调试adb)
7. [休眠、省电与假死恢复](#7-休眠省电与假死恢复)
8. [故障排查速查表](#8-故障排查速查表)
9. [升级与回退](#9-升级与回退)
10. [许可证与致谢](#10-许可证与致谢)

---

## 1. 硬件与准备

| 项目 | 说明 |
|---|---|
| 设备 | Powkiddy V90S（A133 Plus，640×480，4:3，翻盖，无摇杆） |
| 硬件限制 | **无合盖 Hall 传感器**、**无 3.5mm 耳机孔**、无内置 WiFi |
| TF 卡 | **单卡模式**：只用 TF1 一张卡，同时装 KNULLI 系统、Slot Lite、ROM 与封面；**不需要 TF2 / 第二张卡**。建议 16 GB 以上（官方镜像最小 8 GB） |
| 底座固件 | [KNULLI `20260511`](https://github.com/knulli-cfw/knulli-linux/releases/tag/20260511) → `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` |
| 前端 | Slot Lite R31 中文版源码与编译产物（基于 [slot-cfw/slot](https://github.com/slot-cfw/slot)，GPL-3.0-or-later） |
| 本项目 | [v90s-slot-lite-overlay](https://github.com/Mr8rock/v90s-slot-lite-overlay) 的 v0.1.1+ 增量补丁包 |
| 工具 | Rufus / balenaEtcher（写卡）、`zig`（交叉编译进度条）、ADB（可选调试） |

**USB 口分工（与直觉相反）**：

- **DC 口**：Device 模式，连电脑跑 ADB，**同时供电输入**；调试必须插这个口。
- **OTG 口**：Host 模式，接 USB 无线网卡 / U 盘，**不对外供电**；插电脑会报 `VID_0000&PID_0001` 端口重置失败（Code 43）。

---

## 2. 安装步骤

### 2.1 刷官方底座

1. 用 Rufus / balenaEtcher 把 `knulli-a133-powkiddy-v90s-scarab-20260511.img.gz` 写入 TF1 卡（无需预先格式化）。
2. 插卡开机，等 KNULLI / EmulationStation 初始化完成一次，关机。

### 2.2 准备 Slot Lite R31

1. 从上游获取 Slot Lite R31 中文版源码与构建产物，按上游说明编译 `slot` 二进制（aarch64 静态链接）。
2. 应用本项目的键码补丁（仅修改键码，保留上游默认行为）：
   ```sh
   git apply patches/v90s-keymap-src.patch
   git apply patches/v90s-keymap-test.patch
   ```
3. 将产物放到卡的 `userdata/slot/`：`System/slot`、`System/bezels/`、`Games/{GBA,GBC,GB,FC,SFC}/`、`Labels/{GBA,GBC,GB,FC,SFC}/`、`Config/`。

### 2.3 应用增量补丁包

卡插读卡器，Windows 下：

```sh
unzip v90s-slot-lite-overlay-v0.1.1.zip
cd overlay
# 假设 G: 是 boot 分区，H: 是 userdata 分区
./install-overlay.sh /g /h
```

或在 Linux / WSL 下传入实际挂载点。也可以使用 `scripts/build-card.sh` 一步完成。

### 2.4 编译单次进度条（可选）

```sh
zig cc -target aarch64-linux-gnu -static -O2 \
    docs/v90s-boot-bar.c -o <userdata>/slot/System/boot-splash
chmod 755 <userdata>/slot/System/boot-splash
```

这是只画一帧后即退出的静态进度条，不循环、不页翻转，避免进入 slot 时闪屏。若不需要，删掉 `boot-splash` 即可。

### 2.5 配置 knulli.conf 与启动目标

在 `userdata/system/knulli.conf` 中加入或确认：

```ini
system.usbmode=adb
audio.volume=100
audio.volume.boost=100
audio.headphone=7
global.bootgame.path=/userdata/system/slot-bootgame.sh
global.bootgame.cmd=bash /userdata/system/slot-bootgame.sh
```

在 `userdata/system/boot-target.conf` 设置默认启动目标：

```ini
boot_target=slot
```

改为 `boot_target=knulli` 则下次开机进萤火虫 ES。

### 2.6 生成 ES 游戏列表

插回卡开机进入 ES，通过 ADB 或本地终端执行：

```sh
python3 /userdata/system/gen_gamelists.py
python3 /userdata/system/patch_es_paths.py
```

这是把 ES 的 `nes`/`snes` 路径指向 `/userdata/slot/Games/FC|SFC` 的最小两行改动，并为 5 个平台生成 `gamelist.xml`。

---

## 3. 日常操作

| 场景 | 操作 |
|---|---|
| 开机进 slot | `boot_target=slot`，或 ES Ports →「进入 slot Lite 中文」 |
| 开机进 ES | `boot_target=knulli`，或 ES Ports →「开机默认进萤火虫 ES」 |
| 从 slot 返回 ES | 主菜单 →「退出到萤火虫 ES」（在「关于」下方） |
| 切换货架 | 在 slot 货架页按 `L1` / `R1`（上一 / 下一平台）；`L2` 收藏列表、`R2` 最近游玩 |
| 调音量 | 硬件音量 ± 键，或 ES 菜单 SYSTEM VOLUME；两者已统一 |
| 休眠 / 唤醒 | 短按电源键（slot 内快速 doze，黑屏有淡光）；再短按唤醒 |
| 长按电源键 | 1 秒打开电源菜单（重启 / 关机） |
| 合盖 | **无传感器，不会自动休眠**；需手动按电源键 |

注意：菜单里的「合盖自动关机（3 分钟）」因无传感器是空设置，建议设为关闭。

---

## 4. ROM 与封面共享

Slot 与 ES 共用同一份 ROM，不复制两份：

```
/userdata/slot/
├── Games/
│   ├── GBA/<游戏名>.gba
│   ├── GBC/<游戏名>.gbc
│   ├── GB/<游戏名>.gb
│   ├── FC/<游戏名>.zip          # 内含 .nes
│   ├── SFC/<游戏名>.zip         # 内含 .sfc
│   └── <平台>/media/<游戏名>/boxfront.png   # ES 盒装封面
├── Labels/
│   ├── <平台>/<游戏名>.png      # slot 卡带贴纸
│   └── cart_shell.txt           # 单卡外壳颜色/材质（可选）
└── Config/
    ├── bootlogo.bmp             # 必须与 /boot/bootlogo.bmp 逐字节一致！
    └── slot.state
```

**关键规则**：

- 同一游戏在 `Games/<平台>/` 与 `Labels/<平台>/` 的**主文件名必须完全一致**（含中文与空格）。
- 修改 `/boot/bootlogo.bmp` 时必须同步覆盖 `/userdata/slot/Config/bootlogo.bmp`，否则 slot 会重写 `/boot` 导致花屏。
- ES 的 `gba`/`gbc`/`gb`/`nes`/`snes` 已指向上述目录；新增游戏后重新运行 `gen_gamelists.py`。
- 单卡外壳颜色/透明度：`Labels/cart_shell.txt` 每行 `游戏名 = auto|notched|rounded RRGGBB solid|clear|glitter`，其中 `clear` 为透明壳；可视化编辑可用官方 Cart Studio（https://studio.slot-cfw.fyi ，外部网站）。
- 在线贴纸素材库：`https://art.slot-cfw.fyi/index.json`（按 ROM CRC32 匹配），Slot 的「卡带标签下载」优先用它，未命中才回退 libretro 盒装图。

---

## 5. 声音设置（重要）

**这是 V90S 最容易踩的坑，务必遵守：**

- 这颗 codec 的 ALSA `digital volume` **必须保持 `0`**。写任何非 0 值都会导致 DAC 完全静音（实测 0→有声、63→静音、0→恢复）。
- 保持 KNULLI 官方原版音频栈，**不要**修改 `/usr/bin/knulli-audio`、`/usr/bin/volume-button`、WirePlumber 配置，也不要创建音量同步守护或 `S28v90saudio`。
- 唯一需要设置的是 `knulli.conf`：
  - `audio.volume=100`（控制 PipeWire 软混音，0–100）
  - `audio.headphone=7`（V90S 无耳机孔，此控件实际是内置喇叭电平，0–7）
- 判断无声的方法：在 ES 下执行 `paplay /usr/share/sounds/stereo-test.wav`；若听不到且 `digital volume` 为 0，先检查喇叭与硬件，不要尝试调高 `digital volume`。

---

## 6. USB 在线调试（ADB）

1. 确认 `knulli.conf` 有 `system.usbmode=adb`。
2. 用 USB 线连接电脑 **DC 口**（不是 OTG 口）。
3. 电脑端：`adb devices` 应出现 `0123456789 device`；`adb shell` 以 root 进入。
4. 常用命令：

```sh
adb devices
adb shell "cat /proc/uptime; grep ' /boot ' /proc/mounts"
adb shell "md5sum /boot/bootlogo.bmp /userdata/slot/Config/bootlogo.bmp"
adb shell "tail -20 /userdata/slot/Logs/slot-v90s.log"
adb shell "tail -20 /userdata/system/logs/slot-watchdog.log"
adb shell "amixer -c 0 sget 'digital volume'"
adb shell "XDG_RUNTIME_DIR=/var/run pactl list sinks-raw | head -1"
adb reboot
```

- 若出现 `VID_0000&PID_0001 端口重置失败`：长按电源键 10–15 秒硬复位，再重新插紧 DC 口或换 USB 口/线。
- 屏幕抓帧仅供参考（slot 用 EGL 双缓冲，`cat /dev/fb0` 可能抓到撕裂帧）；判断花屏以 `/boot` 挂载状态与双 logo MD5 为准。

---

## 7. 休眠、省电与假死恢复

- **无合盖传感器**：合盖不会休眠，必须用电源键短按进入 doze（快速黑屏，最低背光 8/255 留淡光）。
- slot 运行时 `S50triggerhappy` 与 `S96idlewatcher-daemon` 均停止，退出时自动恢复；避免 KNULLI 5 分钟调暗 / 15 分钟系统挂起打断 slot。
- 过载或长时间运行偶发假死时，v2 看门狗自动处理：
  - 黑屏（背光 ≤20）超过 **200 秒** → 判定卡在 doze，杀 slot 自动重启；
  - 出现按键输入后持续 FUSE IO 阻塞超过 **60 秒** → 判定亮屏假死，杀 slot 自动重启；
  - 记录位于 `/userdata/system/logs/slot-watchdog.log` 与 `slot-health.log`。
- 若整机级死机（连 ADB reboot 都无响应、USB 重置失败），长按电源键 10–15 秒硬复位。

---

## 8. 故障排查速查表

| 症状 | 检查 / 处理 |
|---|---|
| 开机 logo 花屏 | `grep ' /boot ' /proc/mounts` 应为 `ro`；`md5sum` 两处 `bootlogo.bmp` 必须一致；确认 `/boot/boot-custom.sh` 存在且含 S65values4boot bind mount |
| 进入 slot 时狂闪 | 确认 `slot-bootgame.sh` 含 `kill -STOP $ES_PIDS`；确认 `boot-splash` 是单次静态版（不循环） |
| 按 Menu / 按键错位 | 确认 `SLOT_KEYMAP=v90s` 与 `patches/v90s-keymap-src.patch` 已应用；查看 `Logs/input-trace.log` |
| 中文 ROM 名不显示 | 应使用 Slot Lite R31 中文版（内嵌 CJK 字体），不是原版 slot |
| 整机无声 | `digital volume` 必须为 0；`audio.volume=100`、`audio.headphone=7`；`paplay` 测试；不要改官方音频栈 |
| ES 进 slot 闪退 | `userdata/roms/ports/slot-manual.sh` 应调用 `bash /userdata/system/slot-bootgame.sh manual` |
| ES 里 GBA/FC/SFC 封面不显示 | 运行 `gen_gamelists.py`；检查 `Games/<平台>/media/<游戏名>/boxfront.png` 与 `gamelist.xml` 的 `<image>` |
| 假死唤不醒 | 看门狗最多 200 秒自动恢复；整机死机则长按电源键硬复位 |
| ADB 连不上 | 必须插 DC 口；检查 `system.usbmode=adb`；硬复位后重插 |

---

## 9. 升级与回退

- **升级 overlay**：下载新版本增量补丁包，解压后运行 `./install-overlay.sh <boot> <userdata>`；覆盖前建议备份 `userdata/system/` 与 `/boot/boot-custom.sh`。
- **回退到官方稳定态**：运行仓库 `tools/rollback-stable.bat`（Windows 读卡器），或手动恢复 `boot-custom.sh` 为 `scripts/boot-custom.sh` 的仅防花屏版本，并删除 `userdata/system/slot-health.sh`、`slot-watchdog.sh`、`slot-bootgame.sh` 外的自研音频残留。
- **升级 KNULLI 底座**：先备份 `/boot/bootlogo.bmp`、`/boot/boot-custom.sh` 与 `userdata/system/knulli.conf`，刷新官方镜像后重新应用本项目补丁包。

---

## 10. 许可证与致谢

本仓库采用双许可：仓库整体与 `patches/` 为 **GPL-3.0-or-later**（遵守上游 `slot-cfw/slot`）；自研脚本、C 源码、配置模板与文档为 **MIT**（逐文件 `SPDX-License-Identifier: MIT`）。

详细上游署名、版本引用与不分发清单见 `ATTRIBUTION-ZH-CN.md`、`COPYING-POLICY-ZH-CN.md`。

"slot" 名称遵循上游 fork 命名政策：仅支持 Game Boy 系列、与已发布版本功能对等（硬件限制除外）、明确标注非官方且不与上游有关联。
