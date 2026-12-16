#!/usr/bin/env bash
# Simulate physical RAM and first login with an isolated home, no live services.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/config dir" XDG_STATE_HOME="$tmp/state"
export PATH="$tmp:$PWD/overlay/usr/local/bin:$PATH"
export XDG_CURRENT_DESKTOP=KDE
unset FASTOS_MEMORY_PROFILE PLASMA_PRELOAD_POLICY
sed "s|/proc/meminfo|$tmp/meminfo|" overlay/etc/xdg/plasma-workspace/env/fastos-memory.sh > "$tmp/profile.sh"
profile() {
    printf 'MemTotal: %s kB\nMemAvailable: 100 kB\n' "$1" > "$tmp/meminfo"
    sh -eu -c '. "$1"; printf "%s/%s" "$FASTOS_MEMORY_PROFILE" "${PLASMA_PRELOAD_POLICY:-default}"' sh "$tmp/profile.sh"
}
[[ $(profile 8074032) == light/none ]]
[[ $(profile 8388608) == light/none ]]
[[ $(profile 8388609) == normal/default ]]
[[ $(profile 16777216) == normal/default ]]
[[ $(profile 0) == normal/default ]]
[[ $(profile unknown) == normal/default ]]
[[ $(PLASMA_PRELOAD_POLICY=adaptive profile 8074032) == light/adaptive ]]
fastos memory normal
[[ $(profile 8074032) == normal/default ]]
fastos memory light
[[ $(profile 16777216) == light/none ]]
if fastos memory other 2>/dev/null; then exit 1; fi
if fastos memory light extra 2>/dev/null; then exit 1; fi
[[ $(profile 16777216) == light/none ]]
fastos memory auto
[[ $(profile 16777216) == normal/default && $(profile 8074032) == light/none ]]
FASTOS_MEMORY_PROFILE=light fastos memory | grep 'Nykyinen muistiprofiili   light'
sed -e "s|/usr/share/wallpapers/FastOS|$tmp|g" -e "s|/run/fastos-live|$tmp/live|g" \
    overlay/usr/local/bin/fastos-session > "$tmp/session"
touch "$tmp/aurora-hd.png"
for name in pgrep plasma-apply-colorscheme plasma-apply-wallpaperimage fastos-center; do
    printf '%s\n' '#!/bin/sh' 'echo "$0 $*" >> "$HOME/log"' > "$tmp/$name"
    chmod +x "$tmp/$name"
done
mkdir -p "$HOME"
FASTOS_MEMORY_PROFILE=light bash "$tmp/session"
grep -q 'aurora-hd.png' "$HOME/log"
if grep -q 'fastos-center' "$HOME/log"; then exit 1; fi
touch "$tmp/live"
FASTOS_MEMORY_PROFILE=light bash "$tmp/session"
grep -q 'fastos-center' "$HOME/log"
[[ $(grep -c 'wallpaperimage' "$HOME/log") == 1 ]]
rm "$tmp/live"
XDG_STATE_HOME="$tmp/normal" FASTOS_MEMORY_PROFILE=normal bash "$tmp/session"
grep -q 'aurora.png' "$HOME/log"
[[ $(grep -c 'fastos-center' "$HOME/log") == 2 ]]
# GNOME should start the installer UI on live media and never touch KDE settings.
: > "$HOME/log"
export XDG_CURRENT_DESKTOP=GNOME FASTOS_MEMORY_PROFILE=light
XDG_STATE_HOME="$tmp/gnome" bash "$tmp/session"
[[ ! -s $HOME/log ]]
touch "$tmp/live"
XDG_STATE_HOME="$tmp/gnome" bash "$tmp/session"
[[ $(wc -l < "$HOME/log") == 1 ]]
grep -q 'fastos-center' "$HOME/log"
sed "s|/etc/xdg/plasma-workspace/env/fastos-memory.sh|$tmp/profile.sh|" \
    overlay/etc/systemd/user-environment-generators/80-fastos-memory > "$tmp/generator"
[[ $(sh "$tmp/generator") == FASTOS_MEMORY_PROFILE=light ]]
python3 - "$tmp" <<'PY'
from pathlib import Path
import contextlib, io, runpy, sys
proc=Path(sys.argv[1])/'proc'
for i in range(1,8):
    folder=proc/str(i)
    folder.mkdir(parents=True)
    (folder/'comm').write_text(f'process{i}')
    (folder/'smaps_rollup').write_text(f'Rss: 99999 kB\nPss: {1024*i} kB\n')
(proc/'8').mkdir()
(proc/'8/comm').write_bytes(b'\xff')
users=runpy.run_path('overlay/usr/local/bin/fastos-perf')['memory_users']
users.__globals__['PROC']=proc
out=io.StringIO()
with contextlib.redirect_stdout(out):
    users()
rows=out.getvalue().strip().splitlines()[1:]
assert [line.split() for line in rows]==[[str(i),'MiB',str(i),f'process{i}'] for i in range(7,2,-1)]
PY
echo 'Memory and first login checks passed.'
