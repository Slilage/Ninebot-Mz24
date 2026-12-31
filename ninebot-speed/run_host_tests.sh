#!/bin/bash
set -e
cd "$(dirname "$0")"
export JAVA_HOME=$HOME/workspace/tools/jdk17
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
SRC=app/src/main/java/com/slilage/ninebotdebugfull
"$JAVA_HOME/bin/javac" -Xlint:all -Werror -encoding UTF-8 -d "$TMP" \
  $SRC/BfgProtocol.java $SRC/DisplayCapProtocol.java $SRC/LightingProtocol.java $SRC/PBreathProtocol.java \
  $SRC/PowerDiagnosticProtocol.java $SRC/PowerDiagnosticPoller.java $SRC/PowerPeakProtocol.java \
  $SRC/ThrottleLightingProtocol.java $SRC/MzMixPowerPanelFirmware.java $SRC/PBreathFirmware.java $SRC/VehicleModelCatalog.java $SRC/DisOtaPlan.java $SRC/F2ZFirmwareGenerator.java \
  $SRC/NinebotTea.java $SRC/NinebotEncryption2.java $SRC/EncryptedNotificationBuffer.java app/src/test/java/com/slilage/ninebotdebugfull/*.java
"$JAVA_HOME/bin/java" -cp "$TMP" com.slilage.ninebotdebugfull.MzMixPowerPanelFirmwareSelfTest app/src/main/assets
for t in Cz90FirmwareSelfTest Fz3110FirmwareSelfTest Fz330TftSelfTest F2ZFirmwareGeneratorSelfTest; do
  "$JAVA_HOME/bin/java" -cp "$TMP" com.slilage.ninebotdebugfull.$t app/src/main/assets
done
for t in DisplayCapProtocolSelfTest LightingProtocolSelfTest \
         BfgProtocolSelfTest PBreathProtocolSelfTest PowerDiagnosticSelfTest PowerPeakSelfTest ThrottleLightingProtocolSelfTest DisOtaPlanSelfTest; do
  "$JAVA_HOME/bin/java" -cp "$TMP" com.slilage.ninebotdebugfull.$t
done
echo "HOST PROTOCOL TESTS ALL PASS"
