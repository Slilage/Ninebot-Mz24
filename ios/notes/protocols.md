# MZMIX2024 协议移植规格（Android → iOS）

> 来源：Android 版源码 下
> `LightingProtocol.java`、`ThrottleLightingProtocol.java`、`PBreathProtocol.java`、
> `PBreathFirmware.java`、`MzMixPowerPanelFirmware.java`、`PowerDiagnosticProtocol.java`、
> `PowerPeakProtocol.java`、`DisplayCapProtocol.java`、`NinebotTea.java`、`TftWifiOtaClient.java`。
> 下文行号均为对应文件内的行号；引用调用方（`VehicleBleClient.java` / `VehicleHandshakeActivity.java`）时单独标注。
> 本文档只描述上述源码的既有行为，不做推测性扩展；凡源码未定义者明确写「未定义」。

## 0. 通用约定

### 0.1 BLE 明文内层帧（F0–F5、F7 共用）

所有 DIS 自定义协议都是同一骨架的**明文内层帧**，发送前再经 Encryption2 加密后走 BLE
（调用方 `VehicleBleClient.java:1649-1658` 的 `sendEncryptedRequest` 对明文帧调用
`encryption.encryptFrame(requestCounter, plain)`；各协议的请求均经此路径发出，见
`VehicleBleClient.java:288,321,385,432-433,474-479,518-524,593`）。
移植时这些协议类只负责拼/解明文帧，Encryption2 层另行移植。

请求帧（App → DIS 仪表板，board `0x01`）：

| 偏移 | 长度 | 字段 | 值 |
|---|---|---|---|
| 0 | 1 | 帧头 0 | `0x5A` |
| 1 | 1 | 帧头 1 | `0xA5` |
| 2 | 1 | payload 长度 | 仅 payload 字节数，不含 7 字节头 |
| 3 | 1 | 源 ID | `0x3E`（BT/App） |
| 4 | 1 | 目标 ID | `0x01`（DIS board） |
| 5 | 1 | 命令字 | `0x70`（写/读合一，靠 payload 长度区分，见各节） |
| 6 | 1 | 索引 index | `0xF0`–`0xF5`、`0xF7`（`0xF6` 在所分析源码中未定义） |
| 7… | n | payload | 见各节 |

应答帧（DIS → App）：源/目标互换、命令字变 `0x71`，其余同构：

| 偏移 | 字段 | 值 |
|---|---|---|
| 0–1 | 帧头 | `5A A5` |
| 2 | payload 长度 | — |
| 3 | 源 ID | `0x01`（DIS） |
| 4 | 目标 ID | `0x3E`（BT/App） |
| 5 | 命令字 | `0x71`（ACK） |
| 6 | 索引 | 与请求相同 |
| 7… | payload | 见各节 |

依据：`LightingProtocol.java:5-10,211-222`、`PBreathProtocol.java:5-10,69-80`、
`ThrottleLightingProtocol.java:159-172`（该文件把常量硬编码在 `frame()`/`validHeader()` 里，
值与上表一致）、`PowerPeakProtocol.java:87-91`、`DisplayCapProtocol.java:17-28`、
`PowerDiagnosticProtocol.java:35-44`。

要点：

- **没有帧校验和**。完整性只靠帧头、长度、源/目标、命令字、索引，以及 payload 内的
  版本字节和尾标记 `0xA5`（个别协议例外，见 F7）做语义校验。移植时不要自加 CRC。
- 「读」请求 = payload 长度 0；「写」请求 = 带完整 payload；「复位/清零」请求 =
  与写等长但全零的 payload（F0/F1/F2）或定长全零（F5 清峰值 8 字节）。固件靠长度+内容区分。
- 多字节整数一律**小端**（u16/i16/u32 LE），各节注明有无符号。
- RGB 通道均为单字节 0–255，顺序 R、G、B；构造时越界抛 `IllegalArgumentException`
  （如 `LightingProtocol.java:242-246`），iOS 侧应做等价的参数校验。
- 索引分配总表：

| 索引 | 协议 | 功能 |
|---|---|---|
| `0xF0` | PBreathProtocol | P 档呼吸灯单色（旧版） |
| `0xF1` | LightingProtocol v4 | P 档灯 + 行车灯独立灯效 |
| `0xF2` | ThrottleLightingProtocol v1 | 油门触发灯效设置/校准存储 |
| `0xF3` | ThrottleLightingProtocol v1 | 油门原始通道读数 |
| `0xF4` | PowerDiagnosticProtocol v1 | 功率诊断快照（只读） |
| `0xF5` | PowerPeakProtocol v3 | 功率峰值学习 + 功率触发行车灯规则 |
| `0xF7` | DisplayCapProtocol v2 | 仪表 25 km/h 显示上限修复开关 |

### 0.2 灯效模式枚举（F1、F5 共用）

`LightingProtocol.java:14-21,206-209`；`PowerPeakProtocol.java:7-11` 直接复用同一组值：

| 值 | 常量 | 中文名 |
|---|---|---|
| 0 | `SOLID` | 常亮 |
| 1 | `STROBE` | 爆闪 |
| 2 | `BREATHING` | 呼吸 |
| 3 | `ALTERNATING` | 双色交替 |
| 4 | `RAINBOW` | 彩虹 |

爆闪频率 `strobeHz` 范围 1–10 Hz，默认 4 Hz（`LightingProtocol.java:19-21`）。

