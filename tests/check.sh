#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for script in build-fastos-iso.sh tests/*.sh live/usr/local/bin/* overlay/usr/local/bin/*; do
    if head -1 "$script" | grep -q bash; then bash -n "$script"; fi
done
PYTHONPYCACHEPREFIX=$tmp/compiled python3 -m py_compile overlay/usr/local/bin/fastos-{center,perf} scripts/*.py tests/*.py
source live/usr/local/bin/fastos-install
valid_user player1
for bad in root nobody '-f' 'user name' 'abc;id' ''; do
    if valid_user "$bad"; then exit 1; fi
done
mkdir -p "$tmp/empty/lost+found"
empty_root "$tmp/empty"
touch "$tmp/empty/.hidden"
if empty_root "$tmp/empty"; then exit 1; fi
rm "$tmp/empty/.hidden"
ln -s missing "$tmp/empty/broken"
if empty_root "$tmp/empty"; then exit 1; fi
if valid_partition /dev/null; then exit 1; fi
if bash overlay/usr/local/bin/fastos game; then exit 1; fi
if bash overlay/usr/local/bin/fastos gaming unknown; then exit 1; fi
if grep -E '(^|[[:space:]])(mkfs(\.[^ ]+)?|wipefs|parted|sgdisk|dd)[[:space:]]' live/usr/local/bin/fastos-install | grep -v '^#'; then exit 1; fi
fixture=$tmp/releng
mkdir -p "$fixture"/{airootfs/etc/systemd/system/multi-user.target.wants,efiboot/loader/entries,syslinux}
echo 'declare -A file_permissions=()' > "$fixture/profiledef.sh"
printf 'base\nlinux\ncloud-init\narchinstall\n' > "$fixture/packages.x86_64"
echo 'timeout 15' > "$fixture/efiboot/loader/loader.conf"
echo 'TIMEOUT 150' > "$fixture/syslinux/boot.cfg"
touch "$fixture/airootfs/etc/systemd/system/multi-user.target.wants/sshd.service"
echo 'title Arch Linux install medium' > "$fixture/efiboot/loader/entries/linux.conf"
touch "$tmp/keep"
FASTOS_DRYRUN=1 FASTOS_RELENG="${FASTOS_RELENG:-$fixture}" WORKDIR="$tmp" OUTDIR="$tmp/out" bash build-fastos-iso.sh
[[ -f $tmp/keep ]]
profiles=("$tmp"/fastos.*/profile)
profile=${profiles[0]}
root=$profile/airootfs
declare -A file_permissions=()
source "$profile/profiledef.sh"
[[ $iso_name == fastos && ${file_permissions[/etc/sudoers.d/10-fastos]} == 0:0:440 ]]
[[ -L $root/etc/systemd/system/display-manager.service ]]
[[ ! -L $root/etc/systemd/system/multi-user.target.wants/sshd.service ]]
[[ ! -e $root/etc/systemd/system/getty@tty1.service.d/autologin.conf ]]
[[ -z $(sort "$profile/packages.x86_64" | uniq -d) ]]
grep -qx 'timeout 3' "$profile/efiboot/loader/loader.conf"
if grep -Ex 'cloud-init|archinstall' "$profile/packages.x86_64"; then exit 1; fi
if [[ -f $root/etc/mkinitcpio.conf.d/archiso.conf ]]; then
    grep -qx 'COMPRESSION="zstd"' "$root/etc/mkinitcpio.conf.d/archiso.conf"
fi
grep -qx 'renice=4' "$root/etc/skel/.config/gamemode.ini"
grep -qx 'Indexing-Enabled=false' "$root/etc/skel/.config/baloofilerc"
bash tests/gaming.sh
bash tests/memory.sh
grep -qx 'Session=gnome.desktop' "$root/etc/sddm.conf.d/10-fastos.conf"
test -x "$root/etc/systemd/user-environment-generators/80-fastos-memory"
sh -n "$root/etc/systemd/user-environment-generators/80-fastos-memory"
for pkg in linux gnome-session gnome-shell gnome-shell-extensions gnome-control-center plasma-desktop pipewire-pulse sddm networkmanager zram-generator; do
    grep -qx "$pkg" "$profile/packages.x86_64"
done
python3 - "$root" <<'PY'
from pathlib import Path
import json,re,sys,tarfile
root=Path(sys.argv[1])
with tarfile.open(root/'usr/share/fastos/desktop.tar') as desktop:
    names=desktop.getnames()
    assert './usr/local/bin/fastos-center' in names
    for entry in ['etc/xdg/plasma-workspace/env/fastos-memory.sh','usr/share/wallpapers/FastOS/aurora-hd.png']:
        assert './'+entry in names and (root/entry).is_file()
    theme='usr/share/themes/MacTahoe-Dark/gnome-shell'
    css=(root/theme/'gnome-shell.css').read_text()
    assert '#panel' in css and '.quick-settings' in css
    assets=re.findall(r'url\("(assets/[^"]+)"\)', css)
    assert assets
    override='usr/share/glib-2.0/schemas/95_fastos.gschema.override'
    prefs=(root/override).read_text()
    assert "name='MacTahoe-Dark'" in prefs and "enabled-extensions=['user-theme@gnome-shell-extensions.gcampax.github.com']" in prefs
    for entry in [override,'usr/share/licenses/MacTahoe-Dark/COPYING',theme+'/gnome-shell.css',
                  'etc/systemd/user-environment-generators/80-fastos-memory',*(theme+'/'+item for item in assets)]:
        assert desktop.extractfile('./'+entry).read() == (root/entry).read_bytes()
    assert not any('sudoers' in n or 'sddm.conf' in n or 'fastos-live' in n or '__pycache__' in n for n in names)
presets=list((root/'etc/skel/.config/easyeffects/output').glob('*.json'))
assert len(presets)==8
for file in presets:
    eq=json.loads(file.read_text())['output']['equalizer#0']
    assert len(eq['left'])==len(eq['right'])==eq['num-bands']==10
PY
if (( EUID != 0 )); then bash tests/simulate.sh; fi
echo 'FastOS profile checks passed.'
