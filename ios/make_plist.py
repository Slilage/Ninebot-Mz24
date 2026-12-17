import plistlib, sys
info = {
 'CFBundleDevelopmentRegion': 'zh-Hans',
 'CFBundleDisplayName': '自适应车辆固件修复',
 'CFBundleExecutable': 'SetOTA',
 'CFBundleIdentifier': 'com.yeh.mzmix2024',
 'CFBundleInfoDictionaryVersion': '6.0',
 'CFBundleName': '自适应车辆固件修复',
 'CFBundlePackageType': 'APPL',
 'CFBundleShortVersionString': 'v6.8.10',
 'CFBundleVersion': '29',
 'CFBundleSupportedPlatforms': ['iPhoneOS'],
 'MinimumOSVersion': '15.0',
 'NSBluetoothAlwaysUsageDescription': '用于扫描并连接 Mzmix2024 车辆，进行认证、灯效设置和固件写入',
 'NSBluetoothPeripheralUsageDescription': '用于扫描并连接 Mzmix2024 车辆，进行认证、灯效设置和固件写入',
 'NSLocalNetworkUsageDescription': '用于连接车机热点进行 TFT 固件高速写入',
 'UIAppFonts': ['misans_regular.ttf', 'misans_medium.ttf', 'misans_bold.ttf'],
 'UILaunchScreen': {},
 'UIRequiresFullScreen': True,
 'UISupportedInterfaceOrientations': ['UIInterfaceOrientationPortrait'],
 'UISupportedInterfaceOrientations~ipad': ['UIInterfaceOrientationPortrait'],
 'UIDeviceFamily': [1, 2],
 'CFBundleIcons': {'CFBundlePrimaryIcon': {
     'CFBundleIconName': 'AppIcon',
     'CFBundleIconFiles': ['AppIcon20x20','AppIcon29x29','AppIcon40x40','AppIcon60x60']}},
 'CFBundleIcons~ipad': {'CFBundlePrimaryIcon': {
     'CFBundleIconName': 'AppIcon',
     'CFBundleIconFiles': ['AppIcon20x20','AppIcon29x29','AppIcon40x40','AppIcon76x76','AppIcon83.5x83.5']}},
}
with open(sys.argv[1], 'wb') as f:
    plistlib.dump(info, f, fmt=plistlib.FMT_BINARY)
print('plist written')
