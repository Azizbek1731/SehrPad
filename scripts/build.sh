#!/bin/bash
# dist/Sehrpad.app ni yig'adi va imzolaydi.
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product Sehrpad
BIN="$(swift build -c release --show-bin-path)/Sehrpad"
# Desktop/iCloud papkasida macOS fayllarga belgi qo'shib, imzolashga xalaqit beradi: OUT=/tmp/sehrpad deb boshqa joy bersa bo'ladi.
A="${OUT:-$PWD/dist}/Sehrpad.app"
rm -rf "$A"; mkdir -p "$A/Contents/MacOS" "$A/Contents/Resources"
cp "$BIN" "$A/Contents/MacOS/Sehrpad"
if [ ! -f .build/AppIcon.icns ] || [ scripts/icon.swift -nt .build/AppIcon.icns ]; then
  mkdir -p .build/AppIcon.iconset; swift scripts/icon.swift .build/AppIcon.iconset
  iconutil -c icns .build/AppIcon.iconset -o .build/AppIcon.icns
fi
cp .build/AppIcon.icns "$A/Contents/Resources/"
cat > "$A/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>uz.sehrpad.app</string>
<key>CFBundleName</key><string>Sehrpad</string>
<key>CFBundleDisplayName</key><string>Sehrpad</string>
<key>CFBundleExecutable</key><string>Sehrpad</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleDevelopmentRegion</key><string>uz</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
V="${VERSION:-$(cat VERSION)}"
plutil -replace CFBundleShortVersionString -string "$V" "$A/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$V" "$A/Contents/Info.plist"
plutil -lint -s "$A/Contents/Info.plist"
# Mahalliy sertifikat bo'lsa u bilan imzolanadi: shunda yangilanganda Universal kirish ruxsati saqlanadi.
ID="Sehrpad Signing"
security find-identity -p codesigning | grep -q "$ID" || ID="-"
xattr -cr "$A"
strip -S "$A/Contents/MacOS/Sehrpad" # yig'ilgan kompyuterdagi papka yo'llari tarqalmasin
codesign --force --options runtime -s "$ID" "$A"
codesign --verify --strict "$A" && echo "Tayyor: $A"
