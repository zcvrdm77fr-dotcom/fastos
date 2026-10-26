#!/usr/bin/env bash
#
# build-fastos-iso.sh - rakentaa FASTOS-distron asennus-ISO:n
#
#   Pohja:      Debian 13 "trixie" (+ trixie-backports: Hyprland)
#   Työpöytä:   Hyprland, neon-liila (Waybar, Wofi, Kitty, Mako)
#   Mukana:     equalizer (EasyEffects, 8 presetiä), cava-visualisoija,
#               ikkunanapit [-][□][×] (hyprbars, varalla Waybar-napit)
#   Asennin:    Calamares (live-tilassa Super+I tai Waybarin "INSTALL FASTOS")
#   Laitteisto: AMD (RX 580 / Ryzen) - firmware-amd-graphics + mikrokoodit
#
# Aja Debianissa (debian:trixie-kontti tai Debian-VM) rootina:
#   ./build-fastos-iso.sh
# Dockerilla (esim. Mintissä):
#   docker run --rm -it --privileged -v "$PWD":/out -e OUTDIR=/out \
#       debian:trixie /out/build-fastos-iso.sh
#
# Ympäristömuuttujat: WORKDIR, OUTDIR, FASTOS_VERSION
#   FASTOS_DRYRUN=1  -> vain luo asetustiedostot (ei asenna/rakenna), testaukseen
#
# Live-käyttäjä: fastos / salasana: live

set -euo pipefail

FASTOS_VERSION="${FASTOS_VERSION:-1.0}"
WORKDIR="${WORKDIR:-/var/tmp/fastos-iso}"
OUTDIR="$(realpath -m "${OUTDIR:-$PWD}")"
DRYRUN="${FASTOS_DRYRUN:-0}"

log()  { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }

if [[ $DRYRUN -ne 1 && $EUID -ne 0 ]]; then
  echo "Aja rootina: sudo $0" >&2
  exit 1
fi
mkdir -p "$OUTDIR"

### 1. Rakennustyökalut ####################################################
if [[ $DRYRUN -ne 1 ]]; then
  log "Asennetaan rakennustyökalut"
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y --no-install-recommends \
    live-build debootstrap debian-archive-keyring squashfs-tools xorriso \
    mtools dosfstools isolinux syslinux-common grub-efi-amd64-bin grub-pc-bin \
    librsvg2-bin python3 ca-certificates gnupg cpio zstd rsync
fi

rm -rf "$WORKDIR"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

### 2. live-build -asetukset ###############################################
log "live-build-asetukset"
if [[ $DRYRUN -ne 1 ]]; then
  lb config \
    --distribution trixie \
    --architectures amd64 \
    --archive-areas "main contrib non-free non-free-firmware" \
    --binary-images iso-hybrid \
    --iso-application "FASTOS" \
    --iso-volume "FASTOS" \
    --iso-publisher "FASTOS" \
    --image-name "fastos" \
    --chroot-squashfs-compression-type zstd \
    --memtest none \
    --apt-indices false \
    --bootappend-live "boot=live components quiet nowatchdog locales=fi_FI.UTF-8 keyboard-layouts=fi timezone=Europe/Helsinki hostname=fastos username=fastos"
else
  mkdir -p config
fi

# trixie-backports: sekä rakennuksen aikana että valmiissa järjestelmässä
mkdir -p config/archives
echo "deb http://deb.debian.org/debian trixie-backports main contrib non-free non-free-firmware" \
  > config/archives/trixie-backports.list.chroot
cp config/archives/trixie-backports.list.chroot config/archives/trixie-backports.list.binary

### 3. Pakettilista (trixie main/contrib/non-free-firmware) ################
mkdir -p config/package-lists
cat > config/package-lists/fastos.list.chroot <<'EOF'
# --- Laitteisto: AMD-grafiikka (RX 580), mikrokoodit ---
firmware-amd-graphics
firmware-linux
firmware-misc-nonfree
amd64-microcode
intel-microcode
mesa-vulkan-drivers
mesa-va-drivers
libgl1-mesa-dri
vulkan-tools
xwayland

# --- Kirjautuminen ja Wayland-työkalut ---
sddm
waybar
wofi
kitty
mako-notifier
swaybg
grim
slurp
wl-clipboard
libnotify-bin
jq
xdg-desktop-portal-gtk
xdg-utils
polkitd
pkexec

# --- Verkko, ääni, bluetooth ---
network-manager
network-manager-gnome
bluez
pipewire
pipewire-pulse
pipewire-alsa
wireplumber
pavucontrol
playerctl
easyeffects
lsp-plugins-lv2
cava

