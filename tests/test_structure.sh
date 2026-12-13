#!/usr/bin/env bash
# Repository checks: required files, executable bits, banner width, English-only text.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
rc=0

required=(
  README.md LICENSE VERSION Makefile build.sh
  archiso/profiledef.sh archiso/packages.x86_64 archiso/pacman.conf archiso/live-only.txt
  archiso/syslinux/syslinux.cfg archiso/syslinux/splash.png
  archiso/grub/grub.cfg archiso/grub/splash.png
  archiso/airootfs/etc/mkinitcpio.conf.d/archiso.conf
  archiso/airootfs/etc/systemd/system/pacman-init.service
  archiso/airootfs/etc/pacman.d/hooks/uncomment-mirrors.hook
  archiso/airootfs/etc/pacman.d/hooks/99-indonux-apply-overlay.hook
  NOTICE
  overlay/usr/lib/os-release overlay/etc/nftables.conf
  overlay/etc/sysctl.d/99-indonux-hardening.conf
  overlay/usr/share/backgrounds/indonux/indonux-default-1920x1080.png
  overlay/usr/share/icons/hicolor/256x256/apps/indonux.png
  branding/icon.png branding/ascii/banner.ansi branding/ascii/banner.txt branding/ascii/emblem.ansi
  profiles/desktop.txt profiles/dev.txt profiles/vm.txt profiles/pentest.txt profiles/pentest-menu.tsv
  tools/indonux-hub tools/indonux-harden tools/indonux-mode tools/indonux-update
  tools/indonux-install tools/indonux-overlay tools/indonux-wallpaper tools/indonux-banner
  docs/ARCHITECTURE.md docs/ROADMAP.md docs/INSTALL.md docs/RELEASE.md docs/BRANDING.md
)
for f in "${required[@]}"; do
  [[ -e "$f" ]] || { echo "MISSING: $f" >&2; rc=1; }
done

# Files removed in 0.2.1: git does not delete them when an archive is copied over a checkout.
[[ ! -e archiso/airootfs/etc/mkinitcpio.d ]] || { echo "STALE: delete archiso/airootfs/etc/mkinitcpio.d" >&2; rc=1; }

# Package-owned files in airootfs make pacman abort ("conflicting files") because mkarchiso
# copies airootfs before installing packages.
for f in archiso/airootfs/usr/lib/os-release archiso/airootfs/etc/os-release archiso/airootfs/etc/nftables.conf; do
  [[ ! -e "$f" ]] || { echo "PACKAGE-OWNED FILE IN airootfs: $f (put it in overlay/)" >&2; rc=1; }
done

for t in tools/indonux-* build.sh scripts/*.sh tests/*.sh; do
  [[ -x "$t" ]] || { echo "NOT EXECUTABLE: $t" >&2; rc=1; }
done

width="$(wc -L < branding/ascii/banner.txt)"
[[ "${width}" -le 80 ]] || { echo "banner is ${width} columns wide (max 80)" >&2; rc=1; }

# English-only check: common Indonesian words must not appear in text files.
words='\b(dan|yang|untuk|tidak|atau|dengan|adalah|jangan|sudah|bisa|harus|nama|paket|pilih|lanjut|selesai|gagal|ditemukan|jalankan)\b'
if grep -RIn --exclude-dir=.git --exclude='*.png' --exclude='tests' -E "${words}" \
     README.md docs archiso profiles overlay tools scripts build.sh Makefile .github 2>/dev/null \
     | grep -v 'profiles/pentest-menu.tsv'; then
  echo "non-English text found (see above)" >&2
  rc=1
fi

[[ ${rc} -eq 0 ]] && echo "structure OK"
exit "${rc}"
