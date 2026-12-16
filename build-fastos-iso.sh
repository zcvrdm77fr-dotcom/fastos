#!/usr/bin/env bash
# Build the installed Archiso releng profile in a new, private work directory.
set -euo pipefail
umask 022
repo=$(cd -- "$(dirname -- "$0")" && pwd -P)
out=$(realpath -m -- "${OUTDIR:-$repo/out}")
releng=${FASTOS_RELENG:-/usr/share/archiso/configs/releng}
dry=${FASTOS_DRYRUN:-0}
[[ -f $releng/profiledef.sh && -f $releng/packages.x86_64 ]] || {
    echo 'Archiso releng profile missing. Install archiso or set FASTOS_RELENG.' >&2; exit 1;
}
if [[ $dry != 1 ]]; then
    (( EUID == 0 )) || { echo 'Run the ISO build as root.' >&2; exit 1; }
    command -v mkarchiso >/dev/null
    [[ $(uname -m) == x86_64 ]] || exit 1
fi
workbase=${WORKDIR:-/var/tmp}
mkdir -p -- "$workbase" "$out"
work=$(mktemp -d -- "$workbase/fastos.XXXXXXXX")
profile=$work/profile
echo "Build directory: $work"
cp -a -- "$releng" "$profile"
root=$profile/airootfs
files=$work/desktop
cp -a "$repo/overlay" "$files"
# Only the upstream Shell subtree. No network or third-party installer at login.
theme="$repo/vendor/mactahoe/MacTahoe-Dark-shell.tar.xz"
printf '%s  %s\n' 7c4f1c1b8a1bb072cac27dd2fe639f3b95c942a18b65c5c4dd7b45b4b4e0c887 "$theme" | sha256sum -c -
mkdir -p "$files/usr/share/themes"
tar -xJf "$theme" --no-same-owner -C "$files/usr/share/themes"
wall=$files/usr/share/wallpapers/FastOS
mkdir -p "$wall"
pixels=3840
if [[ $dry == 1 ]]; then pixels=640; fi
python3 "$repo/scripts/aurora.py" "$wall/aurora.png" "$pixels"
python3 "$repo/scripts/aurora.py" "$wall/aurora-hd.png" "$((pixels / 2))"
skel=$files/etc/skel
mkdir -p "$skel"/{.config,.local/share}/easyeffects/output
python3 "$repo/scripts/presets.py" "$skel/.config/easyeffects/output" "$skel/.local/share/easyeffects/output"
mkdir -p "$files/usr/share/fastos"
cp "$repo/packages/desktop" "$files/usr/share/fastos/packages"
chmod 755 "$files"/usr/local/bin/*
cp -a "$files/." "$root/"
cp -a "$repo/live/." "$root/"
# The installed system receives this clean tree only. No live sudo, autologin or service units.
tar -C "$files" --owner=0 --group=0 -cf "$root/usr/share/fastos/desktop.tar" .
# Keep rescue, firmware and accessibility tools. Skip the second installer,
# cloud provisioning, VM integration agents and duplicate network clients.
awk 'NR==FNR && /^(archinstall|clonezilla|cloud-init|darkhttpd|dhcpcd|hyperv|irssi|iwd|lftp|lynx|mc|open-vm-tools|partimage|qemu-guest-agent|virtualbox-guest-utils-nox|wvdial)$/ {next}
     NF && !/^#/ && !seen[$0]++' "$profile/packages.x86_64" \
     "$repo/packages/desktop" "$repo/packages/live" > "$work/packages"
mv "$work/packages" "$profile/packages.x86_64"
initrd=$root/etc/mkinitcpio.conf.d/archiso.conf
if [[ -f $initrd ]]; then
    sed -i -e 's/^COMPRESSION=.*/COMPRESSION="zstd"/' \
           -e 's/^COMPRESSION_OPTIONS=.*/COMPRESSION_OPTIONS=(-5)/' "$initrd"
fi

