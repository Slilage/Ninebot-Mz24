# 自适应车辆固件修复 iOS v6.8.10

Android 公开版 v6.8.10 的 iOS 移植，仅 Mzmix2024，未签名 IPA，需自行签名安装。

- 源码 `src/main.m`（ObjC，手动内存管理，自带最小声明、不 import Apple 头文件）
- macOS 构建：`./build-macos.sh`（xcrun iphoneos SDK，arm64，iOS 15 起）
- Linux 构建：`./build.sh`（clang + ld.lld 与自写 .tbd 桩，无需 Xcode）
- GitHub Actions 工作流 `Build iOS` 会自动构建未签名 IPA 并上传 artifact
- 协议规格见 `notes/`，8 个固件 assets 在 `assets/` 原样打包，刷写前做大小 + SHA-256 校验
- 未经实机测试，刷固件功能未经实车验证，出了问题作者不负责，后果由使用者自行承担
- 签名时 Wi-Fi 热点功能需要 Hotspot Configuration entitlement
