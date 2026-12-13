#!/usr/bin/env bash
# Prepare release assets. GitHub rejects release files of 2 GiB or more, so every
# ISO above the limit is split into numbered parts (name.iso.part00, .part01, ...).
# The .sha256 file of each ISO stays valid for the joined file.
#
# Usage: scripts/prepare-release.sh <directory>
# Environment: SPLIT_SIZE (default 1900M), MAX_BYTES (default 2000000000)
set -euo pipefail

DIR="${1:-}"
[[ -d "${DIR}" ]] || { echo "usage: $0 <directory>" >&2; exit 1; }

SPLIT_SIZE="${SPLIT_SIZE:-1900M}"
MAX_BYTES="${MAX_BYTES:-2000000000}"

cd "${DIR}"
split_any=0

for iso in *.iso; do
  [[ -e "${iso}" ]] || continue
  size="$(stat -c %s "${iso}")"
  if (( size <= MAX_BYTES )); then
    continue
  fi
  echo "splitting ${iso} (${size} bytes) into ${SPLIT_SIZE} parts"
  split -b "${SPLIT_SIZE}" -d -a 2 "${iso}" "${iso}.part"
  if ! cat "${iso}".part* | cmp -s - "${iso}"; then
    echo "split verification failed for ${iso}" >&2
    exit 1
  fi
  rm -- "${iso}"
  split_any=1
done

if [[ "${split_any}" -eq 1 ]]; then
  cat > JOIN-ISO.txt <<'EOF'
How to use the split ISO files
==============================

GitHub does not accept release files of 2 GiB or more, so large ISOs are split
into parts named <name>.iso.part00, <name>.iso.part01, ...

1. Download ALL parts of one ISO and its <name>.iso.sha256 file.
   (The pentest edition has its own files, named indonux-pentest-*.)
2. Join the parts, in order, into one ISO file.
3. Verify the checksum.

Linux / macOS
-------------
  cat indonux-<date>-x86_64.iso.part* > indonux-<date>-x86_64.iso
  sha256sum -c indonux-<date>-x86_64.iso.sha256

Windows (Command Prompt, run in the download folder)
----------------------------------------------------
  copy /b indonux-<date>-x86_64.iso.part00 + indonux-<date>-x86_64.iso.part01 indonux-<date>-x86_64.iso
  certutil -hashfile indonux-<date>-x86_64.iso SHA256

The hash printed by certutil must match the one inside the .sha256 file.
If an ISO has more than two parts, add them to the copy command in order.
EOF
fi

ls -lh
