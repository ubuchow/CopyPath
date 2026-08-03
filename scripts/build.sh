#!/bin/zsh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
swift build -c release

BIN="$ROOT/.build/release/CopyPath"
if [[ ! -x "$BIN" ]]; then
  BIN=$(find "$ROOT/.build" -type f -name CopyPath -perm +111 | head -1)
fi
test -x "$BIN"

APP="$ROOT/dist/CopyPath.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/CopyPath"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
chmod +x "$APP/Contents/MacOS/CopyPath"
printf 'APPL????' > "$APP/Contents/PkgInfo"
find "$APP" -name '.DS_Store' -delete 2>/dev/null || true

if security find-identity -v -p codesigning 2>/dev/null | grep -q "WindowTile Signing"; then
  codesign --force --deep --sign "WindowTile Signing" --identifier "com.local.CopyPath" "$APP"
else
  codesign --force --deep --sign - --identifier "com.local.CopyPath" "$APP"
fi

echo "→ $APP"
du -sh "$APP" "$APP/Contents/MacOS/CopyPath"
