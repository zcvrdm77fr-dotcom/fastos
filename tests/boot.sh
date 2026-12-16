#!/usr/bin/env bash
# No network or disks attached. Boot the actual EFI menu from the ISO.
set -euo pipefail
[[ $# == 1 && -s $1 ]]
bios=${OVMF:-/usr/share/OVMF/OVMF_CODE_4M.fd}
[[ -f $bios ]] || { echo "Set OVMF to the UEFI firmware file." >&2; exit 1; }
log=$(mktemp)
args=(-accel tcg -cpu max)
if [[ -w /dev/kvm ]]; then args=(-accel kvm -cpu host); fi
qemu-system-x86_64 "${args[@]}" -machine q35 -smp 2 -m 5120 -vga virtio -display none \
    -bios "$bios" -nic none -serial "file:$log" -boot order=d -no-reboot \
    -smbios type=1,product=FastOS-QA -cdrom "$1" &
vm=$!
trap 'kill "$vm" 2>/dev/null || true; cat "$log"; rm -f "$log"' EXIT
for tick in {1..150}; do
    kill -0 "$vm" || exit 1
    if grep -q '^FASTOS_PLASMA_READY' "$log"; then exit 0; fi
    sleep 5
done
echo 'Timed out before Plasma reported readiness.' >&2
exit 1
