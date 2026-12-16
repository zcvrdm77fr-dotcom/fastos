#!/usr/bin/env bash
# No network or disks attached. Boot the actual EFI menu from the ISO.
set -euo pipefail
[[ $# == 1 && -s $1 ]]
bios=${OVMF:-/usr/share/OVMF/OVMF_CODE_4M.fd}
[[ -f $bios ]] || { echo "Set OVMF to the UEFI firmware file." >&2; exit 1; }
vars=${OVMF_VARS:-${bios/CODE/VARS}}
[[ -s $vars && $vars != "$bios" ]] || { echo 'Set OVMF_VARS to matching EFI variables.' >&2; exit 1; }
scratch=$(mktemp -d)
log=$scratch/serial.log
cp "$vars" "$scratch/vars.fd"
touch "$log"
args=(-accel tcg -cpu max)
if [[ -w /dev/kvm ]]; then args=(-accel kvm -cpu host); fi
started=$(date +%s%3N)
qemu-system-x86_64 "${args[@]}" -machine q35 -smp 2 -m 8192 -vga virtio -display none \
    -drive if=pflash,unit=0,format=raw,readonly=on,file="$bios" \
    -drive if=pflash,unit=1,format=raw,file="$scratch/vars.fd" \
    -monitor unix:"$scratch/monitor",server,nowait -nic none -serial "file:$log" -boot order=d -no-reboot \
    -smbios type=1,product=FastOS-QA -cdrom "$1" &
vm=$!
trap 'kill "$vm" 2>/dev/null || true; cat "$log"; rm -rf "$scratch"' EXIT
ready=FASTOS_MACTAHOE_READY
# Older comparison ISOs report readiness from Plasma.
if [[ ${LABEL:-} == previous ]]; then ready='FASTOS_(PLASMA|MACTAHOE)_READY'; fi
for tick in {1..750}; do
    kill -0 "$vm" || exit 1
    if grep -Eq "^$ready" "$log"; then
        elapsed=$(( $(date +%s%3N) - started ))
        echo "FASTOS_BOOT image=${LABEL:-current} accel=${args[1]} ms=$elapsed bytes=$(stat -c %s "$1")"
        if [[ -n ${BOOT_RESULTS:-} ]]; then
            printf '%s %s %s\n' "${LABEL:-current}" "$elapsed" "$(stat -c %s "$1")" >> "$BOOT_RESULTS"
        fi
        exit 0
    fi
    if (( tick % 60 == 0 )); then
        tail -n 8 "$log"
        python3 - "$scratch/monitor" "$PWD/boot.ppm" <<'PYMON' || true
import socket, sys
with socket.socket(socket.AF_UNIX) as s:
    s.settimeout(4)
    s.connect(sys.argv[1])
    s.recv(4096)
    s.sendall(('screendump ' + sys.argv[2] + '\n').encode())
    data=b''
    while not data.endswith(b'(qemu) '):
        part=s.recv(4096)
        if not part: break
        data+=part
PYMON
    fi
    sleep 1
done
echo 'Timed out before the desktop reported readiness.' >&2
exit 1
