#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
tmp=$(mktemp -d "$PWD/build/.compile.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
app="$tmp/FinderNewFile.app"
ext="$app/Contents/PlugIns/Menu.appex"
mkdir -p "$app/Contents/"{MacOS,Resources} "$ext/Contents/"{MacOS,Resources}
cp Templates/Blank.* "$app/Contents/Resources/"
cp Templates/Blank.* "$ext/Contents/Resources/"

# Generate only in the build directory. Both targets use the same identifiers.
scheme="findernewfile-$(uuidgen | tr '[:upper:]' '[:lower:]')"
request_id=$(uuidgen | tr '[:upper:]' '[:lower:]')
printf '#define RequestScheme @"%s"\n#define RequestID @"%s"\n' "$scheme" "$request_id" > "$tmp/BuildConfig.h"
sed "s/__SCHEME__/$scheme/g" Config/Host.plist > "$app/Contents/Info.plist"
cp Config/Menu.plist "$ext/Contents/Info.plist"
plutil -lint "$app/Contents/Info.plist" "$ext/Contents/Info.plist" Config/Menu.entitlements

clang=$(xcrun --find clang)
sdk=$(xcrun --sdk macosx --show-sdk-path)
# Some CLT installations have a newer preview SDK incompatible with the linker.
for candidate in "$sdk" "$(dirname "$sdk")/MacOSX.sdk"; do
    if printf 'int main(void){return 0;}\n' | "$clang" -isysroot "$candidate" -x c - -o "$tmp/probe" 2>"$tmp/probe.log"; then
        sdk="$candidate"
        break
    fi
done
if [[ ! -x "$tmp/probe" ]]; then cat "$tmp/probe.log" >&2; exit 1; fi
echo "SDK: $sdk"
flags=(-isysroot "$sdk" -mmacosx-version-min=13.0 -fobjc-arc -Wall -Wextra -I Sources -I "$tmp")
"$clang" "${flags[@]}" Sources/Common.m Sources/Host.m -framework Cocoa -framework FinderSync \
    -o "$app/Contents/MacOS/FinderNewFile"
"$clang" "${flags[@]}" Sources/Common.m Sources/Menu.m -framework Cocoa -framework FinderSync \
    -e _NSExtensionMain -o "$ext/Contents/MacOS/Menu"
"$clang" "${flags[@]}" Sources/Common.m Tests/Smoke.m -framework Foundation -o "$tmp/smoke"
"$tmp/smoke" "$app/Contents/Resources" "$tmp"

codesign --force --sign - --entitlements Config/Menu.entitlements "$ext"
codesign --force --sign - "$app"
codesign --verify --deep --strict --verbose "$app"
rm -rf build/FinderNewFile.app
mv "$app" build/
echo "已构建 build/FinderNewFile.app"
