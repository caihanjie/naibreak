#!/bin/bash
# 奶break · NaiBreak — 构建自包含的 NaiBreak.app（无需额外运行时）
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$PWD
BUILD=$ROOT/build
DIST=$ROOT/dist
APPNAME=NaiBreak
APP=$DIST/$APPNAME.app
rm -rf "$APP" "$BUILD/icon.iconset"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$BUILD" "$DIST"

echo "==> 编译 Swift 源码"
ARCH=$(uname -m)
xcrun swiftc -O -swift-version 5 -target "$ARCH-apple-macos12.0" \
    -framework Cocoa -framework QuartzCore -framework ImageIO -framework CoreGraphics \
    Sources/*.swift -o "$APP/Contents/MacOS/$APPNAME"
cp Resources/Info.plist "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

echo "==> 生成图标"
"$APP/Contents/MacOS/$APPNAME" --export-icon "$BUILD/icon.png"
mkdir -p "$BUILD/icon.iconset"
for s in 16 32 128 256 512; do
    sips -z "$s" "$s" "$BUILD/icon.png" --out "$BUILD/icon.iconset/icon_${s}x${s}.png" >/dev/null
    d=$((s * 2))
    sips -z "$d" "$d" "$BUILD/icon.png" --out "$BUILD/icon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$BUILD/icon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"

echo "==> 临时签名"
codesign --force --deep --sign - "$APP" >/dev/null
codesign --verify --deep --strict "$APP"

echo "==> 打包"
"$APP/Contents/MacOS/$APPNAME" --version
(cd "$DIST" && rm -f "$APPNAME-macOS.zip" && ditto -c -k --sequesterRsrc --keepParent "$APPNAME.app" "$APPNAME-macOS.zip" && shasum -a 256 "$APPNAME-macOS.zip" > "$APPNAME-macOS.zip.sha256")
echo "构建完成：$APP"
echo "压缩包：$DIST/$APPNAME-macOS.zip"
