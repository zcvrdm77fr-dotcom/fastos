#!/usr/bin/env bash
# Exercise installer decisions with directories only. Do not mount or access any device.
set -euo pipefail
(( EUID != 0 )) || { echo "Run the simulation without sudo."; exit 1; }
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
for util in mkdir find tr grep tail cat; do ln -s "$(command -v "$util")" "$tmp/bin/$util"; done
source live/usr/local/bin/fastos-install
# Isolate only the outer orchestration. The chroot payload is syntax-checked, never executed.
sed -e 's/\[\[ $EUID == 0 .* || fail .*/:/' \
    -e 's@\[\[ -d /sys/firmware/efi/efivars .* || fail .*@:@' \
    -e 's@/usr/share/fastos/packages@packages/desktop@' \
    live/usr/local/bin/fastos-install > "$tmp/program"
source "$tmp/program"
realpath() { echo "${@: -1}"; }
valid_partition() { [[ $1 == /dev/test-root || $1 == /dev/test-esp ]]; }
field() {
    case "$1 $2" in
      '/dev/test-root TYPE') echo "${FS:-ext4}" ;;
      '/dev/test-esp TYPE') echo vfat ;;
      '/dev/test-root UUID') echo root-uuid ;;
      '/dev/test-esp UUID') echo efi-uuid ;;
      *) return 1 ;;
    esac
}
lsblk() { echo c12a7328-f81f-11d2-ba4b-00a0c93ec93b; }
getent() { return 2; }
mktemp() { local dir="$tmp/$testcase/${2##*/}"; mkdir -p "$dir"; echo "$dir"; }
cleanup() { :; }
mount() {
    if [[ $2 == remount,* ]]; then echo write >> "$tmp/$testcase/steps"; fi
    if [[ $testcase == nonempty && ${3:-} == /dev/test-root ]]; then echo x > "$4/.file"; fi
    if [[ $testcase == occupied && ${3:-} == /dev/test-esp ]]; then mkdir -p "$4/EFI/FastOS"; fi
}
umount() { :; }
findmnt() { echo efi-uuid; }
df() { echo "${AVAIL:-40000000000}"; }
systemctl() { :; }
pacstrap() { [[ $1 == -K ]]; mkdir -p "$2/etc"; echo packages >> "$tmp/$testcase/steps"; }
genfstab() { echo 'simulated'; }
tar() { :; }
arch-chroot() {
    case "$2" in
        /bin/bash) cat > "$tmp/$testcase/chroot.sh" ;;
        passwd) [[ $3 == player1 ]] ;;
        grub-install) mkdir -p "$1/efi/EFI/FastOS"; echo efi > "$1/efi/EFI/FastOS/grubx64.efi" ;;
        grub-mkconfig) mkdir -p "$1/boot/grub"; echo grub > "$1/boot/grub/grub.cfg" ;;
        *) exit 2 ;;
    esac
    echo "$2" >> "$tmp/$testcase/steps"
}
sync() { :; }
for testcase in nonempty occupied wrongfs small cancel ok; do
    confirm='ASENNA /dev/test-root'
    FS=ext4 AVAIL=40000000000
    case "$testcase" in
        wrongfs) FS=ntfs ;;
        small) AVAIL=4000 ;;
        cancel) confirm=NO ;;
    esac
    mkdir -p "$tmp/$testcase"
    set +e
    ( set -e; PATH=$tmp/bin; install_fastos ) >"$tmp/$testcase/result" 2>&1 <<INPUT
/dev/test-root
/dev/test-esp
player1
$confirm
INPUT
    status=$?
    set -e
    if [[ $testcase == ok ]]; then
        if (( status != 0 )); then cat "$tmp/$testcase/result"; exit 1; fi
        grep -qx grub-mkconfig "$tmp/$testcase/steps"
        bash -n "$tmp/$testcase/chroot.sh"
    else
        if (( status == 0 )) || [[ -e $tmp/$testcase/steps ]]; then cat "$tmp/$testcase/result"; exit 1; fi
        grep -q '^FastOS:' "$tmp/$testcase/result"
    fi
    echo "Installer simulation: $testcase OK"
done