cat >> "$profile/profiledef.sh" <<'PROFILE'
iso_name='fastos'
iso_label="FASTOS_$(date -u +%Y%m)"
iso_publisher='FastOS project'
iso_application='FastOS Live x86_64'
airootfs_image_type='squashfs'
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '8' '-b' '1M')
file_permissions["/etc/systemd/user-environment-generators/80-fastos-memory"]="0:0:755"
file_permissions["/etc/sudoers.d"]="0:0:750"
file_permissions["/etc/sudoers.d/10-fastos"]="0:0:440"
PROFILE
for bin in "$root"/usr/local/bin/fastos*; do
    printf 'file_permissions["/usr/local/bin/%s"]="0:0:755"\n' "${bin##*/}" >> "$profile/profiledef.sh"
done
find "$profile/efiboot" "$profile/syslinux" -type f \( -name '*.conf' -o -name '*.cfg' \) \
    -exec sed -i -E 's/Arch Linux install medium/FastOS Live/g;s/Arch Linux installer/FastOS Live/g' {} +
sed -i -E 's/^timeout[[:space:]]+[0-9]+[[:space:]]*$/timeout 3/I' "$profile/efiboot/loader/loader.conf"
find "$profile/syslinux" -type f -name '*.cfg' \
    -exec sed -i -E 's/^TIMEOUT[[:space:]]+[0-9]+[[:space:]]*$/TIMEOUT 30/I' {} +
units=$root/etc/systemd/system
wants=$units/multi-user.target.wants
mkdir -p "$wants"
rm -f "$units/getty@tty1.service.d/autologin.conf" "$root/etc/ssh/sshd_config.d/10-archiso.conf" \
      "$wants"/{sshd,iwd,systemd-networkd}.service "$units/dbus-org.freedesktop.network1.service" \
      "$wants"/{hv_fcopy_daemon,hv_kvp_daemon,hv_vss_daemon,vboxservice,vmtoolsd,vmware-vmblock-fuse,qemu-guest-agent}.service \
      "$units/sockets.target.wants/systemd-networkd.socket" \
      "$units/network-online.target.wants/systemd-networkd-wait-online.service"
ln -sfn /usr/lib/systemd/system/NetworkManager.service "$wants/NetworkManager.service"
ln -sfn /usr/lib/systemd/system/bluetooth.service "$wants/bluetooth.service"
ln -sfn /usr/lib/systemd/system/graphical.target "$units/default.target"
ln -sfn /usr/lib/systemd/system/sddm.service "$units/display-manager.service"
for name in fastos-live fastos-smoke; do
    ln -sfn "../$name.service" "$wants/$name.service"
done
printf 'fastos-live\n' > "$root/etc/hostname"
printf 'KEYMAP=fi\n' > "$root/etc/vconsole.conf"
ln -sfn /usr/share/zoneinfo/Europe/Helsinki "$root/etc/localtime"
printf 'FastOS live | GNOME · MacTahoe Dark | fastos-center\n' > "$root/etc/motd"
# Keep the bootloader, kernel, mirror hooks and initramfs layout from this archiso version.
if [[ $dry == 1 ]]; then
    printf 'Profile ready: %s\n' "$profile"
    exit 0
fi
mkdir "$work/images"
mkarchiso -v -w "$work/build" -o "$work/images" "$profile"
images=("$work"/images/fastos-*-x86_64.iso)
[[ ${#images[@]} == 1 && -s ${images[0]} ]]
image=${images[0]}
xorriso -indev "$image" -report_el_torito plain > "$work/boot-report"
grep -q BIOS "$work/boot-report"
grep -q UEFI "$work/boot-report"
cp "$profile/packages.x86_64" "$out/packages.txt"
mv -- "$image" "$out/"
(cd "$out" && sha256sum "${image##*/}" > SHA256SUMS)
echo "Ready: $out/${image##*/}"
# Only remove a completed build with no residual mounts.
if ! findmnt -rn -o TARGET | grep -F "$work/" >/dev/null; then
    rm -rf --one-file-system -- "$work"
fi
