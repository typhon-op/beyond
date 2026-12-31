#!/bin/bash
# Godot 4.8 template references res/mipmap-anydpi-v26/themed_icon.xml but doesn't emit it.
# Inject adaptive-icon XML, zipalign, re-sign debug. Usage: fix_themed_icon.sh <apk>
set -e
export JAVA_HOME=~/workspace/tools/jdk-17 PATH=~/workspace/tools/jdk-17/bin:$PATH
APK="$1"; BT=~/workspace/tools/android-sdk/build-tools/36.1.0
mkdir -p /tmp/btv-fix/res/mipmap-anydpi-v26
cat > /tmp/btv-fix/res/mipmap-anydpi-v26/themed_icon.xml << 'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/icon_background"/>
    <foreground android:drawable="@mipmap/icon_foreground"/>
    <monochrome android:drawable="@mipmap/icon_monochrome"/>
</adaptive-icon>
XML
cp "$APK" /tmp/btv-fix/in.apk
(cd /tmp/btv-fix && zip -q in.apk res/mipmap-anydpi-v26/themed_icon.xml)
$BT/zipalign -f -p 4 /tmp/btv-fix/in.apk /tmp/btv-fix/aligned.apk
$BT/apksigner sign --ks ~/.android/debug.keystore --ks-pass pass:android --ks-key-alias androiddebugkey --key-pass pass:android --out /tmp/btv-fix/signed.apk /tmp/btv-fix/aligned.apk
cp /tmp/btv-fix/signed.apk "$APK"
$BT/apksigner verify "$APK"
