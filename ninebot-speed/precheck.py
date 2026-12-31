#!/usr/bin/env python3
"""交付前自动检查：完整性/badging/权限/签名/zipalign/arsc stored/
固件与上游 v2.9.3 assets 逐一哈希一致/禁用词（源码+二进制）/保留文案。"""
import hashlib, os, pathlib, re, subprocess, sys, zipfile
os.environ.setdefault('JAVA_HOME', str(pathlib.Path.home()/'workspace/tools/jdk17'))
os.environ['PATH'] = str(pathlib.Path.home()/'workspace/tools/jdk17/bin') + ':' + os.environ.get('PATH','')
home = pathlib.Path.home()
ROOT = pathlib.Path(__file__).resolve().parent
apk = home / "workspace/your_files/firmware/NinebotSpeedFull-v1.0.apk"
upstream = home / "workspace/ninebot-v293/apk/assets"
bt = sorted((home / "workspace/tools/android-sdk/build-tools").glob("*"))[-1]
fails = []
def check(name, ok, detail=""):
    print(("PASS " if ok else "FAIL ") + name + (f"  {detail}" if detail else ""))
    if not ok: fails.append(name)
data = apk.read_bytes()
print(f"APK {apk}  {len(data)} B  sha256={hashlib.sha256(data).hexdigest()}")
z = zipfile.ZipFile(apk)
check("zip testzip", z.testzip() is None)
names = z.namelist()
check("classes.dex present", "classes.dex" in names)
arsc = z.getinfo("resources.arsc")
check("resources.arsc stored", arsc.compress_type == zipfile.ZIP_STORED, f"type={arsc.compress_type}")
expected = {'CZ90_DIS_v1323_speed.bin', 'CZ90_DIS_v1323_stock.bin', 'DIS_WMDLB25FKA0960_v601_blueEncrypt.bin', 'DIS_WMDLB25FKA0960_v601_speed.bin', 'DIS_v601_v4_Lighting_BLE_v10_Rainbow_Strobe_blueEncrypt.bin', 'DIS_v601_v14_TFT_R5_gear_bridge_blueEncrypt.bin', 'DIS_v601_v4_Lighting_BLE_v7_blueEncrypt.bin', 'DIS_v601_v4_Lighting_BLE_v8_Alternating_blueEncrypt.bin', 'DIS_v601_v4_Lighting_BLE_v9_Rainbow_blueEncrypt.bin', 'F2Z_110MAX_DIS_2401_lighting_base.bin', 'F2Z_110MAX_DIS_2401_speed.bin', 'F2Z_110MAX_DIS_2401_stock.bin', 'F2Z_110MAX_TFT_v342.bin', 'F2Z_DIS_v865_25.bin', 'F2Z_DIS_v865_rescue.bin', 'F2Z_DIS_v865_stock.bin', 'F90M_DIS_v2_5_11_speed.bin', 'F90M_DIS_v2_5_11_stock.bin', 'FZ330_DIS_61358_speed_v4.bin', 'FZ330_DIS_61358_stock.bin', 'FZ3_110_DIS_v14_1_11_speed.bin', 'FZ3_110_DIS_v14_1_11_stock.bin', 'MMAX110_MK2_stock.bin', 'MMAX2_110P_speed.bin', 'MMAX2_110P_stock.bin', 'MZ1_30_DIS_v2_0_4_speed_kw.bin', 'MZ1_30_DIS_v2_0_4_stock.bin', 'MZ3_30_TFT_v607_egg.bin', 'MZ3_30_TFT_v607_stock.bin', 'MZ3_30_original.bin', 'MZ3_30_speed.bin', 'MZ3_30_speed_toggle.bin', 'MZMAX2025_DIS_candidate.bin', 'MZMIX25_speed.bin', 'MZMIX25_stock.bin', 'NZMIX_DIS_ThirdParty_PurpleStrobe.bin', 'NZMIX_DIS_v314_displayv4.bin', 'NZMIX_DIS_v314_stock.bin', 'TFT_Z019CYX25E8C8297_v341_blueEncrypt.bin', 'TFT_Z019CYX25E8C8297_v341_practical_v20_2_gear_bridge_blueEncrypt.bin', 'VZMIX_DIS_v3_2_7_speed.bin', 'VZMIX_DIS_v3_2_7_stock.bin'}
got = {pathlib.Path(n).name: hashlib.sha256(z.read(n)).hexdigest()
       for n in names if n.startswith("assets/") and n.endswith(".bin")}
up = {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in upstream.glob("*.bin")}
check(f"firmware set == expected ({len(expected)})", set(got) == expected,
      f"missing={sorted(expected-set(got))} extra={sorted(set(got)-expected)}")
check("firmware hashes == upstream v2.9.3", all(got[k] == up[k] for k in got))
extra_assets = [n for n in names if n.startswith("assets/")
                and not n.endswith(".bin") and not n.startswith("assets/fonts/")]
check("no extra assets", extra_assets == [], str(extra_assets))
fonts = sorted(n for n in names if n.startswith("assets/fonts/"))
check("MiSans fonts", fonts == ["assets/fonts/MiSans-Bold.ttf", "assets/fonts/MiSans-Semibold.ttf"], str(fonts))
BANNED = ["免责", "九号调试", "九号调试全功能", "Ninebot Debug Full", "明日香", "ASUKA", "Asuka", "恶世", "主题工坊", "时间电压", "粉色", "融合",
          "超级岛", "焦点通知", "寻犬", "lost_dog", "theme_overlay", "Zeus", "贡献人员",
          "GlitchSplash", "app_icon_eye", "拾贰", "恶世科技", "EVWD1337"]
