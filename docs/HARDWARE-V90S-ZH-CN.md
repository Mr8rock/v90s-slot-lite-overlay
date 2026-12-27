# Powkiddy V90S 硬件能力与按键映射（权威依据）

本文件记录 V90S 的硬件事实与 KNULLI 键码定义，作为本项目所有适配层的唯一依据。
**不要凭单侧 trace 或局部设备 bitmask 推断硬件能力。**

## 整机规格

| 项目 | 参数 |
|---|---|
| SoC | Allwinner A133 Plus，Cortex-A53 四核 1.8–2.0 GHz |
| GPU | PowerVR GE8300（非 Mali） |
| RAM | 1 GB DDR3 |
| 屏幕 | 3.5" IPS，640×480，4:3，60 Hz |
| 形态 | 翻盖（clamshell），双铰链 |
| 存储 | 双 TF 卡（TF1 系统 / TF2 游戏） |
| 按键 | 十字键、4 面键（A/B/X/Y）、L1/R1/L2/R2 并排肩键、Select、Start、Menu(Mode)、电源、音量 ±、Reset |
| 无 | 摇杆、L3/R3、蓝牙、内置 WiFi（需 USB dongle）、3.5mm 耳机孔 |
| 其它 | 转子震动、AXP2202 PMIC（**无合盖 Hall 传感器**，见下文） |

## 权威键码来源

`knulli-cfw/knulli-linux` 仓库：

```
board/allwinner/a133/powkiddy-v90s/partitions/boot_package.fex
```

文件大小 4,702,208 字节，内含 5 个 DTB。偏移 `0xaa000` 的 DTB 对应 V90S，
其中 `/adc_joystick` 节点：

- `compatible = "adc-joypad"`
- `joypad-name = "adc_gamepad"`
- `joypad-vendor = 0x133`（A133）
- `rumble_used = "enable"`
- `poll-interval = 10`

逐键 `linux,code` 定义（`/adc_joystick/button@N`）：

| 节点 | label | `linux,code` | Linux 标准键名 | slot Btn |
|---|---|---|---|---|
| button@0 | Button A | 0x130 | BTN_SOUTH | A |
| button@1 | Button B | 0x131 | BTN_EAST | B |
| button@2 | Button X | 0x133 | BTN_NORTH | X |
| button@3 | Button Y | 0x134 | BTN_WEST | Y |
| button@8 | Upper Left Button | 0x136 | BTN_TL | L1 |
| button@9 | Upper Right Button | 0x137 | BTN_TR | R1 |
| button@10 | Lower Left Button | 0x138 | BTN_TL2 | L2 |
| button@11 | Lower Right Button | 0x139 | BTN_TR2 | R2 |
| button@12 | Select Button | 0x13a | BTN_SELECT | Select |
| button@13 | Start Button | 0x13b | BTN_START | Start |
| button@17 | Mode | 0x13c | BTN_MODE | Menu |

方向键为 `EV_ABS`：`ABS_HAT0X = 0x10`、`ABS_HAT0Y = 0x11`。

注意：DTB 中**不存在** `0x132` 和 `0x135` 对应的按键节点。

## 与 RG SP / H700 BaseOS 的差异

上游 slot（`evdev.rs::baseos_code_to_btn`）使用 H700 BaseOS 的紧凑自定义编码：

| code | BaseOS (RG SP) | V90S DTB (KNULLI) | 是否一致 |
|---|---|---|---|
| 0x130 | A | A | ✅ |
| 0x131 | B | B | ✅ |
| 0x132 | Y | （无按键） | ❌ |
| 0x133 | X | X | ✅ |
| 0x134 | L1 | Y | ❌ |
| 0x135 | R1 | （无按键） | ❌ |
| 0x136 | Select | L1 | ❌ |
| 0x137 | Start | R1 | ❌ |
| 0x138 | Menu | L2 | ❌ |
| 0x139 | （无按键） | R2 | ❌ |
| 0x13a | L2 | Select | ❌ |
| 0x13b | R2 | Start | ❌ |
| 0x13c | （无按键） | Menu | ❌ |

**仅 A/B/X 三个键巧合一致，其余 8 个物理键全部错位。**
这就是"配置没改，但进入 slot 后按键行为与 KNULLI 完全不一致"的根因。

