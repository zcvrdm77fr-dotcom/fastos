#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export PATH="$tmp:$PWD/overlay/usr/local/bin:$PATH"
cat > "$tmp/gamemoderun" <<'STUB'
#!/usr/bin/env bash
if [[ -n ${CHECK_ARENA:-} ]]; then echo "${MALLOC_ARENA_MAX:-unset}"; fi
printf '%s\n' "${MANGOHUD_CONFIG:-default}" "$@"
STUB
chmod +x "$tmp/gamemoderun"
unset MANGOHUD_CONFIG MALLOC_ARENA_MAX GLIBC_TUNABLES
for args in '--fps' '--fps 0 game' '--fps 9 game' '--fps 1000 game' '--fps 1x game' '--no-hud --stats game' '--no-hud --fps 60 game' '--bad game'; do
    if fastos game $args 2>/dev/null; then exit 1; fi
done
[[ $(fastos game --no-hud 'A game' -arg) == $'default\nA game\n-arg' ]]
[[ $(fastos game 'A game' --fps 42) == $'default\nmangohud\nA game\n--fps\n42' ]]
[[ $(MANGOHUD_CONFIG=position=top-right fastos game --fps 60 game) == $'position=top-right,fps_limit=60\nmangohud\ngame' ]]
[[ $(fastos game --stats --fps 144 -- game) == $'fps,frametime,frame_timing,cpu_stats,gpu_stats,ram,vram,fps_limit=144\nmangohud\ngame' ]]
export CHECK_ARENA=1
[[ $(fastos game --low-ram --no-hud 'A game') == $'4\ndefault\nA game' ]]
[[ $(fastos game --low-ram --fps 60 game) == $'4\nfps_limit=60\nmangohud\ngame' ]]
[[ $(fastos game game --low-ram) == $'unset\ndefault\nmangohud\ngame\n--low-ram' ]]
[[ $(MALLOC_ARENA_MAX=2 fastos game --low-ram game) == $'2\ndefault\nmangohud\ngame' ]]
[[ $(GLIBC_TUNABLES=glibc.malloc.arena_max=3 fastos game --low-ram game) == $'unset\ndefault\nmangohud\ngame' ]]
if fastos perf 601 2>/dev/null; then exit 1; fi
fastos perf | grep 'RAM käytettävissä'
echo 'Game and monitoring checks passed.'