**模式打包字节**（F1、F5 共用，`LightingProtocol.java:187-199`）：

```
packed = mode | ((strobeHz - 1) << 3)
bit7   : 必须为 0
bit6-3 : strobeHz - 1（0–9 有效，即 1–10 Hz）
bit2-0 : mode（0–4 有效）
unpackMode(packed)     = packed & 7
unpackStrobeHz(packed) = ((packed >> 3) & 15) + 1
isPackedModeValid      = bit7==0 && mode<=4 && strobeHz<=10
```

注意：无论当前模式是否为爆闪，频率都照样打包/校验，移植时不要省略。

---

## 1. LightingProtocol（F1，灯效 v4）

文件注释：DIS v601 的 P 档灯与行车灯独立设置（`LightingProtocol.java:3`）。
常量：`BOARD_ID=0x01, BT_ID=0x3E, COMMAND=0x70, ACK_COMMAND=0x71, INDEX=0xF1,
MARKER=0xA5, VERSION=4`（`LightingProtocol.java:5-11`）。

### 1.1 数据模型

- 区域 `zone`：`PARKING=0`（P 档灯）、`RUNNING=1`（行车灯）（`LightingProtocol.java:12-13,201-204`）。
- `State`：`zone, mode, red, green, blue, secondRed, secondGreen, secondBlue, strobeHz`
  （`LightingProtocol.java:26-67`）。第二色供双色交替用；简写构造时第二色=第一色、频率=4 Hz
  （`LightingProtocol.java:37-45`）。
- `Settings` 必须同时含一个 PARKING 和一个 RUNNING 的 State，写请求总是两区一起下发
  （`LightingProtocol.java:103-137`）。改单区时调用方先读回两区、替换一区再整体写
  （`VehicleBleClient.java:518-525`）。
- 默认值（`LightingProtocol.java:85-90`）：
  - P 档灯：呼吸，色1 `(255,105,180)` 粉，色2 `(0,215,255)` 青，4 Hz；
  - 行车灯：常亮，色1 `(135,206,250)` 天蓝，色2 `(255,79,216)` 品红，4 Hz。
- 交替第二色建议值：P 档 `0xFF00D7FF`、行车 `0xFFFF4FD8`；若与第一色相同则取第一色按位取反
  （`LightingProtocol.java:92-101`）。

### 1.2 请求

写请求 `setRequest`（`LightingProtocol.java:139-151`），payload 16 字节、整帧 23 字节：

| 偏移 | 字段 |
|---|---|
| 7 | `VERSION=4` |
| 8 | P 档 packedMode（模式+频率打包，见 0.2） |
| 9–11 | P 档 R、G、B |
| 12–14 | P 档第二色 R、G、B |
| 15 | 行车 packedMode |
| 16–18 | 行车 R、G、B |
| 19–21 | 行车第二色 R、G、B |
| 22 | `MARKER=0xA5` |

读请求 `readRequest`：payload 长度 0，整帧 7 字节 `5A A5 00 3E 01 70 F1`
（`LightingProtocol.java:153-155`）。

复位请求 `resetRequest`：payload 16 字节全 `0x00`（注意尾字节也不是 `0xA5`），整帧 23 字节
（`LightingProtocol.java:157-159`）。注：调用方 UI 的「恢复默认」实际走的是
`setLighting(defaultState(zone))` 而非此复位帧（`VehicleBleClient.java:252-254`），
移植时保留函数但注意这一区别。

### 1.3 应答解析

`isReply` 校验（`LightingProtocol.java:161-170`）：整帧长 23、`5A A5`、长度字节 16、
源 `0x01`、目标 `0x3E`、命令 `0x71`、索引 `0xF1`、偏移 7 版本=4、偏移 8 与 15 均为合法
packedMode、偏移 22 = `0xA5`。RGB 任意值均接受。

`readSettings`（`LightingProtocol.java:172-185`）：按 1.2 的偏移表逆解析，
P 档取偏移 8–14、行车取偏移 15–21，模式/频率由 packedMode 拆出。校验失败抛异常。

---

## 2. ThrottleLightingProtocol（F2 设置 + F3 原始输入，v1）

文件注释：DIS F2 校准存储与 F3 油门原始通道（`ThrottleLightingProtocol.java:3`）。
常量：`SETTINGS_INDEX=0xF2, INPUTS_INDEX=0xF3, VERSION=1, MARKER=0xA5`
（`ThrottleLightingProtocol.java:5-8`）。帧头/命令字硬编码在 `frame()`/`validHeader()`
（`ThrottleLightingProtocol.java:159-172`），与 0.1 一致。

### 2.1 油门来源枚举

`ThrottleLightingProtocol.java:9-11,106-121`：

| 值 | 常量 | 含义（源码文案） | 原始值范围 |
|---|---|---|---|
| 0 | `MCU_HANDLE` | 候选 A · `mcu_handle` | 0–255 |
| 1 | `LOCAL_HANDLE_AD` | 候选 B · `handle_ad_raw_val` | 0–65535 |
| 2 | `VCU_CAN_HANDLE_AD` | 候选 C · `vcu_can_handle_ad_value` | 0–65535 |

另有 VCU 5V 参考原始值（F3 的第 4 通道），仅供显示、不能选作来源
（`ThrottleLightingProtocol.java:83,115-121`）。

### 2.2 F2 设置

