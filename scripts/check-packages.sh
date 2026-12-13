#!/usr/bin/env bash
# Verify that every package of the selected profiles exists in the Arch
# repositories. Run on Arch Linux (or in an Arch container) before building.
# Usage: scripts/check-packages.sh ["desktop dev vm"]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILES="${1:-desktop dev vm pentest}"

command -v pacman >/dev/null || { echo "pacman not found: run this on Arch Linux" >&2; exit 1; }

pacman -Sy --noconfirm >/dev/null

mapfile -t pkgs < <(
  {
    grep -Ev '^\s*(#|$)' "${ROOT}/archiso/packages.x86_64"
    for p in ${PROFILES}; do grep -Ev '^\s*(#|$)' "${ROOT}/profiles/${p}.txt"; done
  } | sort -u
)

missing=0
for p in "${pkgs[@]}"; do
  # A name can be a package or a package group (xfce4, xfce4-goodies).
  if ! pacman -Si "${p}" >/dev/null 2>&1 && [[ -z "$(pacman -Sgq "${p}" 2>/dev/null)" ]]; then
    echo "MISSING: ${p}" >&2
    missing=$((missing + 1))
  fi
done

echo "checked ${#pkgs[@]} packages, ${missing} missing"
[[ ${missing} -eq 0 ]]
