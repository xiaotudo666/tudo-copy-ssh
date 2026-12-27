#!/bin/zsh
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"
rm -rf "$ROOT/build" "$ROOT/dist"
xcodebuild -project "$ROOT/TudouSSHChat.xcodeproj" -scheme TudouSSHChat -configuration Release -derivedDataPath "$ROOT/build" build CODE_SIGNING_ALLOWED=NO
swiftc -module-cache-path "$ROOT/build/SwiftModuleCache" "$ROOT/TudouSSHChat/Models.swift" "$ROOT/Tests/ModelSelfCheck.swift" -o "$ROOT/build/model-self-check"
"$ROOT/build/model-self-check"
mkdir -p "$ROOT/dist"
cp -R "$ROOT/build/Build/Products/Release/tudo-copy-ssh.app" "$ROOT/dist/tudo-copy-ssh.app"
rm -f "$ROOT/dist/tudo-copy-ssh-macos.dmg"
if ! hdiutil create -volname "tudo-copy-ssh" -srcfolder "$ROOT/dist/tudo-copy-ssh.app" -ov -format UDZO "$ROOT/dist/tudo-copy-ssh-macos.dmg" >/dev/null; then
  echo "DMG skipped: macOS disk image service unavailable"
else
  echo "Built: $ROOT/dist/tudo-copy-ssh-macos.dmg"
fi
echo "Built: $ROOT/dist/tudo-copy-ssh.app"