`Settings` 字段：`enabled, thresholdPercent(0–100), source(0–2), red, green, blue,
releasedRaw（松油门端点）, fullThrottleRaw（全油门端点）`
（`ThrottleLightingProtocol.java:15-51`）。约束：

- 端点范围随来源：来源 0 时 0–255，来源 1/2 时 0–65535；
- `enabled=true` 时两端点必须不相等（即已完成校准），否则构造抛异常；
- `calibrated()` = 两端点不相等（`ThrottleLightingProtocol.java:54`）；
- 换来源、改任一端点都会强制 `enabled=false`（`withSource/withReleased/withFullThrottle`，
  `ThrottleLightingProtocol.java:63-71`）；改颜色保留 enabled（`withColor`，72-75 行）。
- 默认值：`enabled=false, threshold=50%, source=0, RGB=(255,105,180), 端点=(0,0)`
  （`ThrottleLightingProtocol.java:124`）。调用方「重置」= 写默认值，而非全零复位帧
  （`VehicleBleClient.java:336-338`）。

写请求 `setRequest`（`ThrottleLightingProtocol.java:127-134`），payload 12 字节、整帧 19 字节：

| 偏移 | 字段 |
|---|---|
| 7 | `VERSION=1` |
| 8 | enabled：1/0 |
| 9 | thresholdPercent |
| 10 | source |
| 11–13 | R、G、B |
| 14–15 | releasedRaw，u16 LE |
| 16–17 | fullThrottleRaw，u16 LE |
| 18 | `MARKER=0xA5` |

读请求：payload 0，`5A A5 00 3E 01 70 F2`（`ThrottleLightingProtocol.java:125`）。
复位请求：payload 12 字节全零（`ThrottleLightingProtocol.java:126`）。

应答校验 `isSettingsReply`（`ThrottleLightingProtocol.java:137-143`）：整帧 19 字节、
长度字节 12、版本=1、偏移 8 ≤1、偏移 9 ≤100、偏移 10 ≤2、偏移 18=`0xA5`；
来源=0 时两端点 u16 均须 ≤255；enabled 时两端点不相等。
`readSettings` 按上表逆解析（`ThrottleLightingProtocol.java:144-149`）。

### 2.3 F3 原始输入（只读）

读请求：payload 0，`5A A5 00 3E 01 70 F3`（`ThrottleLightingProtocol.java:135`）。无写请求。

应答整帧 17 字节、payload 10 字节（`ThrottleLightingProtocol.java:150-157`）：

| 偏移 | 字段 |
|---|---|
| 7 | `VERSION=1` |
| 8 | validMask（低 4 位有效，>15 判无效） |
| 9 | mcuHandle（u8） |
| 10–11 | localHandleAd，u16 LE |
| 12–13 | vcuCanHandleAd，u16 LE |
| 14–15 | vcu5vAd，u16 LE |
| 16 | `MARKER=0xA5` |

validMask 位定义：bit0=mcuHandle 有效、bit1=localHandleAd 有效、bit2=vcuCanHandleAd 有效、
bit3=vcu5vAd 有效；`validFor(source)` = `validMask & (1<<source)`，与来源枚举值对齐
（`ThrottleLightingProtocol.java:78-105`）。注意源码文案明确：有效仅指读取结构，不含更新时间
（`ThrottleLightingProtocol.java:120`）——移植 UI 时不要把 valid 当作数据新鲜度。

---

## 3. PBreathProtocol（F0，P 档呼吸灯单色，旧版）

文件注释：DIS P 档呼吸灯颜色命令的线格式（`PBreathProtocol.java:3`）。
常量：`BOARD_ID=0x01, BT_ID=0x3E, COMMAND=0x70, ACK_COMMAND=0x71, INDEX=0xF0, MARKER=0xA5`，
默认色 `FF 69 B4` = (255,105,180) 粉（`PBreathProtocol.java:5-13`）。无版本字节。

请求（`PBreathProtocol.java:18-36,69-80`）：

- 写 `setRequest(r,g,b)`：payload 4 字节 `[R, G, B, 0xA5]`，整帧 11 字节
  `5A A5 04 3E 01 70 F0 R G B A5`；
- 复位 `resetRequest`：payload `[0,0,0,0]`（尾标记也清零，与写请求区分），调用方预期复位后
  回读到默认色 (255,105,180)（`VehicleBleClient.java:555-559`）；
- 读 `readRequest`：payload 0，`5A A5 00 3E 01 70 F0`。

应答校验 `isReply`（`PBreathProtocol.java:38-49`）：整帧 11 字节、长度字节 4、源 `0x01`、
目标 `0x3E`、命令 `0x71`、索引 `0xF0`、偏移 10=`0xA5`。
`readColor` 取偏移 7/8/9 为 R/G/B（`PBreathProtocol.java:51-60`）；
`replyMatches` 另比对颜色是否与下发值一致（`PBreathProtocol.java:62-67`）。

与 F1 的关系：F0 是单色旧接口，F1 是双区多模式新接口；当前配套 DIS 固件 v13 同时承载
两者（见第 8 节），App 现行 UI 走 F1（`VehicleHandshakeActivity.java:413-416,2288-2304`），
F0 的读写函数仍保留在 `VehicleBleClient.java:544-559`。

---

## 4. PowerDiagnosticProtocol（F4，功率诊断快照，只读）

