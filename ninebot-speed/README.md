# 九号速度（Android 全功能版）

包名 `com.slilage.ninebotdebugfull`，版本 1.0 (code 15)，minSdk 26 / targetSdk 34。
以上游 EVWD1337/NinebotDebug v2.9.1 源码（commit f97dffc）为底，
v2.9.2、v2.9.3 变更对照 jadx 逐项移植（本轮只做安卓，iOS 未动），
换白色风格层：白色扁平无阴影、MiSans 大字粗体。
本轮按要求换**亮色 Logo + 新开屏**：全新标志 = 仪表弧线（230°，底部开口）
+ 三层前倾速度箭头，白/浅蓝底、青→蓝渐变（源图 `icon_bright_source.png`，
`make_icons.py` 生成各密度）；开屏 `SplashActivity` 白底亮 Logo 入场
（约 1.55s 淡出进主页，标题「九号速度」、标语「连接 · 速度 · 自定义」），
无公告/免责/更新。旧黑底 form-3 图标与旧开屏已弃用。

## 与上游 v2.9.3 功能对照

| 上游 v2.9.3 | 本版 | 说明 |
|---|---|---|
| 15 车型方案：MZMIX2024、MZMAX2025、MZ3 30、FZ330、Fz3 110、Mmax2 110P、MMax110MK2、MZ MIX 25、F2z 110、F2z 110 Max、Cz90、NZMIX、F90M / Fz110 / 老款 FZMix、VZ MIX、MZ1 30 | ✓ 全部 | VZ MIX V3.2.7 / MZ1 30 V2.0.4 保留「第三方用户上传」标注 |
| 固件 assets 42 个 .bin | ✓ 全部随包 | 与上游 v2.9.3 逐一同名同哈希；相对 v2.9.2 只换 DIS v14 TFT R5 档位联动版 + TFT v20.2 档位联动版两件 |
| 档位联动配套：TFT v20.2 写完弹窗提示等仪表重启、重连认证、再刷配套 DIS R5 | ✓ | 按固件 SHA-256 识别（含本地同哈希文件），Wi-Fi/蓝牙/回退路径都带提示 |
| 蓝牙扫描结果实时显示、广播即出现、可立即点选连接 | ✓ | 主页「选择车辆配对」选项框点开列表、插入序、RSSI 节流刷新、8 秒收尾；单车也不自动连，必须手动点选要配对的车辆 |
| 底部「TFT 设置」页：D3X（五寸半彩）/D2X（五寸全彩）屏幕型号选择 + TFT 蓝牙换图 + 调试日志入口 | ✓ | 底部三页：我的车辆 / TFT 设置 / 固件中心。注意：上游 D3X/D2X 选择只改标签、不影响换图尺寸/协议/固件且不持久化，本版照上游保留、未自创分辨率逻辑 |
| TFT 首页背景（车辆页，经车辆蓝牙隧道上传）+ TFT 蓝牙换图（TFT 设置页直连仪表蓝牙，仪表开「设置 → 蓝牙换图」90 秒窗口） | ✓ 双路径 | 120×145 图片打包（NBG1）、相册选图拖动缩放取景、上传进度/诊断日志同上游 |
| TFT 调试日志（直连仪表蓝牙实时状态快照） | ✓ | 350ms 轮询快照；上游功率 -1W 哨兵判断 bug 已修为显示 `--` |
| DIS 默认 128B 分包，支持设备可手动选 224B 实验模式 | ✓ | 每次 DIS 写入前弹窗选 128B 稳定（推荐）/224B 高速（实验）；F90M 锁定 128B、MTU 不足自动降 128B；取消弹窗不卡死（修上游 bug） |
| DIS IAP 失败重试、GATT 写入失败立即报错、OTA 不再请求 2M PHY | ✓ | BEGIN/WRITE/CRC 超时重试 5 次不中断连；TFT 路径超时仍断连同上游 |
| F2z 110 Max 灯效固件包制作、DIS/TFT 蓝牙写入、本地文件、F2z 兼容恢复、MZ3 30 可控速度/彩蛋 TFT、NZMIX 第三方显示/紫色爆闪 | ✓ | 刷前大小+SHA-256 校验、两重确认同上游 |
| TFT Wi-Fi OTA | ✓ | 权限与流程同上游；网络权限仅供本地 TFT 热点 |
| 灯效 F1 v4 五模式双色 1–10 Hz、功率峰值 F5 v3、功率诊断 F4、表显 F7、P 档呼吸 F0、油门 F2/F3 | ✓ | MzMIX2024 方案下；提示文案已更新到 R5 配套 |
| BFG 电池计量（只读，Boos4721 2.9.4 移植） | ✓ 保留 | 无校准写入 |
| 设置页（上游第四个底部入口） | ✗ 已删除 | SettingsActivity/入口/注册全删（车辆设置菜单通讯、TFT 设置业务页、灯效设置等保留） |
| 更新检查 | ✗ 已删除 | 入口/文案/version.json 网络请求/强制更新弹窗/下载跳转全删 |
| 启动免责声明/发布公告 | ✗ 已删除 | 开屏只有亮 Logo+标题标语，无公告无入口 |
| 深色 UI / 眼睛图标 / 作者·恶世元素 | ✗ 换风格层 | 白色扁平、MiSans、亮色新 Logo；无明日香/EVA 元素 |

## 构建与检查

- `bash build.sh`（javac `-Xlint:all -Werror`，零警告；旧 API deprecation
  已在类上 `@SuppressWarnings("deprecation")` 标注，minSdk 26 兼容、同上游），
  输出 `~/workspace/your_files/firmware/NinebotSpeedFull-v1.0.apk`。
- `bash run_host_tests.sh` 主机协议测试（含 TFT v20.2 与 DIS v14 R5 固件自测、
  DIS 分包默认 128/手动 224/F90M 锁定/MTU 降级断言）。
- `python3 precheck.py` 交付前检查：badging/权限（含 INTERNET/Wi-Fi）/签名/
  zipalign/resources.arsc stored/42 固件哈希对上游 v2.9.3/禁用词源码+二进制为 0/
  保留文案（R5/v20.2/TFT 设置/换图/调试/128B/224B/档位联动提示等）。
- 固件清单见 `FIRMWARE_ASSETS_README.md`。

未真机、未真车测试：TFT 首页背景隧道上传、蓝牙换图直连、调试日志、
DIS 224B 实验模式、扫描点选、R5+v20.2 档位联动都需实车验证；
刷写有变砖风险，候选/第三方固件未经实车验证。R5 与 v20.2 必须配套刷。
