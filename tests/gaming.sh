#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export PATH="$tmp:$PWD/overlay/usr/local/bin:$PATH"
cat > "$tmp/gamemoderun" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "${MANGOHUD_CONFIG:-default}" "$@"
STUB
chmod +x "$tmp/gamemoderun"
unset MANGOHUD_CONFIG
for args in '--fps' '--fps 0 game' '--fps 9 game' '--fps 1000 game' '--fps 1x game' '--no-hud --stats game' '--no-hud --fps 60 game' '--bad game'; do
    if fastos game $args 2>/dev/null; then exit 1; fi
done
[[ $(fastos game --no-hud 'A game' -arg) == $'default\nA game\n-arg' ]]
[[ $(fastos game 'A game' --fps 42) == $'default\nmangohud\nA game\n--fps\n42' ]]
[[ $(MANGOHUD_CONFIG=position=top-right fastos game --fps 60 game) == $'position=top-right,fps_limit=60\nmangohud\ngame' ]]
[[ $(fastos game --stats --fps 144 -- game) == $'fps,frametime,frame_timing,cpu_stats,gpu_stats,ram,vram,fps_limit=144\nmangohud\ngame' ]]
if fastos perf 601 2>/dev/null; then exit 1; fi
fastos perf | grep 'RAM käytettävissä'
echo 'Game and monitoring checks passed.'