文件注释：只读 F4 功率快照；有效性不代表 ECU 缓存新鲜度（`PowerDiagnosticProtocol.java:3`）。
常量：`INDEX=0xF4`，状态位 `NORMALIZED_VALID=1, RAW_VALID=2, DIVISOR_VALID=4`
（`PowerDiagnosticProtocol.java:5-8`）。版本字节在帧内硬编码为 1（无 VERSION 常量）。

读请求：`5A A5 00 3E 01 70 F4`（`PowerDiagnosticProtocol.java:35-37`）。无写请求。

应答整帧 20 字节、payload 13 字节（`PowerDiagnosticProtocol.java:39-57`）：

| 偏移 | 字段 | 类型 |
|---|---|---|
| 7 | 版本，固定 1 | u8 |
| 8 | status 标志位（仅低 3 位，`flags & ~7` 非零判无效） | u8 |
| 9–10 | normalized（归一化功率） | i16 LE |
| 11–12 | raw（原始功率） | i16 LE |
| 13–14 | divisor（除数） | i16 LE |
| 15–18 | tick（固件计数） | u32 LE |
| 19 | 尾标记 `0xA5` | u8 |

额外一致性校验（`PowerDiagnosticProtocol.java:45-49`）：若 `NORMALIZED_VALID` 置位，
则 `RAW_VALID` 与 `DIVISOR_VALID` 必须同时置位且 `divisor > 0`，否则整帧判无效。
`Sample` 的三个 `*Valid()`/`*Text()` 按标志位决定显示数值或「无效」
（`PowerDiagnosticProtocol.java:12-33`）。源码未给出 normalized 的物理单位/换算公式，
移植时只能按原始整数显示，不要自行换算成瓦特。

---

## 5. PowerPeakProtocol（F5，功率峰值 + 功率触发灯效，v3）

文件注释：F5 为开机以来（boot-local）的正向 raw 峰值，及其独立的行车灯规则
（`PowerPeakProtocol.java:3`）。常量：`INDEX=0xF5, VERSION=3`，模式枚举复用 0.2，
标志位 `RAW_VALID=1, PEAK_VALID=2, THRESHOLD_MET=4, SAMPLED=8`
（`PowerPeakProtocol.java:5-12`）。

### 5.1 设置

`Settings`：`enabled, thresholdPercent(0–100), mode, R/G/B, 第二色 R/G/B, strobeHz(1–10)`
（`PowerPeakProtocol.java:16-48`）。简写构造默认模式=爆闪、第二色=第一色、4 Hz（20-29 行）。
默认值：`enabled=false, threshold=50%, mode=STROBE, 色1=(255,105,180), 色2=(0,215,255), 4 Hz`
（`PowerPeakProtocol.java:76`）；交替第二色建议 `0xFF00D7FF`（77 行）。

### 5.2 请求

帧头同 0.1（`PowerPeakProtocol.java:87-91`），三种请求靠 payload 长度区分：

- 读 `readRequest`：payload 0，`5A A5 00 3E 01 70 F5`（78 行）；
- 清峰值 `clearPeakRequest`：payload 8 字节全零，整帧 15 字节（79 行）；
- 写 `setRequest`（`PowerPeakProtocol.java:80-86`）：payload 11 字节、整帧 18 字节：

| 偏移 | 字段 |
|---|---|
| 7 | `VERSION=3` |
| 8 | enabled：1/0 |
| 9 | thresholdPercent |
| 10 | packedMode（见 0.2） |
| 11–13 | R、G、B |
| 14–16 | 第二色 R、G、B |
| 17 | `0xA5` |

### 5.3 应答解析（设置 + 快照合一）

整帧 28 字节、payload 21 字节（`PowerPeakProtocol.java:93-117`）：

| 偏移 | 字段 | 类型 |
|---|---|---|
| 7 | 版本=3 | u8 |
| 8 | enabled（≤1） | u8 |
| 9 | thresholdPercent（≤100） | u8 |
| 10 | packedMode（须合法） | u8 |
| 11–13 | R、G、B | u8×3 |
| 14–16 | 第二色 R、G、B | u8×3 |
| 17 | flags（仅低 4 位） | u8 |
| 18–19 | raw 当前原始功率 | i16 LE |
| 20–21 | peak 峰值 | u16 LE（且须 ≤32767） |
| 22 | percent（≤100） | u8 |
| 23–26 | tick | u32 LE |
| 27 | 尾标记 `0xA5` | u8 |

严格一致性校验（`PowerPeakProtocol.java:99-107`），任一不满足整帧判无效，移植时须逐条复刻：

1. `PEAK_VALID` 置位 ⟺ `peak > 0`，且 `peak ≤ 32767`；
2. `SAMPLED` 未置位时，flags/raw/peak/percent/tick 必须全为 0；
3. `RAW_VALID` 未置位时 raw 必须为 0；
4. `RAW_VALID` 置位时 `raw ≤ peak`；
5. `percent` 必须恰等于 `raw>0 && peak>0 && RAW_VALID ? raw*100/peak（整数截断） : 0`；
6. `THRESHOLD_MET` 置位 ⟺ `enabled && RAW_VALID && raw>0 && peak>0 &&
   raw*100 > thresholdPercent*peak`（严格大于，恰达阈值不算触发）。

`Snapshot` 派生：`percentValid() = RAW_VALID && PEAK_VALID && raw>=0`；
文案：raw 无效显示「不可用」、peak 无效显示「尚未学到正值」、percent 无效显示「—」
（`PowerPeakProtocol.java:59-74`）。

---

