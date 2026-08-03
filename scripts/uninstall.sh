#!/bin/zsh
set -euo pipefail
pkill -x CopyPath 2>/dev/null || true
pkill -x CopyPathFinderSync 2>/dev/null || true
pluginkit -e ignore -i "com.local.CopyPath.FinderSync" 2>/dev/null || true
pluginkit -r "$HOME/Applications/CopyPath.app/Contents/PlugIns/CopyPathFinderSync.appex" 2>/dev/null || true
rm -rf "$HOME/Applications/CopyPath.app"
rm -rf "$HOME/Library/Services/复制文件路径.workflow" 2>/dev/null || true
/System/Library/CoreServices/pbs -flush 2>/dev/null || true
echo "✓ 已卸载 CopyPath"
