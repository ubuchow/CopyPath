#!/bin/zsh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
"$ROOT/scripts/build.sh"

# Remove old Finder Sync / menubar remnants
pkill -x CopyPath 2>/dev/null || true
pkill -x CopyPathFinderSync 2>/dev/null || true
pluginkit -e ignore -i "com.local.CopyPath.FinderSync" 2>/dev/null || true
rm -rf "$HOME/Library/Services/复制文件路径.workflow" 2>/dev/null || true

mkdir -p "$HOME/Applications"
rm -rf "$HOME/Applications/CopyPath.app"
cp -R "$ROOT/dist/CopyPath.app" "$HOME/Applications/"
xattr -cr "$HOME/Applications/CopyPath.app" 2>/dev/null || true

APP="$HOME/Applications/CopyPath.app"

# Register Services
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
  -f "$APP" 2>/dev/null || true
/System/Library/CoreServices/pbs -flush 2>/dev/null || true

# Warm-start once so NSServices are published
open -g -a "$APP" 2>/dev/null || true
sleep 1
pkill -x CopyPath 2>/dev/null || true
/System/Library/CoreServices/pbs -flush 2>/dev/null || true

echo ""
echo "✓ 已安装 $APP（约 $(du -sh "$APP" | awk '{print $1}')，无后台进程）"
echo ""
echo "使用方法："
echo "  Finder / 桌面选中文件 → 右键 → 服务 → 复制文件路径"
echo ""
echo "若没有「复制文件路径」："
echo "  系统设置 → 键盘 → 键盘快捷键 → 服务"
echo "  → 文件和文件夹 → 勾选「复制文件路径」"
echo ""

open "x-apple.systempreferences:com.apple.Keyboard-Settings.extension" 2>/dev/null \
  || open "x-apple.systempreferences:com.apple.preference.keyboard?Shortcuts" 2>/dev/null \
  || true