## 6. DisplayCapProtocol（F7，仪表显示修复，v2）

文件注释：F7 v2，启用显示修复即移除 25 km/h 数字上限（`DisplayCapProtocol.java:3`）。
常量：`INDEX=0xF7, VERSION=2, LIMIT_KMH=25`（`DisplayCapProtocol.java:5-7`）。

请求（`DisplayCapProtocol.java:11-28`）：

- 读 `readRequest`：payload 0，`5A A5 00 3E 01 70 F7`；
- 写 `setRequest(enabled)`：payload 3 字节 `[2, enabled?1:0, 0xA5]`，整帧 10 字节。

应答整帧 10 字节、payload 3 字节（`DisplayCapProtocol.java:30-42`）：

| 偏移 | 字段 |
|---|---|
| 7 | 版本=2 |
| 8 | enabled（≤1），1=修复已启用（无 25 上限） |
| 9 | **固定 25（`LIMIT_KMH`），不是 `0xA5` 尾标记** —— 与其他协议不同，勿写错 |

`readEnabled` 校验通过后返回偏移 8 是否为 1。无单独复位帧，关闭即 `setRequest(false)`。

---

## 7. NinebotTea（固件 TEA 加解密）

经典 TEA 变体，用于固件镜像的加密封装（`blueEncrypt` 文件）。注意：在当前 Android 工程中
**没有任何调用方**（全工程搜索仅类定义本身，`NinebotTea.java:7`），OTA 发送的是 asset 原始
加密字节（见 8.2）；此实现是为离线解包/打包固件准备的工具代码。iOS 移植时若只做 OTA
透传可不移植；若需校验/生成固件包则须逐字节复刻。

参数（`NinebotTea.java:8-15`）：

- 128 位固定密钥（字节序即数组顺序）：`FE 80 1C B2 D1 EF 41 A6 A4 17 31 F5 A0 68 24 F0`；
  拆为 4 个 u32 小端字 `k[0..3]`（`NinebotTea.java:99-105`）；
- `DELTA = 0x9E3779B9`，`ROUNDS = 32`（每块 32 轮，即标准 TEA 的 64 次 Feistel 更新）；
- 块大小 8 字节，字序小端（`NinebotTea.java:122-133`）；
- 所有加减法均为 32 位无符号回绕（Java `int` 溢出语义），移位为逻辑右移 `>>>`。

模式（`NinebotTea.java:17-42`）：类 CBC 的链式异或——每块明文先与**上一块密文**异或
（首块与全零 IV 异或）再做 TEA 加密；解密逆序（`NinebotTea.java:44-76`，sum 初值
`DELTA*ROUNDS`，每轮先更新 z 再更新 y、sum 递减）。

TEA 轮函数（加密，`NinebotTea.java:30-35`）：

```
sum = 0
repeat 32:
    sum += 0x9E3779B9
    y += ((z << 4) + k[0]) ^ (z + sum) ^ ((z >> 5) + k[1])
    z += ((y << 4) + k[2]) ^ (y + sum) ^ ((y >> 5) + k[3])
```

**密钥滚动**（`NinebotTea.java:23-27,52-56,107-120`）：每处理满 1024 字节（128 块），
在下一块开始前更新一次密钥：对每个密钥字 `k[i]` 的第 j 个字节（小端字节序），
`byte = (byte + i*4 + j) & 0xFF`。即第 n 次更新后，位置 p（0–15）的密钥字节为
`(初始字节 + n*p) & 0xFF`。加解密两侧规则相同。

**填充与校验和**（`NinebotTea.java:78-97`）：

- 加密前：明文先补零到 4 字节对齐；若对齐后长度恰为 8 的倍数，再多补 4 字节零；
  然后追加 4 字节小端校验和。最终长度必为 8 的倍数，且比明文至少多 4 字节；
- 校验和算法：把（补零后的）数据按 u32 小端字求和（32 位回绕），将和的高低 16 位互换，
  再按位取反：`checksum = ~(((sum >>> 16) & 0xFFFF) | ((sum & 0xFFFF) << 16))`；
- 解密要求输入非空且长度为 8 的倍数，否则抛异常；解密后校验末尾 4 字节校验和，
  不符抛 `"Ninebot TEA checksum mismatch"`；返回值去掉末尾 4 字节校验和——
  注意**不去除补零填充**，返回长度 = 密文长度 − 4，可能比原始明文长 0–7 字节
  （`NinebotTea.java:70-75`）。这正是第 8 节 TFT v17 `SIZE=1796400` 与
  `PLAIN_SIZE=1796396` 恰差 4 的原因。

用途小结：`blueEncrypt` 固件包 = TEA 加密后的镜像，车机端自行解密刷写；App 侧不需要
（也不应该）在 OTA 前解密。

---

## 8. 固件文件与功能对应关系

### 8.1 身份常量类

`PBreathFirmware`（`PBreathFirmware.java:3-7`，注释「内嵌 DIS v13 固件的精确身份」）：

| 字段 | 值 |
|---|---|
| ASSET | `DIS_v601_v4_Lighting_BLE_v13_SingleColorFix_blueEncrypt.bin` |
| SHA256 | `58ff2b11bd4efca6be15529f1f828cbf10e952f47a1343f65156444c5ab32dbb` |
| SIZE | 392968 |

`MzMixPowerPanelFirmware`（`MzMixPowerPanelFirmware.java:3-12`，注释「MZMIX2024 TFT v341
电压、电流、功率面板包」）：

