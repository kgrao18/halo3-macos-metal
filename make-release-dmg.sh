#!/usr/bin/env bash
set -euo pipefail

STAGE="/tmp/halo3-release-dmg"
APP="$STAGE/Halo 3.app"
OUT_DMG="$HOME/Desktop/Halo3-macOS-arm64-Installer.dmg"

rm -rf "$STAGE"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/halo3-src"

cp port/packaging/macos/Info.plist "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString 0.13.6" "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion 0.13.6" "$APP/Contents/Info.plist"

if [ -f "/Applications/Halo 3.app/Contents/Resources/halo3.icns" ]; then
  cp "/Applications/Halo 3.app/Contents/Resources/halo3.icns" "$APP/Contents/Resources/halo3.icns"
  /usr/libexec/PlistBuddy -c "Delete :CFBundleIconFile" "$APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string halo3" "$APP/Contents/Info.plist"
fi

swiftc -O port/packaging/macos/LauncherApp.swift -o "$APP/Contents/MacOS/Halo3Launcher"
chmod +x "$APP/Contents/MacOS/Halo3Launcher"

rsync -a --exclude='build-pc' --exclude='.git' --exclude='*.iso' --exclude='*.xex' --exclude='*.pe' --exclude='*.map' --exclude='*.pack' --exclude='*.archive' ./ "$APP/Contents/Resources/halo3-src/"

xattr -cr "$APP"
codesign --force --deep --sign - "$APP"
ln -s /Applications "$STAGE/Applications"

hdiutil create -volname "Halo 3 Installer" -srcfolder "$STAGE" -ov -format UDZO "$OUT_DMG"
rm -rf "$STAGE"
echo "Created clean GitHub Release DMG at: $OUT_DMG"