# --- Sovellukset ---
firefox-esr
firefox-esr-l10n-fi
thunar
gvfs
file-roller

# --- Fontit ---
fonts-jetbrains-mono
fonts-noto-core
fonts-noto-color-emoji
fonts-font-awesome

# --- Asennin ja bootloader (UEFI + dual boot -tunnistus) ---
calamares
calamares-settings-debian
grub-efi-amd64
grub-efi-amd64-signed
shim-signed
efibootmgr
os-prober
ntfs-3g
cryptsetup

# --- Nopeus ---
zram-tools
earlyoom

# --- Perustyökalut ---
sudo
locales
git
curl
htop
nano
EOF

### 4. Taustakuvat (piirretään isäntäkoneella) ##############################
INC="config/includes.chroot"
WALL="$INC/usr/share/backgrounds/fastos"
mkdir -p "$WALL"
log "Taustakuvat"

make_wall() {   # NIMI ACCENT_A ACCENT_B TAUSTA_1 TAUSTA_2
  local name="$1" a="$2" b="$3" bg1="$4" bg2="$5"
  local svg; svg="$(mktemp --suffix=.svg)"
  cat > "$svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="3840" height="2160" viewBox="0 0 3840 2160">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="$bg1"/><stop offset="1" stop-color="$bg2"/>
    </linearGradient>
    <radialGradient id="gA" cx="0.15" cy="0.2" r="0.6">
      <stop offset="0" stop-color="$a" stop-opacity="0.75"/><stop offset="1" stop-color="$a" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="gB" cx="0.9" cy="0.85" r="0.65">
      <stop offset="0" stop-color="$b" stop-opacity="0.70"/><stop offset="1" stop-color="$b" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="sA" x1="0" x2="1" y1="0" y2="0">
      <stop offset="0" stop-color="$a" stop-opacity="0"/><stop offset="1" stop-color="$a" stop-opacity="1"/>
    </linearGradient>
    <linearGradient id="sB" x1="0" x2="1" y1="0" y2="0">
      <stop offset="0" stop-color="$b" stop-opacity="0"/><stop offset="1" stop-color="$b" stop-opacity="1"/>
    </linearGradient>
  </defs>
  <rect width="3840" height="2160" fill="url(#bg)"/>
  <rect width="3840" height="2160" fill="url(#gA)"/>
  <rect width="3840" height="2160" fill="url(#gB)"/>
  <g transform="skewX(-20)">
    <rect x="300"  y="420"  width="1500" height="12" fill="url(#sA)"/>
    <rect x="900"  y="560"  width="2100" height="7"  fill="url(#sA)"/>
    <rect x="100"  y="700"  width="1200" height="10" fill="url(#sB)"/>
    <rect x="1500" y="820"  width="1700" height="6"  fill="url(#sA)"/>
    <rect x="600"  y="1400" width="1900" height="8"  fill="url(#sB)"/>
    <rect x="1300" y="1520" width="2200" height="12" fill="url(#sB)"/>
    <rect x="200"  y="1640" width="1400" height="7"  fill="url(#sA)"/>
    <rect x="1800" y="1760" width="1600" height="10" fill="url(#sB)"/>
  </g>
  <g fill="$b" opacity="0.85">
    <rect x="1320" y="1880" width="60" height="120"/><rect x="1400" y="1820" width="60" height="180"/>
    <rect x="1480" y="1860" width="60" height="140"/><rect x="1560" y="1780" width="60" height="220"/>
    <rect x="1640" y="1730" width="60" height="270"/><rect x="1720" y="1800" width="60" height="200"/>
    <rect x="1800" y="1700" width="60" height="300"/><rect x="1880" y="1760" width="60" height="240"/>
    <rect x="1960" y="1690" width="60" height="310"/><rect x="2040" y="1790" width="60" height="210"/>
    <rect x="2120" y="1840" width="60" height="160"/><rect x="2200" y="1800" width="60" height="200"/>
    <rect x="2280" y="1870" width="60" height="130"/><rect x="2360" y="1830" width="60" height="170"/>
    <rect x="2440" y="1890" width="60" height="110"/>
  </g>
  <text x="1920" y="1100" text-anchor="middle"
        font-family="DejaVu Sans, Noto Sans, sans-serif"
        font-size="360" font-weight="800" letter-spacing="40" fill="#ffffff" fill-opacity="0.97">FASTOS</text>
</svg>
EOF
  rsvg-convert -w 3840 -h 2160 "$svg" -o "$WALL/fastos-$name.png"
  rm -f "$svg"
  echo "  ok  fastos-$name.png"
}
make_wall neon-purple "#b026ff" "#ff2bd6" "#07010f" "#160430"
make_wall neon-violet "#9d4dff" "#00e5ff" "#05030f" "#120a35"

