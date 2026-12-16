#!/bin/sh
# Sourced before Plasma starts. Keep this POSIX and do not change shell options.
_fastos_profile=auto
_fastos_pref=${XDG_CONFIG_HOME:-"$HOME/.config"}/fastos/memory
if [ -r "$_fastos_pref" ]; then
    read -r _fastos_profile < "$_fastos_pref" || _fastos_profile=auto
fi
case $_fastos_profile in
    light|normal) ;;
    *)
        _fastos_profile=normal
        if awk '$1 == "MemTotal:" && $2 ~ /^[0-9]+$/ && $2 > 0 && $2 <= 8388608 && $3 == "kB" {small=1}
                END {exit !small}' /proc/meminfo; then
            _fastos_profile=light
        fi ;;
esac
export FASTOS_MEMORY_PROFILE="$_fastos_profile"
if [ "$_fastos_profile" = light ] && [ -z "${PLASMA_PRELOAD_POLICY+x}" ]; then
    export PLASMA_PRELOAD_POLICY=none
fi
unset _fastos_profile _fastos_pref