| 字段 | 值 |
|---|---|
| ASSET | `TFT_Z019CYX25E8C8297_v341_power_panel_v17_blueEncrypt.bin` |
| SHA256（加密包） | `5d0d1864988425474c3e712601915f7e7b07e0c43cdfce8267c58a31862a8310` |
| PLAIN_SHA256（TEA 解密后） | `acd6cd037105637813da265bb7758cce4a4d38ca035280ce882a6b2faab1a3c3` |
| SIZE | 1796400 |
| PLAIN_SIZE | 1796396 |

### 8.2 assets 目录全表

`app/src/main/assets/` 实际只有 8 个文件（大小/SHA-256 已与磁盘文件核对一致）：

| 文件 | 大小 | SHA-256 | 功能 / 引用情况 |
|---|---|---|---|
| `DIS_v601_v4_Lighting_BLE_v13_SingleColorFix_blueEncrypt.bin` | 392968 | `58ff2b11…ab32dbb` | **当前配套 DIS 灯效固件 v13**。经 `PBreathFirmware` 引用（`VehicleHandshakeActivity.java:2179-2182`），对话框文案「写入灯效固件 v13 / P 档、行车灯与功率触发灯效，支持 1–10 Hz 爆闪」（`VehicleHandshakeActivity.java:2162-2186`）。F0–F5、F7 协议均由此固件承载。仅适用于 MZMIX2024 / DIS v601 |
| `TFT_Z019CYX25E8C8297_v341_power_panel_v17_blueEncrypt.bin` | 1796400 | `5d0d1864…a8310` | **TFT 电压·电流·功率面板 v17**。经 `MzMixPowerPanelFirmware` 引用（`VehicleHandshakeActivity.java:2608-2610`），只写 TFT、不改 DIS，可选 Wi-Fi（第 9 节）或蓝牙 OTA。对话框自述「已通过模拟显示和通信测试，实车通信与电流精度尚未验证」（`VehicleHandshakeActivity.java:2591-2600`） |
| `DIS_WMDLB25FKA0960_v601_blueEncrypt.bin` | 385024 | `7b1fe3e9…e6f5` | MZMIX2024 DIS v601 **原厂固件**（恢复用）。常量 `DIS_STOCK_ASSET`（`VehicleHandshakeActivity.java:66-74`），车型匹配时作为 stock 选择（1013 行） |
| `DIS_WMDLB25FKA0960_v601_speed.bin` | 385024 | `896707ac…9973` | MZMIX2024 DIS v601 **速度版**固件。常量 `DIS_SPEED_ASSET`（`VehicleHandshakeActivity.java:70-74`），作为 speed 选择（1087 行）。注意文件名无 `blueEncrypt` 后缀，但大小与原厂加密包相同、同样按加密包透传 |
| `TFT_Z019CYX25E8C8297_v341_blueEncrypt.bin` | 1791280 | `6610f143…83bfa` | MZMIX2024 TFT v341 **原厂固件**。常量 `TFT_STOCK_ASSET`（`VehicleHandshakeActivity.java:130-134`），作为 TFT stock 选择（1243 行） |
| `DIS_v601_v4_Lighting_BLE_v8_Alternating_blueEncrypt.bin` | 392968 | `ccf928b2…c5d7` | 灯效固件旧迭代 v8（双色交替）。**源码中无任何引用**，疑为被 v13 取代的中间版本，移植时不应打包 |
| `DIS_v601_v4_Lighting_BLE_v9_Rainbow_blueEncrypt.bin` | 392968 | `d5684929…8796` | 灯效固件旧迭代 v9（彩虹）。同上，无引用 |
| `DIS_v601_v4_Lighting_BLE_v10_Rainbow_Strobe_blueEncrypt.bin` | 392968 | `8518e049…beca` | 灯效固件旧迭代 v10（彩虹+爆闪）。同上，无引用 |

（SHA-256 在表中截断显示；v13 与 v17 的完整值见 8.1，原厂/速度版完整值见
`VehicleHandshakeActivity.java:68-73,132-133`。）

### 8.3 OTA 前的完整性校验（调用方行为）

DIS 与 TFT 两条路径一致：读 asset 原始字节 → 校验长度等于预期 SIZE → 校验 SHA-256
等于预期值 → 原样交给 OTA 通道，**不做 TEA 解密**（DIS：
`VehicleHandshakeActivity.java:2070-2100`；TFT：`VehicleHandshakeActivity.java:2630-2660`）。
iOS 移植须保留「大小 + SHA-256 双校验后才允许刷写」这一步。

协议与固件的依赖关系小结：刷了 DIS v13 才有 F0–F5、F7 应答（未刷时读请求超时，
如 F7 的 UI 提示「请使用配套灯效固件」，`VehicleHandshakeActivity.java:2205-2208`）；
TFT v17 只影响 TFT 显示面板，与 F0–F7 协议无关。

---

## 9. TftWifiOtaClient（TFT Wi-Fi 高速 OTA）

文件注释：经车机官方 Wi-Fi P2P GO 的 TCP 服务器做高速 TFT OTA
（`192.168.1.1:16868`，明文 `5A A5` com_protocol v3，128 包 ACK 窗口）
（`TftWifiOtaClient.java:30-33`）。

### 9.1 常量

`TftWifiOtaClient.java:35-53`：

