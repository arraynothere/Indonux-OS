#!/usr/bin/env bash
# Run an Indonux ISO in QEMU with UEFI (OVMF). Usage: run-qemu.sh [output-dir]
set -euo pipefail

OUT="${1:-out}"
iso="$(find "${OUT}" -maxdepth 1 -name 'indonux*.iso' -printf '%T@ %p\n' 2>/dev/null | sort -nr | head -n1 | cut -d' ' -f2- || true)"
[[ -n "${iso}" ]] || { echo "no ISO found in ${OUT}" >&2; exit 1; }

ovmf=/usr/share/edk2/x64/OVMF_CODE.4m.fd
[[ -f "${ovmf}" ]] || ovmf=/usr/share/OVMF/OVMF_CODE.fd

exec qemu-system-x86_64 \
  -enable-kvm -cpu host -smp 2 -m 4096 \
  -drive if=pflash,format=raw,readonly=on,file="${ovmf}" \
  -cdrom "${iso}" -boot d \
  -nic user,model=virtio-net-pci \
  -device virtio-vga -display gtk
