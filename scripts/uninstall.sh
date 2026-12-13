#!/bin/bash
set -euo pipefail
app="$HOME/Applications/FinderNewFile.app"
if [[ ! -e "$app" ]]; then echo "没有找到已安装的 FinderNewFile。"; exit 0; fi
if [[ -L "$app" || "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist")" != local.findernewfile.demo ]]; then
    echo "应用标识不匹配，已停止卸载。" >&2
    exit 1
fi
pluginkit -e ignore -i local.findernewfile.demo.menu || true
pluginkit -r "$app/Contents/PlugIns/Menu.appex" || true
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "$app" || true
mv "$app" "$HOME/.Trash/FinderNewFile-$(uuidgen).app"
echo "已将 FinderNewFile 移到废纸篓。已创建的文件保留在原处。"