### 5. Equalizer-presetit (EasyEffects, 10 kaistaa) #########################
log "EQ-presetit"
# EasyEffectsin preset-kansio vaihtelee versioittain -> molemmat paikat
EE1="$INC/etc/skel/.config/easyeffects/output"
EE2="$INC/etc/skel/.local/share/easyeffects/output"
mkdir -p "$EE1" "$EE2"
python3 - "$EE1" "$EE2" <<'PY'
import json, os, sys
dirs = sys.argv[1:]
freqs = [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
presets = {
  "FASTOS Flat":      [ 0,  0,  0,  0,  0,  0,  0,  0,  0,  0],
  "FASTOS Bass":      [ 6,  5,  4,  2,  0,  0,  0,  0,  0,  0],
  "FASTOS Treble":    [ 0,  0,  0,  0,  0,  2,  3,  5,  6,  6],
  "FASTOS Vocal":     [-2, -3, -3,  1,  3,  3,  3,  2,  0, -1],
  "FASTOS Pop":       [-1,  2,  4,  5,  3,  0, -1, -1, -2, -2],
  "FASTOS Rock":      [ 5,  3,  2, -1, -2, -1,  1,  3,  4,  5],
  "FASTOS Jazz":      [ 3,  2,  1,  2, -2, -2,  0,  1,  2,  3],
  "FASTOS Classical": [ 0,  0,  0,  0,  0,  0, -2, -3, -3, -4],
}
def chan(g):
    return {f"band{i}": {"type": "Bell", "mode": "RLC (BT)", "slope": "x1",
                         "solo": False, "mute": False, "gain": float(x),
                         "frequency": float(f), "q": 1.41, "width": 4.0}
            for i, (f, x) in enumerate(zip(freqs, g))}
for name, g in presets.items():
    eq = {"bypass": False, "input-gain": 0.0,
          "output-gain": 0.0 - round(max(max(g), 0) * 0.5, 1),
          "mode": "IIR", "split-channels": False, "balance": 0.0,
          "pitch-left": 0.0, "pitch-right": 0.0, "num-bands": 10,
          "left": chan(g), "right": chan(g)}
    data = {"output": {"blocklist": [], "equalizer#0": eq,
                       "plugins_order": ["equalizer#0"]}}
    for d in dirs:
        with open(os.path.join(d, name + ".json"), "w") as fh:
            json.dump(data, fh, indent=2)
print("  8 presetiä")
PY

### 6. Komennot (/usr/local/bin) ###########################################
log "FASTOS-komennot"
BIN="$INC/usr/local/bin"
mkdir -p "$BIN"

cat > "$BIN/fastos-session-start" <<'EOF'
#!/usr/bin/env bash
# Käynnistyy Hyprlandin mukana (exec-once)
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE 2>/dev/null

# Näppäimistöasettelu järjestelmän asetuksista (Calamares / live)
if [ -r /etc/default/keyboard ]; then
  . /etc/default/keyboard
  [ -n "${XKBLAYOUT:-}" ]  && hyprctl keyword input:kb_layout  "$XKBLAYOUT"  >/dev/null
  [ -n "${XKBVARIANT:-}" ] && hyprctl keyword input:kb_variant "$XKBVARIANT" >/dev/null
fi

swaybg -i /usr/share/backgrounds/fastos/fastos-neon-purple.png -m fill &
mako &
nm-applet --indicator &
sleep 1

# Jos hyprbars ei latautunut, Waybar saa omat ikkunanapit
if hyprctl plugins list 2>/dev/null | grep -qi bars || hyprctl plugin list 2>/dev/null | grep -qi bars; then
  CFG=config.jsonc
else
  CFG=config-buttons.jsonc
fi
exec waybar -c "$HOME/.config/waybar/$CFG" -s "$HOME/.config/waybar/style.css"
EOF

cat > "$BIN/fastos-minimize" <<'EOF'
#!/usr/bin/env bash
# Piilottaa aktiivisen ikkunan (special:minimized-työtila)
hyprctl dispatch movetoworkspacesilent special:minimized
EOF

cat > "$BIN/fastos-restore" <<'EOF'
#!/usr/bin/env bash
# Palauttaa minimoidun ikkunan. Useita -> valikko (wofi), yksi -> suoraan.
ws=$(hyprctl activeworkspace -j | jq -r '.id')
mapfile -t lines < <(hyprctl clients -j | jq -r \
  '.[] | select(.workspace.name=="special:minimized") | "\(.class) - \(.title)\t\(.address)"')
if [[ ${#lines[@]} -eq 0 ]]; then
  notify-send "FASTOS" "Ei minimoituja ikkunoita"; exit 0
fi
if [[ ${#lines[@]} -gt 1 ]] && command -v wofi >/dev/null; then
  pick=$(printf '%s\n' "${lines[@]}" | cut -f1 | wofi --dmenu -i -p "Palauta" )
  [[ -n "$pick" ]] || exit 0
  addr=""
  for l in "${lines[@]}"; do
    [[ "$(printf '%s' "$l" | cut -f1)" == "$pick" ]] && addr=$(printf '%s' "$l" | cut -f2) && break
  done
  [[ -n "$addr" ]] || exit 0
else
  addr=$(printf '%s' "${lines[-1]}" | cut -f2)
fi
hyprctl dispatch movetoworkspace "$ws,address:$addr"
hyprctl dispatch focuswindow "address:$addr"
EOF

cat > "$BIN/fastos-eq" <<'EOF'
#!/usr/bin/env bash
# fastos-eq          -> presetivalikko
# fastos-eq gui      -> EasyEffects (liukusäätimet)
# fastos-eq Rock     -> lataa preset suoraan
PRESETS=("Flat" "Bass" "Treble" "Vocal" "Pop" "Rock" "Jazz" "Classical")
pgrep -x easyeffects >/dev/null || { easyeffects --gapplication-service >/dev/null 2>&1 & sleep 2; }
case "${1:-menu}" in
  gui) exec easyeffects ;;
  menu)
    pick=$(printf '%s\n' "${PRESETS[@]}" | wofi --dmenu -i -p "EQ")
    [[ -n "${pick:-}" ]] || exit 0
    easyeffects -l "FASTOS $pick"
    notify-send "FASTOS EQ" "$pick" ;;
  *) easyeffects -l "FASTOS $1" ;;
esac
EOF

cat > "$BIN/fastos-viz" <<'EOF'
#!/usr/bin/env bash
exec kitty --class fastos-viz -e cava
EOF

cat > "$BIN/fastos-install" <<'EOF'
#!/usr/bin/env bash
# Käynnistää asentimen (vain live-tilassa)
if ! grep -q 'boot=live' /proc/cmdline; then
  notify-send "FASTOS" "Asennin toimii vain live-tilassa"; exit 0
fi
sudo -E calamares || sudo -E env QT_QPA_PLATFORM=xcb calamares
EOF

cat > "$BIN/fastos-live-badge" <<'EOF'
#!/bin/sh
# Waybar-moduuli: näkyy vain live-tilassa
if grep -q 'boot=live' /proc/cmdline; then
  printf '{"text":"INSTALL FASTOS","tooltip":"Asenna FASTOS koneelle (Super+I)"}\n'
else
  printf '{"text":""}\n'
fi
EOF
chmod +x "$BIN"/*

### 7. Käyttäjän asetukset (/etc/skel) #####################################
log "Hyprland-, Waybar-, Kitty-, Wofi-, Mako-, Cava- ja Fastfetch-asetukset"
SKEL="$INC/etc/skel/.config"
mkdir -p "$SKEL"/{hypr,waybar,kitty,wofi,mako,cava,fastfetch,gtk-3.0,gtk-4.0}
mkdir -p "$INC/usr/share/fastos"

# ---------- Hyprland ----------
cat > "$SKEL/hypr/hyprland.conf" <<'EOF'
# FASTOS - Hyprland (neon-liila)
# Huom: Hyprland 0.55+ suosii Lua-asetuksia; tämä hyprlang-tiedosto toimii
# toistaiseksi. Muunnos myöhemmin: hyprconf2lua (pip install hyprconf2lua)

monitor = , preferred, auto, 1

$mod = SUPER
$term = kitty
$menu = wofi --show drun
$files = thunar
$browser = firefox-esr

env = XCURSOR_SIZE,24
env = MOZ_ENABLE_WAYLAND,1

exec-once = /usr/local/bin/fastos-session-start

# Ikkunapalkit ja napit (hyprbars, jos saatavilla)
source = ~/.config/hypr/hyprbars.conf

general {
    gaps_in = 5
    gaps_out = 12
    border_size = 2
    col.active_border = rgba(b026ffff) rgba(ff2bd6ff) 45deg
    col.inactive_border = rgba(2a1250aa)
    layout = dwindle
    resize_on_border = true
}

decoration {
    rounding = 12
    inactive_opacity = 0.95
    blur {
        enabled = true
        size = 6
        passes = 3
    }
    shadow {
        enabled = true
        range = 24
        render_power = 3
        color = rgba(b026ff66)
    }
}

animations {
    enabled = true
    bezier = fast, 0.05, 0.9, 0.1, 1.0
    animation = windows, 1, 3, fast, popin 85%
    animation = fade, 1, 3, fast
    animation = workspaces, 1, 4, fast, slide
    animation = border, 1, 6, default
}

dwindle {
    pseudotile = true
    preserve_split = true
}

input {
    kb_layout = fi
    follow_mouse = 1
    sensitivity = 0
    touchpad {
        natural_scroll = true
    }
}

misc {
    disable_hyprland_logo = true
    disable_splash_rendering = true
    force_default_wallpaper = 0
}

# --- Pikanäppäimet ---
bind = $mod, RETURN, exec, $term
bind = $mod, D, exec, $menu
bind = $mod, Q, killactive,
bind = $mod, E, exec, $files
bind = $mod, B, exec, $browser
bind = $mod, F, fullscreen, 0
bind = $mod, V, togglefloating,
bind = $mod, I, exec, /usr/local/bin/fastos-install
bind = $mod SHIFT, E, exit,
bind = $mod SHIFT, S, exec, grim -g "$(slurp)" - | wl-copy
bind = , Print, exec, grim - | wl-copy

bind = $mod, left,  movefocus, l
bind = $mod, right, movefocus, r
bind = $mod, up,    movefocus, u
bind = $mod, down,  movefocus, d

# FASTOS: minimointi, equalizer, visualisoija
bind = $mod, F8, exec, /usr/local/bin/fastos-minimize
bind = $mod SHIFT, F8, exec, /usr/local/bin/fastos-restore
bind = $mod, F9, exec, /usr/local/bin/fastos-viz
bind = $mod, F10, exec, /usr/local/bin/fastos-eq
bind = $mod SHIFT, F10, exec, /usr/local/bin/fastos-eq gui

# Äänenvoimakkuus ja media
bindel = , XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+
bindel = , XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
bindl  = , XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
bindl  = , XF86AudioPlay, exec, playerctl play-pause
bindl  = , XF86AudioNext, exec, playerctl next
bindl  = , XF86AudioPrev, exec, playerctl previous

# Hiiri: Super + vasen = siirrä, Super + oikea = muuta kokoa
bindm = $mod, mouse:272, movewindow
bindm = $mod, mouse:273, resizewindow

# Työtilat
EOF
for i in 1 2 3 4 5 6 7 8 9; do
  printf 'bind = $mod, %s, workspace, %s\nbind = $mod SHIFT, %s, movetoworkspace, %s\n' "$i" "$i" "$i" "$i" >> "$SKEL/hypr/hyprland.conf"
done

# hyprbars-mallipohja (hook täyttää polun, jos liitännäinen on asennettu)
cat > "$INC/usr/share/fastos/hyprbars.conf.in" <<'EOF'
# FASTOS - ikkunapalkit ja napit: [ - ] [ □ ] [ × ]
plugin = @SO@

plugin {
    hyprbars {
        bar_height = 28
        bar_color = rgba(12051cee)
        col.text = rgb(f5e9ff)
        bar_text_size = 11
        bar_title_enabled = true
        bar_part_of_window = true
        bar_precedence_over_border = true
        bar_padding = 10
        bar_button_padding = 8
        bar_buttons_alignment = right
        icon_on_hover = false

        hyprbars-button = rgb(ff2bd6), 16, ×, hyprctl dispatch killactive
        hyprbars-button = rgb(9d4dff), 16, □, hyprctl dispatch fullscreen 1
        hyprbars-button = rgb(38bdf8), 16, −, /usr/local/bin/fastos-minimize
    }
}
EOF

# ---------- Waybar ----------
cat > "$SKEL/waybar/config.jsonc" <<'EOF'
{
  "layer": "top",
  "position": "top",
  "height": 34,
  "spacing": 6,
  "modules-left": ["custom/live", "hyprland/workspaces", "hyprland/window"],
  "modules-center": ["clock"],
  "modules-right": ["custom/viz", "custom/eq", "cpu", "memory", "pulseaudio", "network", "tray"],

  "hyprland/workspaces": { "format": "{id}", "on-click": "activate" },
  "hyprland/window": { "max-length": 50, "separate-outputs": true },
  "clock": { "format": "{:%H:%M  %a %d.%m.}", "tooltip-format": "{:%A %d.%m.%Y}" },
  "cpu": { "format": "CPU {usage}%", "interval": 2 },
  "memory": { "format": "RAM {used:0.1f}G", "interval": 5 },
  "pulseaudio": {
    "format": "♪ {volume}%",
    "format-muted": "♪ mute",
    "on-click": "pavucontrol",
    "on-click-right": "/usr/local/bin/fastos-eq"
  },
  "network": {
    "format-wifi": "WiFi {signalStrength}%",
    "format-ethernet": "LAN",
    "format-disconnected": "offline",
    "tooltip-format": "{ifname}  {ipaddr}"
  },
  "tray": { "spacing": 8 },
  "custom/eq": {
    "format": "EQ",
    "tooltip-format": "Equalizer: klikkaa = presetit, oikea = liukusäätimet",
    "on-click": "/usr/local/bin/fastos-eq",
    "on-click-right": "/usr/local/bin/fastos-eq gui"
  },
  "custom/viz": {
    "format": "▮▮▮",
    "tooltip-format": "Visualisoija",
    "on-click": "/usr/local/bin/fastos-viz"
  },
  "custom/live": {
    "exec": "/usr/local/bin/fastos-live-badge",
    "return-type": "json",
    "interval": "once",
    "on-click": "/usr/local/bin/fastos-install"
  }
}
EOF

# Varakonfigi: omat ikkunanapit Waybariin, jos hyprbars ei ole käytössä
python3 - "$SKEL/waybar" <<'PY'
import json, sys, os
d = sys.argv[1]
cfg = json.load(open(os.path.join(d, "config.jsonc")))
cfg["modules-right"] += ["custom/min", "custom/max", "custom/close"]
cfg["custom/min"]   = {"format": "−", "tooltip-format": "Pienennä", "on-click": "/usr/local/bin/fastos-minimize"}
cfg["custom/max"]   = {"format": "□", "tooltip-format": "Suurenna", "on-click": "hyprctl dispatch fullscreen 1"}
cfg["custom/close"] = {"format": "×", "tooltip-format": "Sulje",    "on-click": "hyprctl dispatch killactive"}
json.dump(cfg, open(os.path.join(d, "config-buttons.jsonc"), "w"), indent=2, ensure_ascii=False)
PY

cat > "$SKEL/waybar/style.css" <<'EOF'
* {
  font-family: "JetBrains Mono", "Noto Sans", sans-serif;
  font-size: 13px;
  border: none;
  border-radius: 0;
  min-height: 0;
}
window#waybar {
  background: rgba(12, 5, 28, 0.82);
  color: #f5e9ff;
  border-bottom: 2px solid #b026ff;
}
#workspaces button {
  padding: 0 10px;
  color: #b9a0e8;
  background: transparent;
}
#workspaces button.active {
  color: #ffffff;
  background: linear-gradient(90deg, #b026ff, #ff2bd6);
  border-radius: 8px;
}
#workspaces button:hover { background: rgba(176, 38, 255, 0.35); }
#window { color: #d9c2ff; padding: 0 12px; }
#clock, #cpu, #memory, #pulseaudio, #network, #tray,
#custom-eq, #custom-viz, #custom-live,
#custom-min, #custom-max, #custom-close {
  padding: 0 12px;
  margin: 4px 3px;
  border-radius: 10px;
  background: rgba(176, 38, 255, 0.16);
}
#clock { color: #ff2bd6; font-weight: bold; }
#custom-eq, #custom-viz { color: #d946ef; }
#custom-live { background: #b026ff; color: #ffffff; font-weight: bold; }
#custom-min:hover   { background: #38bdf8; color: #07010f; }
#custom-max:hover   { background: #9d4dff; color: #ffffff; }
#custom-close:hover { background: #ff2bd6; color: #ffffff; }
#pulseaudio.muted { color: #7a5aa6; }
tooltip { background: #12051c; border: 1px solid #b026ff; border-radius: 8px; }
EOF

# ---------- Kitty ----------
cat > "$SKEL/kitty/kitty.conf" <<'EOF'
font_family JetBrains Mono
font_size 11.5
background_opacity 0.88
window_padding_width 10
confirm_os_window_close 0
foreground #f5e9ff
background #0c051c
cursor #ff2bd6
selection_background #b026ff
color0  #1a0a33
color8  #4a2a80
color1  #ff2b6b
color9  #ff6b9b
color2  #3dffb0
color10 #7dffcf
color3  #ffd36b
color11 #ffe39b
color4  #9d4dff
color12 #c29bff
color5  #ff2bd6
color13 #ff7be8
color6  #38bdf8
color14 #8ad8ff
color7  #e6d6ff
color15 #ffffff
EOF

# ---------- Wofi ----------
cat > "$SKEL/wofi/config" <<'EOF'
show=drun
width=520
height=380
prompt=FASTOS
allow_images=false
insensitive=true
EOF
cat > "$SKEL/wofi/style.css" <<'EOF'
window {
  background-color: rgba(12, 5, 28, 0.94);
  border: 2px solid #b026ff;
  border-radius: 14px;
  font-family: "JetBrains Mono", sans-serif;
  color: #f5e9ff;
}
#input {
  margin: 10px;
  padding: 8px 12px;
  border-radius: 10px;
  border: 1px solid #b026ff;
  background-color: #1a0a33;
  color: #f5e9ff;
}
#inner-box, #outer-box, #scroll { background: transparent; border: none; }
#entry { padding: 8px 12px; margin: 0 10px; border-radius: 8px; }
#entry:selected { background: linear-gradient(90deg, #b026ff, #ff2bd6); color: #ffffff; }
#text { color: inherit; }
EOF

# ---------- Mako ----------
cat > "$SKEL/mako/config" <<'EOF'
background-color=#0c051ce6
text-color=#f5e9ff
border-color=#b026ff
border-size=2
border-radius=12
padding=12
default-timeout=5000
font=JetBrains Mono 11
EOF

# ---------- Cava (neon-liila) ----------
cat > "$SKEL/cava/config" <<'EOF'
[general]
framerate = 60
bars = 0
bar_width = 3
bar_spacing = 1

[input]
method = pulse
source = auto

[output]
method = noncurses
channels = stereo

[color]
gradient = 1
gradient_count = 6
gradient_color_1 = '#4c1d95'
gradient_color_2 = '#6d28d9'
gradient_color_3 = '#8b5cf6'
gradient_color_4 = '#b026ff'
gradient_color_5 = '#d946ef'
gradient_color_6 = '#ff2bd6'

[smoothing]
noise_reduction = 70
EOF

# ---------- Fastfetch ----------
cat > "$INC/usr/share/fastos/logo.txt" <<'EOF'
$1 _____ _    ____ _____ ___  ____  
$1|  ___/ \  / ___|_   _/ _ \/ ___| 
$1| |_ / _ \ \___ \ | || | | \___ \ 
$1|  _/ ___ \ ___) || || |_| |___) |
$1|_|/_/   \_\____/ |_| \___/|____/ 
EOF
cat > "$SKEL/fastfetch/config.jsonc" <<'EOF'
{
  "logo": {
    "type": "file",
    "source": "/usr/share/fastos/logo.txt",
    "color": { "1": "magenta" },
    "padding": { "top": 1, "right": 3 }
  },
  "modules": [
    "title", "separator",
    "os", "kernel", "uptime", "packages", "shell",
    "wm", "terminal", "cpu", "gpu", "memory", "disk",
    "break", "colors"
  ]
}
EOF

# ---------- GTK tumma teema ----------
for v in gtk-3.0 gtk-4.0; do
  cat > "$SKEL/$v/settings.ini" <<'EOF'
[Settings]
gtk-application-prefer-dark-theme=1
EOF
done

### 8. Kustomointihook (ajetaan chrootissa) ################################
log "Hook"
mkdir -p config/hooks/live
cat > config/hooks/live/0100-fastos.hook.chroot <<'HOOK_EOF'
#!/bin/sh
set -e
export DEBIAN_FRONTEND=noninteractive

### Hyprland trixie-backportsista ##########################################
apt-get update
# Pakollinen: jos tämä epäonnistuu, rakennus pysähtyy
apt-get install -y -t trixie-backports --no-install-recommends hyprland
# Valinnaiset: puuttuvat paketit eivät kaada rakennusta
for p in hyprland-plugin-hyprbars xdg-desktop-portal-hyprland fastfetch; do
  apt-get install -y -t trixie-backports --no-install-recommends "$p" \
    || echo "VALINNAINEN PAKETTI EI ASENTUNUT: $p"
done

# hyprbars: täytä liitännäisen polku, tai jätä pois
SKELH=/etc/skel/.config/hypr
SO="$(dpkg -L hyprland-plugin-hyprbars 2>/dev/null | grep -m1 '\.so$' || true)"
if [ -n "$SO" ]; then
  sed "s#@SO@#$SO#" /usr/share/fastos/hyprbars.conf.in > "$SKELH/hyprbars.conf"
  echo "hyprbars: $SO"
else
  echo "# hyprbars ei saatavilla - Waybar näyttää ikkunanapit" > "$SKELH/hyprbars.conf"
  echo "hyprbars: EI LÖYTYNYT (varakonfigi käytössä)"
fi
rm -f /usr/share/fastos/hyprbars.conf.in

### Brändäys ###############################################################
dpkg-divert --local --rename --add /usr/lib/os-release
cat > /usr/lib/os-release <<'EOF'
PRETTY_NAME="FASTOS 1.0"
NAME="FASTOS"
VERSION_ID="1.0"
VERSION="1.0 (Debian 13 pohjalla)"
VERSION_CODENAME=trixie
ID=fastos
ID_LIKE=debian
EOF
printf 'FASTOS 1.0 \\n \\l\n\n' > /etc/issue
echo 'FASTOS 1.0' > /etc/issue.net

# Calamares-asentimen brändäys (best effort)
for f in $(find /etc/calamares /usr/share/calamares -name branding.desc 2>/dev/null); do
  sed -i -E '/^(productName|shortProductName|versionedName|shortVersionedName|bootloaderEntryName):/ s/Debian( GNU\/Linux)?/FASTOS/g' "$f"
done
for f in $(find /etc/calamares -name bootloader.conf 2>/dev/null); do
  if grep -q '^efiBootloaderId:' "$f"; then
    sed -i -E 's/^efiBootloaderId:.*/efiBootloaderId: "FASTOS"/' "$f"
  else
    echo 'efiBootloaderId: "FASTOS"' >> "$f"
  fi
done

### GRUB (asennettu järjestelmä): Windows-tunnistus dual bootille ###########
mkdir -p /etc/default/grub.d
cat > /etc/default/grub.d/fastos.cfg <<'EOF'
GRUB_DISTRIBUTOR="FASTOS"
GRUB_CMDLINE_LINUX_DEFAULT="quiet nowatchdog"
GRUB_DISABLE_OS_PROBER=false
EOF

### Nopeusviritykset #######################################################
cat > /etc/default/zramswap <<'EOF'
ALGO=zstd
PERCENT=50
PRIORITY=100
EOF
cat > /etc/sysctl.d/99-fastos.conf <<'EOF'
vm.swappiness=100
vm.page-cluster=0
vm.vfs_cache_pressure=50
vm.dirty_background_ratio=5
vm.dirty_ratio=15
kernel.nmi_watchdog=0
EOF
mkdir -p /etc/systemd/journald.conf.d
printf '[Journal]\nSystemMaxUse=100M\n' > /etc/systemd/journald.conf.d/fastos.conf

### Palvelut ###############################################################
for s in sddm.service NetworkManager.service bluetooth.service zramswap.service earlyoom.service fstrim.timer; do
  systemctl enable "$s" || echo "ei voitu ottaa käyttöön: $s"
done
systemctl mask NetworkManager-wait-online.service || true
systemctl set-default graphical.target || true

# Live-tilan automaattinen kirjautuminen Hyprlandiin (vain boot=live)
cat > /etc/systemd/system/fastos-live-autologin.service <<'EOF'
[Unit]
Description=FASTOS live autologin (SDDM)
ConditionKernelCommandLine=boot=live
After=live-config.service
Before=display-manager.service

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'mkdir -p /etc/sddm.conf.d && printf "[Autologin]\nUser=fastos\nSession=hyprland.desktop\n" > /etc/sddm.conf.d/live-autologin.conf'

[Install]
WantedBy=graphical.target
EOF
systemctl enable fastos-live-autologin.service || true

### Kielet ##################################################################
sed -i -E 's/^# *(fi_FI\.UTF-8)/\1/; s/^# *(en_US\.UTF-8)/\1/' /etc/locale.gen
locale-gen || true
HOOK_EOF
chmod +x config/hooks/live/0100-fastos.hook.chroot

### 9. Rakennus ############################################################
if [[ $DRYRUN -eq 1 ]]; then
  log "DRYRUN: asetukset luotu hakemistoon $WORKDIR/config"
  exit 0
fi

log "Rakennetaan ISO (20-60 min, tarvitsee ~15 Gt tilaa)"
lb build 2>&1 | tee build.log

shopt -s nullglob
isos=(./*.iso)
if [[ ${#isos[@]} -eq 0 ]]; then
  echo "ISO:ta ei syntynyt - katso $WORKDIR/build.log" >&2
  exit 1
fi

FINAL="$OUTDIR/FASTOS-${FASTOS_VERSION}-amd64.iso"
mv "${isos[0]}" "$FINAL"
( cd "$OUTDIR" && sha256sum "$(basename "$FINAL")" | tee "$(basename "$FINAL").sha256" )

log "Valmis: $FINAL"
cat <<EOF
Kirjoita USB-tikulle (balenaEtcher tai: sudo dd if="$FINAL" of=/dev/sdX bs=4M status=progress)
Käynnistä tikulta (boot-valikko yleensä F11/F12/Del). Live-käyttäjä: fastos / live
Asenna: Super+I tai Waybarin "INSTALL FASTOS" -painike.
EOF
