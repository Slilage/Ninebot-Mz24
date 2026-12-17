#!/bin/bash
# Build unsigned SetOTA-iOS.ipa on Linux (no Xcode / Apple SDK).
# ObjC + CoreBluetooth, hand-written declarations in src/main.m and .tbd
# link stubs, clang + ld.lld (darwin flavor).
# On macOS use ./build-macos.sh instead (real iphoneos SDK via xcrun).
set -e
cd "$(dirname "$0")"
APP=Payload/SetOTA.app
rm -rf Payload build
mkdir -p "$APP" build
python3 make_stubs.py >/dev/null
python3 make_icons.py >/dev/null
clang -target arm64-apple-ios15.0 -fno-objc-arc -Os -Wall -c src/main.m -o build/main.o
ld.lld -flavor darwin -arch arm64 -platform_version ios 15.0 16.5 \
    -o "$APP/SetOTA" build/main.o stubs/*.tbd
chmod +x "$APP/SetOTA"
cp icons/*.png "$APP/"
cp fonts/misans_regular.ttf fonts/misans_medium.ttf fonts/misans_bold.ttf "$APP/"
cp assets/*.bin "$APP/"
python3 make_plist.py "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"
OUT="${OUT:-SetOTA-iOS.ipa}"
rm -f "$OUT"
python3 - "$OUT" <<'PY'
import os, sys, zipfile
out = sys.argv[1]
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for root, dirs, files in os.walk('Payload'):
        for f in sorted(files):
            p = os.path.join(root, f)
            zi = zipfile.ZipInfo(p)
            zi.external_attr = (0o755 if f == 'SetOTA' else 0o644) << 16
            z.writestr(zi, open(p, 'rb').read(), zipfile.ZIP_DEFLATED)
print('wrote', out)
PY
ls -l "$OUT"
