#!/bin/bash
# Builds Karteczki.app from the Swift package
set -e
cd "$(dirname "$0")"

swift build -c release

APP="Karteczki.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp .build/release/Karteczki "$APP/Contents/MacOS/Karteczki"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Karteczki</string>
    <key>CFBundleIdentifier</key><string>local.karteczki.menubar</string>
    <key>CFBundleExecutable</key><string>Karteczki</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
EOF

codesign --force --deep -s - "$APP"
touch "$APP"  # refreshes the icon in Finder
echo "Done: $(pwd)/$APP"
echo "Move it to /Applications:  mv $APP /Applications/"