| 常量 | 值 |
|---|---|
| `TCP_PORT` | 16868 |
| `DEFAULT_IP` | `192.168.1.1` |
| `SRC_APP` / `DST_TFT` | `0x3E` / `0x23` |
| `CMD_IAP_BEGIN` / `WRITE` / `CRC` / `RESET` / `RESPONSE` | `0x07` / `0x08` / `0x09` / `0x0A` / `0x0B` |
| `PACKET_SIZE`（每包固件数据） | 128 字节 |
| `DEFAULT_WINDOW`（默认 ACK 窗口） | 128 包 |
| Wi-Fi 连接超时 | 45 秒 |
| TCP 连接超时 | 8000 ms（重试 3 次，间隔 400 ms） |
| BEGIN 应答超时 | 8000 ms |
| WRITE 窗口应答超时 | 10000 ms |
| 校验（CRC）应答超时 | 20000 ms |
| 进度回调最小间隔 | 80 ms |

### 9.2 前置条件：经 BLE 读取车机热点信息

`TftWifiOtaClient` 本身只接收 `WifiInfo{ssid, password, ip}`（ip 为空时取 `192.168.1.1`，
`TftWifiOtaClient.java:55-65`）；SSID/密码/IP 由调用方先经 BLE 从 TFT 寄存器读出
（补充引用 `VehicleBleClient.java:43,49,52,57-59,738-819`）：

| 寄存器 | 读取长度 | 内容 | 超时 |
|---|---|---|---|
| `0xE3` | `0x10`（16） | SSID（NUL 结尾 ASCII）；读此寄存器同时把 TFT Wi-Fi 切到 GO SoftAP 模式 | 3500 ms |
| `0xEB` | `0x08`（8） | WPA2 密码（NUL 结尾 ASCII） | 3500 ms |
| `0xEF` | `0x04`（4） | IPv4 地址；失败则回退 `192.168.1.1` | 2500 ms |

读请求明文帧：`5A A5 01 3E 23 01 <reg> <len>`（命令字 `CMD_READ=0x01`，payload 为 1 字节
期望长度；帧拼法见 `VehicleBleClient.java:1290-1307`），经 Encryption2 加密发送；
应答匹配条件：源 `0x23`、目标 `0x3E`、命令 `0x04`（`CMD_READ_ACK`）、索引=寄存器号，
payload 从偏移 7 起（`VehicleBleClient.java:831-837`）。IP 字节序处理：若前两字节为
`192.168` 按原序拼，否则四字节逆序拼（AP 把 `192.168.1.1` 以小端 `01 01 A8 C0` 编码）；
全零则用默认值（`VehicleBleClient.java:796-812`）。前置要求：已完成 Encryption2 认证且
无其他 OTA/诊断操作占用（`VehicleBleClient.java:740-746`）。

### 9.3 连接 Wi-Fi 与 TCP

`TftWifiOtaClient.java:96-160`：

1. Android 10+ 用 `WifiNetworkSpecifier` 按 SSID + WPA2 密码请求连接（系统弹窗确认），
   请求的网络不要求互联网能力；等待上限 45 秒（实际 await 47 秒），成功后等 350 ms
   让 ARP/DHCP 稳定。低版本则要求用户手动连热点后直连。
   —— iOS 移植对应物为 `NEHotspotConfiguration`（此为移植建议，非源码内容）。
2. TCP 连接到 `ip:16868`，最多试 3 次、每次超时 8000 ms、间隔 400 ms；Socket 必须绑
   定到车机 Wi-Fi 网络（`network.getSocketFactory()`），避免流量走蜂窝/其他 Wi-Fi
   （`TftWifiOtaClient.java:293-317`，即 220 行起的 `connectWithRetry`）。
3. `TCP_NODELAY=true`；输入缓冲 4096、输出缓冲 32768。

入口校验：SSID 为空或固件为空直接失败（`TftWifiOtaClient.java:67-94`）。

### 9.4 TCP 帧格式与校验

`writeFrame`（`TftWifiOtaClient.java:319-340`），整帧 `9 + len` 字节：

| 偏移 | 字段 |
|---|---|
| 0–1 | `5A A5` |
| 2 | payload 长度 len（单字节，本协议最大 128） |
| 3 | 源 `0x3E`（App） |
| 4 | 目标 `0x23`（TFT） |
| 5 | 命令字 cmd |
| 6 | index（含义随命令，见 9.5） |
| 7…7+len-1 | payload |
| 7+len | 校验和低字节 |
| 8+len | 校验和高字节 |

校验和：`csum = (~sum) & 0xFFFF`，其中 `sum` 为偏移 2 到 `7+len-1` 所有字节的无符号和；
小端写入帧尾。注意与 BLE 的 F0–F7 帧不同，这里**有**校验和。

应答解析 `readResponse`（`TftWifiOtaClient.java:342-386`）：

- 逐字节扫描同步 `5A A5`（非帧头字节直接丢弃）；
- 读长度字节 len，再读满其后 `6+len` 字节；
- 校验和不符直接抛 `IOException`（不做重同步）；
- 仅当源=`0x23` 且命令=`0x0B`（`CMD_RESPONSE`）时作为有效应答返回；其他合法校验和的帧
  被丢弃并继续读下一帧。目标字节（偏移 4）不校验；
- **状态码在偏移 6**（即 index 字段被复用为 status），payload 在偏移 7 起、长 len
  （`responsePayload`，`TftWifiOtaClient.java:401-407`）。

