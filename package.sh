#!/bin/sh
# Builds and signs build/BloodTab.app. Run on a Mac with the Blood toolchain.
set -e
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH"
app=build/BloodTab.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build -o "$app/Contents/MacOS/BloodTab"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>dev.cheeb.bloodtab</string>
<key>CFBundleName</key><string>BloodTab</string>
<key>CFBundleExecutable</key><string>BloodTab</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
[ -d build/AppIcon.iconset ] || swiftc -O tools/icon.swift -o build/icon && build/icon build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$app/Contents/Resources/AppIcon.icns"
# Same identity every time, so macOS remembers the Accessibility permission across updates.
id=${SIGN_ID:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application: .*\)"/\1/p' | head -1)}
codesign --force --options runtime --sign "${id:--}" "$app" 2>&1 || { echo "signing with '$id' failed; signing ad hoc"; codesign --force --sign - "$app"; }
codesign --verify --strict "$app" && du -sh "$app"
