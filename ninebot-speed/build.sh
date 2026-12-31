#!/bin/bash
# 手工流水线（无 Gradle）：aapt2 -> javac -> d8 -> zipalign -> apksigner
set -e
export JAVA_HOME=$HOME/workspace/tools/jdk17
export PATH=$JAVA_HOME/bin:$PATH
SDK=$HOME/workspace/tools/android-sdk
BT=$(ls -d $SDK/build-tools/* | sort -V | tail -1)
ROOT=$(cd "$(dirname "$0")" && pwd)
OUT=$ROOT/build
rm -rf $OUT; mkdir -p $OUT/gen $OUT/classes $OUT/dex
$BT/aapt2 compile --dir $ROOT/app/src/main/res -o $OUT/res.zip
$BT/aapt2 link -o $OUT/unsigned.apk -I $SDK/platforms/android-34/android.jar \
  --manifest $ROOT/app/src/main/AndroidManifest.xml \
  -A $ROOT/app/src/main/assets --java $OUT/gen $OUT/res.zip
find $ROOT/app/src/main/java $OUT/gen -name "*.java" > $OUT/sources.txt
javac -Xlint:all -Werror -encoding UTF-8 -source 17 -target 17 -cp $SDK/platforms/android-34/android.jar \
  -d $OUT/classes @$OUT/sources.txt
$BT/d8 --min-api 26 --output $OUT/dex $(find $OUT/classes -name "*.class")
cd $OUT/dex && zip -q ../unsigned.apk classes.dex && cd $ROOT
$BT/zipalign -f -p 4 $OUT/unsigned.apk $OUT/aligned.apk
KS=$HOME/workspace/tools/ninebot200ms-refactor.keystore
PASS_FILE=$HOME/workspace/tools/ninebot200ms-refactor.pass
mkdir -p $HOME/workspace/your_files/firmware
$BT/apksigner sign --ks "$KS" --ks-pass file:"$PASS_FILE" --key-pass file:"$PASS_FILE" \
  --out $HOME/workspace/your_files/firmware/NinebotSpeedFull-v1.0.apk $OUT/aligned.apk
$BT/apksigner verify --verbose $HOME/workspace/your_files/firmware/NinebotSpeedFull-v1.0.apk
ls -lh $HOME/workspace/your_files/firmware/NinebotSpeedFull-v1.0.apk
