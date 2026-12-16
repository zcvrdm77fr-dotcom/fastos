#!/usr/bin/env bash
# Maintainer tool. The ISO build uses the checked-in archive offline.
set -euo pipefail
umask 022
src=$(realpath "${1:?Pass a MacTahoe-kde checkout}")
out=$(dirname "$(realpath "$0")")/MacTahoe-KDE-Dark.tar.xz
rev=cbf6a1f71b591d143184855d62f6272ce533e7c3
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/src" "$work/share"
git -C "$src" archive "$rev" | tar -xf - -C "$work/src"
cd "$work/src"
share=$work/share
name=MacTahoe-Dark
id=com.github.vinceliuice.$name
look=$share/plasma/look-and-feel/$id
style=$share/plasma/desktoptheme/$name
deco=$share/aurorae/themes/$name
kv=$share/Kvantum/MacTahoeDark
licenses=$share/licenses/MacTahoe-KDE
mkdir -p "$look/contents" "$style" "$deco" "$kv" "$licenses" "$share/color-schemes"
cp LICENSE AUTHORS "$licenses/"
cp "${GPL3_TEXT:-/usr/share/common-licenses/GPL-3}" "$licenses/GPL-3"
cp color-schemes/MacTahoeDark.colors "$share/color-schemes/"
cp -r plasma/desktoptheme/"$name"/. plasma/desktoptheme/icons "$style/"
cp -r "plasma/look-and-feel/$id/contents/layouts" "$look/contents/"
cp "plasma/look-and-feel/$id/contents/defaults" "$look/contents/"
cp aurorae/"$name"/*.svg aurorae/icons-Dark/*.svg "$deco/"
cp aurorae/Darkrc "$deco/${name}rc"
sed "s/theme_name/$name/g" aurorae/metadata.json > "$deco/metadata.json"
cp Kvantum/MacTahoe/MacTahoeDark.{kvconfig,svg} "$kv/"

# Only reference components installed by FastOS. Preserve its wallpaper and
# keep the native Plasma dock instead of introducing a separate process.
python3 - "plasma/look-and-feel/$id/metadata.json" "$look/metadata.json" <<'PY'
import json,sys
from pathlib import Path
data=json.loads(Path(sys.argv[1]).read_text())
data.pop('X-KPackage-Dependencies',None)
Path(sys.argv[2]).write_text(json.dumps(data,indent=4)+'\n')
PY
sed -i -e 's/^cursorTheme=.*/cursorTheme=breeze_cursors/' -e 's/^Theme=.*/Theme=breeze-dark/' \
       -e 's/^widgetStyle=.*/widgetStyle=kvantum/' "$look/contents/defaults"
sed -i '/^\[Wallpaper\]/,/^$/d' "$style/plasmarc" "$style/metadata.desktop"
sed -i -e 's/^blurring=true/blurring=false/' -e 's/^popup_blurring=true/popup_blurring=false/' "$kv/MacTahoeDark.kvconfig"
sed -i -e '/^panel.location = "top"/a panel.floating = false' \
       -e '/^bpanel.location = "bottom"/a bpanel.alignment = "center"\nbpanel.floating = true' \
       -e '/"applications:systemsettings.desktop",/a\    "applications:fastos.desktop",' \
       "$look/contents/layouts/org.kde.plasma.desktop-layout.js"
printf '%s\n' "FastOS changes, 2026-12-16. Source https://github.com/vinceliuice/MacTahoe-kde at $rev" \
    'Dark subset with offline defaults, Breeze icons and cursor, no blur, native panel and dock with FastOS launcher.' > "$licenses/CHANGES"
tar --sort=name --mtime=@0 --owner=0 --group=0 -C "$share" -cJf "$out" Kvantum aurorae color-schemes licenses plasma
sha256sum "$out"