## 验证记录

真机 `SLOT_TRACE_INPUT=1` 采集的 84 KB `input-trace.log` 中，event4 (`adc_gamepad`)
恰好只出现上述 11 个 `0x130–0x13c` code，且 `0x139`/`0x13c` 被上游标为 `unmapped`，
`0x138` 被上游标为 `Menu`（实为 L2）——与 DTB 完全吻合。

## USB 双口分工（实测，反直觉）

V90S 顶部两个 USB-C 口各管一个 USB 角色，物理丝印与角色相反：

| 口 | 控制器 | 角色 | 用途 | 供电 |
|---|---|---|---|---|
| DC 口 | `5100000.udc-controller`（DTS `usbc0@0`, `usb_port_type=0`, `usb_detect_type=1`, `usb_det_vbus_gpio=axp_ctrl`） | Device | 连电脑跑 ADB | 供电输入 |
| OTG 口 | `5200000.ehci1-controller` + `5200000.ohci1-controller`（DTS `usbc1@0`） | Host | 接 USB 网卡 / U 盘 | 不输出 VBUS |

因此：
- 调试/ADB 必须插 **DC 口**。插 OTG 口只会得到 `VID_0000&PID_0001` 端口重置失败（Code 43），
  因为它是 Host 口、不扮演 Device，PC 收不到 USB 描述符。
- OTG 口用于接 USB 外设（无线网卡等），但**不对外供电**，所接设备需自供电。
- dmesg 佐证：`ehci0`/`ohci0` 为 `Not init`，仅 `ehci1`（bus 1）与 `ohci1`（bus 2）初始化成功。
- ADB 枚举：`USB\VID_1D6B&PID_0104`（`sun50iw10`），root 权限。
  开启方式：`/userdata/system/knulli.conf` 设 `system.usbmode=adb`（KNULLI `S28usbmode`）。

## 音频体系：必须保持 KNULLI 官方原版（ADB 在线实测定论）

**硬件事实**：V90S **没有 3.5mm 耳机孔**；`/sys/class/extcon/extcon0/state` 恒定 `HEADPHONE=0`。ALSA 里的 `Headphone` 控件实际是**内置喇叭电平**（0–7，7 = 0 dB），`HpSpeaker` 是喇叭功放开关，`LINEOUT` 不接负载。

**决定性发现**：这颗 `sunxi-internal-codec` 的 `digital volume` 控件（0–63）行为异常——**写任何非 0 值都会让 DAC 输出完全静音**，只有官方默认值 `0`（标称 -74.24 dB）才是正常出声状态。开机日志有 `[1.856449] sunxi-internal-codec codec: dac digital volume get failed` 佐证寄存器读取异常。

三段编码实测（关掉 ES BGM 后，仅改 `digital volume`，其余不动）：

| 段 | `digital volume` | 计划「哔」声 | 实听 |
|---|---|---|---|
| 1 | `0`（官方） | 1 | ✅ 1 声 |
| 2 | `63` | 2 | ❌ 0 声 |
| 3 | `0`（恢复） | 3 | ✅ 3 声 |

合计 4 声，复现两次一致，元凶锁定。

**官方原版音频栈完全是好的**（`boot-custom.sh` 只保留防花屏 bind mount 时验证）：

- `digital volume=0`、`LINEOUT volume=0`、`Headphone=7`（来自 `knulli.conf audio.headphone=7`）、`pactl=100%`（来自 `audio.volume=100`）；
- `pactl set-sink-volume` 可写，官方音量键 `100 → 95 → 100` 正常，ES 菜单与 slot 游戏均有声；
- 之前误以为「pactl 锁 0 / 音量键无效」，真正原因是 `knulli.conf audio.volume=0` 让开机 `S27audioconfig` 把 sink 设成了 0%，把 `audio.volume` 设 100 即可，与 WirePlumber `audio.position` 无关。

**禁止事项（曾经踩过的坑，切勿再做）**：

