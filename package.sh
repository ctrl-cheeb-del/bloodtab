#!/bin/sh
# Builds and signs build/BloodTab.app. Run it on a Mac, in a normal Terminal so it can reach your signing key.
#   ./package.sh                signs with your "Developer ID Application" certificate
#   SIGN_ID="..." ./package.sh  signs with that identity
#   SIGN_ID=- ./package.sh      ad hoc, no certificate needed; macOS then asks for Accessibility after every build
set -eu
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH"
app=build/BloodTab.app

if [ -z "${SIGN_ID:-}" ]; then
  SIGN_ID=$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application: .*\)"/\1/p' | head -1)
  [ -n "$SIGN_ID" ] || { echo "No Developer ID certificate found. Use SIGN_ID=- ./package.sh to sign ad hoc." >&2; exit 1; }
fi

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
swiftc -O tools/icon.swift -o build/icon
build/icon build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$app/Contents/Resources/AppIcon.icns"

# The hardened runtime keeps other programs from loading code into BloodTab and borrowing its Accessibility permission.
codesign --force --options runtime --sign "$SIGN_ID" "$app" || { rm -rf "$app"; echo "Signing failed. Over SSH your key is locked: use a normal Terminal." >&2; exit 1; }
codesign --verify --strict "$app"
echo "Built $app, signed with: $SIGN_ID"
