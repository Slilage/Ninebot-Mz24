#!/bin/bash
# Build unsigned SetOTA-iOS.ipa on macOS with the real iphoneos SDK.
# src/main.m carries its own minimal declarations and imports no Apple
# headers, so it compiles as-is against the SDK and links the real
# UIKit / CoreBluetooth / NetworkExtension / Foundation frameworks.
set -euo pipefail
cd "$(dirname "$0")"
APP=Payload/SetOTA.app
rm -rf Payload build
mkdir -p "$APP" build
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
xcrun --sdk iphoneos clang \
    -arch arm64 -isysroot "$SDK" -miphoneos-version-min=15.0 \
    -fno-objc-arc -Os -Wall \
    src/main.m -o "$APP/SetOTA" \
    -framework UIKit -framework CoreBluetooth \
    -framework NetworkExtension -framework Foundation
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
file "$APP/SetOTA"
