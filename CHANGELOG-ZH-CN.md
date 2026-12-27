# 更新记录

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
