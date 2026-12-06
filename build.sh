#!/bin/bash
# Builds Caffeine.app into ~/Applications.
set -euo pipefail
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Applications/Caffeine.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$SRC_DIR/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
    <key>CFBundleName</key><string>Caffeine</string>
    <key>CFBundleExecutable</key><string>Caffeine</string>
    <key>CFBundleIdentifier</key><string>com.kirtan.caffeine</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
</dict></plist>
PLIST
# Universal binary: runs natively on both Apple Silicon and Intel.
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
for arch in arm64 x86_64; do
    swiftc -O -target "$arch-apple-macosx13.0" \
        -framework Cocoa -framework IOKit -framework ServiceManagement \
        -o "$TMP/Caffeine-$arch" "$SRC_DIR/Sources/main.swift"
done
lipo -create "$TMP/Caffeine-arm64" "$TMP/Caffeine-x86_64" \
    -output "$APP/Contents/MacOS/Caffeine"
codesign --force --deep --sign - "$APP"
echo "Built: $APP"
