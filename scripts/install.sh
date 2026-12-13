#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
app="$HOME/Applications/FinderNewFile.app"
ext="$app/Contents/PlugIns/Menu.appex"
id=local.findernewfile.demo.menu
register=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
if [[ -e "$app" || -L "$app" ]]; then
    echo "目标已存在。若要更新此 Demo，请先运行 bash scripts/uninstall.sh。" >&2
    exit 1
fi
bash scripts/build.sh
mkdir -p "$HOME/Applications"
mv build/FinderNewFile.app "$app"
codesign --verify --deep --strict "$app"
"$register" -f "$app"
pluginkit -a "$ext"
pluginkit -e use -i "$id"
pluginkit -m -v -i "$id"
echo "已安装 $app。若菜单未出现，请打开应用，点击「管理扩展」。"