### 9.5 OTA 流程

固件字节即 asset 原始（加密）字节；`packetCount = ceil(size / 128)`
（`TftWifiOtaClient.java:162-198`）。

**① IAP_BEGIN（cmd `0x07`，index=0）**（`TftWifiOtaClient.java:162-198`）

- payload 20 字节：`u32 LE 固件总长` + `MD5(固件) 16 字节`；
- 应答 status（偏移 6）须为 0，否则失败；
- 应答 payload 解析：偏移 0 未使用；偏移 1–2 为 u16 LE 窗口大小 `responsePackCount`
  （payload 长 <3 或值不在 1–255 时回退 128）；偏移 3–6 为 i32 LE 断点续传索引
  `resumeIndex`（payload 长 <7 时为 −1）；
- 起始包号 `packetIndex = resumeIndex + 1`（无断点时为 0）；若 `packetIndex` 不在
  `[0, packetCount]` 内判非法失败。`packetIndex == packetCount` 时跳过写阶段直接校验。

**② IAP_WRITE（cmd `0x08`，滑窗）**（`TftWifiOtaClient.java:200-252`）

- 窗口按 `responsePackCount` 对齐分段：`windowEnd = min(packetCount-1,
  ((packetIndex / window) + 1) * window - 1)`——断点续传落在窗口中间时，首个窗口只补到
  该窗口末尾；
- 逐包发送：index 字段 = `包号 % window`，payload 为该包 128 字节固件（末包可短）；
- 每发 4 包 flush 一次（注释：匹配 AP 侧 512B 读取 / 1024B kfifo），窗口末再 flush；
- 每窗口读一个应答：status=0 成功，推进到 `windowEnd+1` 并清零重试计数；
  status=5 请求重传：最多重试 5 次（成功后计数清零），从应答 payload 前 4 字节
  i32 LE `ackedIndex + 1` 继续（payload 不足 4 字节时以 `windowEnd` 代替；
  `ackedIndex` 不在 `[−1, packetCount)` 时保持当前 `packetIndex` 不变重发）；
  其他 status 直接失败；
- 进度百分比封顶 99（100 只在 RESET 后上报），回调节流 80 ms。

**③ IAP_CRC 校验（cmd `0x09`，index=0）**（`TftWifiOtaClient.java:254-268`）

- payload 4 字节：i32 LE 的 `~sum`，sum 为全部固件字节的无符号和（32 位回绕），
  见 `calculateIapCrc`（`TftWifiOtaClient.java:420-427`）。名为 CRC 实为取反字节和；
  MD5 只在 BEGIN 里传（阶段文案写「校验固件 MD5」与实际 payload 不符，以代码为准）；
- 应答 status 须为 0，否则校验失败。

**④ IAP_RESET（cmd `0x0A`，index=0，payload 空）**（`TftWifiOtaClient.java:270-276`）

- 发出后**不读应答**，等 600 ms，上报进度 100，提示等待仪表自动重启刷写；
- 无论成功失败，finally 关闭 Socket 并注销 Wi-Fi 网络回调（`TftWifiOtaClient.java:277-291`）。

超时设置随阶段切换 Socket 读超时：BEGIN 前 8000 ms、WRITE 10000 ms、CRC 20000 ms
（`TftWifiOtaClient.java:157,201,255`）。

### 9.6 iOS 移植注意（由上述源码行为推导）

- TCP 必须走车机热点接口：iOS 侧用 `NEHotspotConfiguration` 连热点后，
  `NWConnection` 需限定 Wi-Fi 接口（`requiredInterfaceType = .wifi`），否则无互联网的
  热点可能被系统绕开；
- WRITE 窗口/flush 节奏（每 4 包 flush、窗口对齐、status=5 重传语义）须原样保留，
  这是与 AP 侧缓冲匹配的既有行为；
- 固件透传加密字节，BEGIN 的 size/MD5 与 CRC 的字节和都对加密字节计算。

---

## 10. 移植检查清单

1. F0–F5、F7 明文帧：7 字节头、长度只算 payload、请求 `3E→01 / 0x70`、
   应答 `01→3E / 0x71`、无校验和（第 0.1 节）；
2. packedMode 打包与合法性（bit7=0、模式≤4、频率 1–10）F1/F5 共用（第 0.2 节）；
3. 各协议版本字节：F1=4、F2/F3=1、F4=1（硬编码）、F5=3、F7=2、F0 无版本；
4. F7 应答尾字节是 25 不是 `0xA5`；F0/F1/F2 复位帧尾字节是 0 不是 `0xA5`；
5. F5 应答 6 条一致性校验与阈值严格大于语义逐条复刻（第 5.3 节）；
6. 固件只打包 v13 DIS + v17 TFT（及按需原厂/速度版），v8/v9/v10 不打包；
   刷写前大小+SHA-256 双校验，加密字节透传不解密（第 8 节）；
7. TEA 仅在需要离线解包时移植：固定密钥、CBC 式链、每 1024 字节滚动密钥、
   补零+取反校验和、解密不去填充（第 7 节）；
8. TFT Wi-Fi OTA：BLE 读 `0xE3/0xEB/0xEF` → 连热点 → TCP `192.168.1.1:16868` →
   BEGIN（size+MD5，解析窗口/断点）→ WRITE（128B/包、窗口 ACK、status=5 重传≤5）→
   CRC（取反字节和）→ RESET（不等应答）（第 9 节）。