- 不要设 `digital volume` 非 0（会静音），不要创建 `S28v90saudio` 或常驻音量同步守护去改它；
- 不要 patch `/usr/bin/knulli-audio`、不要覆盖 `/usr/bin/volume-button`；
- 不要往 `/etc/wireplumber/wireplumber.conf.d/51-builtinspeaker.conf` 补 `audio.position`；
- 不要开 `LINEOUT volume`。
- 唯一需要配置的只有 `knulli.conf` 的 `audio.volume`（0–100，默认 100）与 `audio.headphone=7`。

`/boot/boot-custom.sh` 最终基线见 `slot-share/boot-custom-official.sh`（仅防花屏），一键回退脚本见 `D:/V90S/rollback-stable.bat`。

## 合盖 / 休眠 / 省电策略（ADB 在线核实）

**硬件事实**：`/proc/bus/input/devices` 只有 `sunxi-keyboard`、`axp2202-pek`、`sunxi-gpadc0`、`audiocodec sunxi Audio Jack`、`adc_gamepad`，**没有任何 `EV_SW` / `SW_LID` 设备**。V90S 没有合盖传感器，因此：

- KNULLI `system.lid=suspend` 是死设置；
- slot `QuickRow::LidOff`（「合盖自动关机」，`slot.state` 中 `lid_minutes=3` / `lid_off_min=3`）依赖 `evdev.rs` 的 `EV_SW SW_LID => Btn::Lid`，也永远不会触发。建议在菜单里把它设为「关闭」以免误导。

**两套休眠机制的冲突**：

| 系统 | 机制 | 参数 |
|---|---|---|
| KNULLI（ES 下） | `/usr/bin/idlewatcher` + hooks | `idle=300s` → `batterysaver.mode=dim`（调暗+静音）；`extended=900s` → `batterysaver.extendedmode=suspend`（`knulli-suspend`） |
| slot | `slot_power::Power` | 电源键短按 `PowerTap => doze()`（快速黑屏休眠），`on_doze_timeout()` 超时自动关机；无传感器时 `Action::LidClose` 不会触发 |

此前 `idlewatcher` 在 slot 运行时**并未停止**，会在 slot 中 5 分钟调暗、15 分钟调用系统级 `knulli-suspend`，绕过 slot 的存档刷新与 doze 流程，唤醒后可能状态不一致。

**修复**：`slot-bootgame.sh` 与停 `S50triggerhappy` 一并停 `/etc/init.d/S96idlewatcher-daemon`，退出 slot 时在 `cleanup()` 中恢复。slot 运行期间由 slot 独占电源管理，ES 下仍由 idlewatcher 负责省电。

**V90S 推荐省电用法**：闲置时按电源键短进入 slot doze（黑屏休眠，比系统级 suspend 快），doze 超时自动关机；合盖本身不会触发休眠属硬件限制，需手动按键。

## 卡带外观调整快捷键核实

Slot 自带外观项在 **主菜单 → 通用设置**：`Theme`（主题）、`Wallpaper`（壁纸）、`WallpaperTint`（壁纸暗化，4 档 Off/Low/Medium/High，控制界面暗化/透明度），均未屏蔽。

默认按键绑定（`slot-store/src/bindings.rs`）中**没有** L1/L2 直接调卡带外观的快捷键：

- 货架页：`L1`=上一游戏列表、`R1`=下一游戏列表、`Y`=收藏；`L2`=收藏列表、`R2`=最近游玩；
- 游戏内：`Select+L1`=读档、`Select+L2/R2`=上一/下一调色板、`Select+Y`=色彩校正、`Select+A/B`=下一/上一着色器。

`SLOT_KEYMAP=v90s` 的 L1/L2/R1/R2 映射与 V90S DTB 完全一致（`0x136/0x137/0x138/0x139`），真机 trace 无错位，没有占用或屏蔽任何 Slot 自带功能。如需一键调「壁纸暗化」，可在 `Config/shortcuts.txt` 自定义组合键。

**单卡外壳颜色/透明度**：Slot 原生版提供的「按键触发单卡外观可视化调整」在 Slot Lite 中文改版中已移除；单卡定制改由 `Labels/cart_shell.txt` 配置，格式为 `ROM 名 = auto|notched|rounded RRGGBB solid|clear|glitter`，其中 `clear` 为透明壳（80% 透明度显示内部电路板）。可视化编辑由官方配套网页 Cart Studio（https://studio.slot-cfw.fyi ，本仓库不打包）完成。
