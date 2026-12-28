# 更新记录

## v0.1.6 (2026-12-28)

- 修复 `Boot into Slot Lite / KNULLI ES by Default` 报错：旧脚本把变量写成 `$CFG=/userdata/system/boot-target.conf`（多了 `$`），导致 `$CFG` 为空、写入空路径失败。现两个入口统一调用 `v90s-set-boot-target.sh`（直接写 + 原子写兜底 + 回读校验 + 失败诊断）。
- 修复 MENU 键只能用一次：防抖锁移到 ES 待机判断之后并降为 2 秒；新增 `v90s-ensure-triggers.sh` 给 `multimedia_keys.conf` 与 `multimedia_keys_disabled.conf` 都补 `BTN_MODE` 绑定；退出 Slot 时重挂 `thd`。
- 补充说明**单卡模式**：全部内容在 TF1 一张 TF 卡上，无需第二张卡；更正硬件文档与手册中「双 TF / TF2」的旧表述。
- 其余辅助脚本统一 LF。

## v0.1.5 (2026-12-28)

本版为整机实测后的适配脚本集中更新版，覆盖启动、ES 路径、Ports 交互、按键、音量/时区与自带内容清理。中英文两版运行包完全一致。

### 启动与防花屏
- `boot-custom.sh` 由 CRLF 转 LF，修复 `#!/bin/sh\r` 导致 `S65values4boot` bind mount 失效进而写坏 `/boot/bootlogo.bmp` 的问题；所有脚本统一 LF 并在部署时固化规范化。
- 新增 `fix-boot.sh`：设备端 `fsck.fat` 修复 + 从 `bootlogo.baseos.bmp` 恢复官方原版 logo + 三处 logo MD5 对齐。
- `boot-custom.sh` 增加 triggerhappy 绑定持久化（MENU 键与 TUI 辅助键），重启不丢。

### ES 路径与 gamelist
- 新增 `v90s-es-paths.py`：通过 `/userdata/system/configs/emulationstation/es_systems.cfg` 用户覆盖文件持久化 5 系统路径，支持 `slot` / `es` 双向切换并重建 gamelist（1453 游戏 / 1453 封面，封面取自 `Labels/<平台>/<游戏名>.png`）。
- `gen_gamelists.py` 改用 Labels 绝对路径 + 原子写；`patch_es_paths.py` 修正全部 5 个系统（此前只改了 nes/snes）。

### Ports 蓝白 TUI
- 新增 `v90s-fbui.py`：`mmap` 直写 `/dev/fb0` 双缓冲，蓝白确认/进度/结果/进入提示；因 ES 独占 evdev，改为菜单选择即确认，不读按键，零卡死。
- 新增 5 个 Ports 入口脚本与英文说明：Launch Slot Lite / Boot into Slot Lite by Default / Boot into KNULLI ES by Default / Refresh Gamelists / Restore ES ROM Paths。
- 保留 `v90s-tui.sh`、`v90s-tui-a.sh`、`v90s-tui-b.sh`、`v90s-tui-answer.sh` 与 triggerhappy 桥接脚本。

### MENU 键、音量与时区
- 新增 `v90s-menu-key.sh`：`BTN_MODE` 仅在 ES 待机菜单一键进 Slot，检测 ES 冻结态与模拟器进程，游戏运行时静默退出，5 秒防抖。
- 新增 `v90s-sync-volume.sh`：以 `knulli.conf` 的 `audio.volume` 为真源，先解除 PipeWire sink 挂起（`SUSPENDED` 时 `set-sink-volume` 静默失败），再同步 `audio.volume` 与 `pactl`；`slot-bootgame.sh` 在进入与退出 Slot 时分别同步。
- `apply-config.ps1` 将 `system.timezone=Asia/Shanghai` 写入 `knulli.conf`，与 Slot 时区统一。

### 内容清理与恢复
- 新增 `v90s-clean-roms.sh`：白名单全保留 `emulators/`、`tools/`、`ports/`、`_info.txt`、`.keep`、许可证；仅清除自带测试样本 ROM 与素材。
- 恢复 `emulators/` 原始 `gamelist.xml` 与 4 张图标（来源 `/usr/share/knulli/datainit/roms/emulators/`）。

## v0.1.4 (2026-12-27)

- 所有脚本、C 源码、许可证与致谢文档的适配署名统一为 **Mr8rock**。
- 在 `ATTRIBUTION.md` / `ATTRIBUTION-ZH-CN.md` 记录 B 站作者 `仲冬临沧November` 于 **2026-12-27** 给予的再分发授权。
- 关联完整源码仓库 `Mr8rock/v90s-slot-lite-full`。

## v0.1.3 (2026-12-27)

- 更正 Slot Lite R31 上游署名：B 站 UP 主 `仲冬临沧November`，补充原视频 `BV1hNCtzREEL` 引用，明确源码包与 4:3 运行包文件名（2026-12-11）。

## v0.1.2 (2026-12-27)

- 新增中英双语操作手册（`MANUAL-ZH-CN.md` / `MANUAL.md`）：安装、日常操作、ROM 与封面共享、音频规则、ADB 调试、休眠与假死恢复、故障排查与回退。
- 增量补丁包纳入两本手册，并在中英 README 中添加入口链接。

## v0.1.1 (2026-12-27)

- 新增 `scripts/make-overlay-zip.py`（MIT），用于从本仓库生成合规的增量补丁包。
- 在 GitHub v0.1.1 Release 附带 `v90s-slot-lite-overlay-v0.1.1.zip`：仅含自研脚本、补丁、配置模板、C 源码与中英文档，不含固件、二进制、字体、ROM、封面或 logo。
- 中英 README 补充增量补丁包安装说明。

## v0.1 (2026-12-27)

面向 Powkiddy V90S 的首个公开适配层版本。

### 新增
- `patches/v90s-keymap-src.patch` 与 `patches/v90s-keymap-test.patch`：依据 KNULLI 官方 V90S DTB 的运行时 `SLOT_KEYMAP=v90s` 键码映射，含回归测试，保留上游 BaseOS 默认行为。
- `scripts/boot-custom.sh`：用 `/dev/null` bind mount 屏蔽 `/etc/init.d/S65values4boot`，防止关机改写 FAT32 导致开机 logo 花屏；不含任何音频补丁。
- `scripts/slot-bootgame.sh`：启动器，含 ES 冻结、停止 `triggerhappy`/`idlewatcher`、`boot_target.conf` 与异常退出自动重启。
- `scripts/slot-health.sh` 与 `scripts/slot-watchdog.sh`：假死诊断与 v2 看门狗（黑屏 doze >200 秒；亮屏 FUSE 阻塞 >60 秒）。
- `src/v90s-boot-bar.c`：单次静态进度条（MIT）。
- `scripts/gen_gamelists.py` 与 `scripts/patch_es_paths.py`：ES/ROM 共享配置。
- `scripts/build-card.sh`：本地组装辅助脚本（不下载、不打包任何第三方二进制）。
- 中英双语文档、上游署名与双许可证说明。

### 说明与已知限制
- V90S 无合盖传感器、无 3.5mm 耳机孔；合盖策略均为空设置。
- 这颗 codec 的 ALSA `digital volume` **必须保持 0**；非 0 会导致 DAC 静音。保持 KNULLI 原版音频栈，仅配置 `knulli.conf` 的 `audio.volume` 与 `audio.headphone`。
- DC 口偶发 USB 枚举失败，需长按电源键硬复位。
- 本仓库不含任何上游固件、二进制、字体、美术、ROM 或 logo。