BANNED_WORDS = ["EVA", "UNIT"]
blob = b"".join(z.read(n) for n in names
                if n.endswith((".dex", ".arsc", ".xml")) or n == "AndroidManifest.xml")
src = "".join(p.read_text() for p in (ROOT/"app/src/main/java").rglob("*.java"))
for word in BANNED:
    hit = word.encode() in blob or word.encode("utf-16-le") in blob or word in src
    check(f"banned {word} = 0 (src+binary)", not hit)
for word in BANNED_WORDS:
    pat = rb"(?<![A-Za-z0-9_])" + word.encode() + rb"(?![A-Za-z0-9_])"
    hit = re.search(pat, blob) or re.search(r"(?<![A-Za-z0-9_])" + word + r"(?![A-Za-z0-9_])", src)
    check(f"banned word {word} = 0 (src+binary)", not hit)
dex = z.read("classes.dex")
def in_dex(t): return t.encode() in dex or t.encode("utf-16-le") in dex
for text in ["MZMIX2024", "MZMAX2025", "MZ3 30", "FZ330", "Fz3 110", "Mmax2 110P",
             "MMax110MK2", "MZ MIX 25", "F2z 110", "F2z 110 Max", "Cz90", "NZMIX",
             "F90M / Fz110 / 老款 FZMix", "Fz110", "N9DP", "N9DF", "VZ MIX", "MZ1 30",
             "九号速度", "选择车辆配对", "未选择车辆 · 点选附近车辆", "请点选要配对的车辆（不会自动连接）", "F2Z 110 Max 灯效固件包",
             "F2Z 灯效固件包", "生成灯效固件包", "128B 稳定模式（F90M 兼容锁定）", "224B 高速模式（实验）", "选择 DIS 传输模式",
             "TFT 设置", "TFT 蓝牙换图", "TFT 调试日志", "TFT 首页背景", "D3X（五寸半彩）", "D2X（五寸全彩）",
             "档位联动提示", "连接 · 速度 · 自定义", "第三方用户上传", "Wi-Fi",
             "DIS v14 TFT R5 档位联动版", "TFT v20.2 档位联动版", "BFG 电池计量", "读取电池信息",
             "剩余电量", "容量档位", "档位标称容量", "模块上报容量", "BFG 标称电压", "仪表电压配置"]:
    check(f"kept text {text}", in_dex(text))
for text in ["PROFILE_A", "PROFILE I", "example.invalid", "灯效固件 v13", "电压·电流·功率 v17",
             "version.json", "有新版本可用", "检查更新", "更新检查", "正在检查版本",
             "我已知晓并继续", "VersionChecker", "startup_remote_config", "gitee.com",
             "打开下载", "下载链接暂不可用", "minSupportedVersionCode", "NinebotUpdate",
             "showStartupDisclaimer", "checkForUpdates", "SettingsActivity", "openSettings",
             "settings_page", "关于应用", "\"settings\""]:
    check(f"removed text {text} = 0", not in_dex(text) and text not in src)
badging = subprocess.run([str(bt/"aapt2"), "dump", "badging", str(apk)],
                         capture_output=True, text=True).stdout
print(badging)
check("package", "name='com.slilage.ninebotdebugfull'" in badging)
check("versionCode 15", "versionCode='15'" in badging)
check("versionName 1.0", "versionName='1.0'" in badging)
check("label", "九号速度" in badging)
check("launchable = SplashActivity (bright logo splash)", "launchable-activity: name='com.slilage.ninebotdebugfull.SplashActivity'" in badging)
check("sdk 26/34", "sdkVersion:'26'" in badging and "targetSdkVersion:'34'" in badging)
for perm in ["BLUETOOTH_SCAN", "BLUETOOTH_CONNECT", "INTERNET", "NEARBY_WIFI_DEVICES",
             "ACCESS_WIFI_STATE", "CHANGE_NETWORK_STATE", "ACCESS_NETWORK_STATE"]:
    check(f"permission {perm}", perm in badging)
for perm in []:
    check(f"no permission {perm}", perm not in badging)
for cmd, name in [([str(bt/"apksigner"), "verify", "--verbose", str(apk)], "apksigner verify"),
                  ([str(bt/"zipalign"), "-c", "-v", "4", str(apk)], "zipalign -c")]:
    r = subprocess.run(cmd, capture_output=True, text=True)
    print(r.stdout[-600:], r.stderr[-300:])
    check(name, r.returncode == 0)
prev = pathlib.Path("/tmp/NinebotSpeedFull-v1.0-code14-prev.apk")
if prev.exists():
    def certs(path):
        r = subprocess.run([str(bt/"apksigner"), "verify", "--print-certs", str(path)],
                           capture_output=True, text=True)
        return [l for l in r.stdout.splitlines() if "certificate SHA-256" in l]
    check("signer cert == previous code14 (overlay install)", certs(apk) == certs(prev) and bool(certs(apk)),
          str(certs(apk)))
print("更新/设置 residual screening (legitimate vehicle/business uses only):")
for fp in sorted((ROOT/"app/src/main/java").rglob("*.java")):
    for i,line in enumerate(fp.read_text().splitlines(),1):
        if "设置" in line: print(f"  设置 {fp.name}:{i}: {line.strip()}")
print("更新 residual screening (src lines containing 更新, legitimate uses only):")
for fp in sorted((ROOT/"app/src/main/java").rglob("*.java")):
    for i,line in enumerate(fp.read_text().splitlines(),1):
        if "更新" in line: print(f"  {fp.name}:{i}: {line.strip()}")
print("RESULT", "ALL PASS" if not fails else f"FAILURES {fails}")
sys.exit(1 if fails else 0)
