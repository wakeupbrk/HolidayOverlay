#!/bin/bash
# Builds HolidayOverlay and bundles it as build/HolidayOverlay.app
set -euo pipefail
cd "$(dirname "$0")"

CONFIG="${1:-release}"
APP="build/HolidayOverlay.app"

swift build -c "$CONFIG"
BIN="$(swift build -c "$CONFIG" --show-bin-path)/HolidayOverlay"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Artwork/HolidayOverlay.icns "$APP/Contents/Resources/"
cp "$BIN" "$APP/Contents/MacOS/HolidayOverlay"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIconFile</key><string>HolidayOverlay.icns</string>
    <key>CFBundleName</key><string>Holiday Overlay</string>
    <key>CFBundleDisplayName</key><string>Holiday Overlay</string>
    <key>CFBundleIdentifier</key><string>com.example.HolidayOverlay</string>
    <key>CFBundleExecutable</key><string>HolidayOverlay</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.3.1</string>
    <key>CFBundleVersion</key><string>6</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key><true/>
</dict>
</plist>
PLIST

# Ad-hoc sign so macOS treats it as a proper app (needed for Launch at Login).
codesign --force --sign - "$APP" >/dev/null 2>&1 || echo "warning: codesign failed (app will still run)"
echo "Built $APP"
