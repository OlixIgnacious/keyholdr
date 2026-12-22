#!/bin/bash
set -e

echo "🚀 Building Keyholdr in release mode..."
swift build -c release

echo "📁 Creating App Bundle structure..."
APP_DIR="build/Keyholdr.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

echo "✏️ Copying executables..."
cp .build/release/keyholdr "$APP_DIR/Contents/MacOS/Keyholdr"
chmod +x "$APP_DIR/Contents/MacOS/Keyholdr"
# Terminal companion, shipped inside the bundle; brew symlinks it into PATH
cp .build/release/keyholdr-cli "$APP_DIR/Contents/MacOS/keyholdr-cli"
chmod +x "$APP_DIR/Contents/MacOS/keyholdr-cli"

echo "🎨 Copying app icon..."
cp Sources/keyholdr/AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"
cp Sources/keyholdr/PrivacyInfo.xcprivacy "$APP_DIR/Contents/Resources/PrivacyInfo.xcprivacy"

echo "🌐 Compiling translations..."
# The String Catalog becomes <lang>.lproj/Localizable.strings(dict) in the
# bundle, where SwiftUI looks them up (Bundle.main). Keep the language list in
# CFBundleLocalizations below in step with the catalog.
xcrun xcstringstool compile Sources/keyholdr/Localizable.xcstrings \
    --output-directory "$APP_DIR/Contents/Resources"

echo "📝 Creating Info.plist..."
cat <<EOF > "$APP_DIR/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>de</string>
        <string>es</string>
        <string>fr</string>
        <string>ja</string>
        <string>zh-Hans</string>
    </array>
    <key>CFBundleExecutable</key>
    <string>Keyholdr</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.olixstudios.Keyholdr</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Keyholdr</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.9.0</string>
    <key>CFBundleVersion</key>
    <string>17</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <string>1</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

echo "🔏 Signing with sandbox entitlements..."
ENTITLEMENTS="Sources/keyholdr/Keyholdr.entitlements"
# The CLI additionally needs terminal ioctl access: the sandbox otherwise forbids
# switching the tty to raw mode, so keystrokes never reach the UI.
CLI_ENTITLEMENTS="Sources/keyholdr/Keyholdr-CLI.entitlements"
# Use the installed Developer ID cert if available, otherwise ad-hoc (no sandbox for local dev).
IDENTITY="${SIGNING_IDENTITY:-$(security find-identity -v -p codesigning 2>/dev/null | grep 'Developer ID Application' | head -1 | awk -F'"' '{print $2}')}"
IDENTITY="${IDENTITY:--}"
codesign --force --options runtime --timestamp \
    --entitlements "$CLI_ENTITLEMENTS" \
    --sign "$IDENTITY" \
    "$APP_DIR/Contents/MacOS/keyholdr-cli"
codesign --force --options runtime --timestamp \
    --entitlements "$ENTITLEMENTS" \
    --sign "$IDENTITY" \
    "$APP_DIR"

# CI mode: produce the bundle and stop, don't touch running processes
if [[ "${1:-}" == "--no-launch" ]]; then
    echo "📦 Bundle ready at $APP_DIR (skipping launch)"
    exit 0
fi

echo "🛑 Stopping any running instances of Keyholdr..."
pkill Keyholdr || true

echo "✨ Launching Keyholdr..."
open "$APP_DIR"
echo "✅ Done! Keyholdr is running in the menu bar."
