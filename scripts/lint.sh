#!/usr/bin/env bash
# Lint every shell script and Python tool: syntax check always, shellcheck when available.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

files=(build.sh scripts/*.sh tests/*.sh tools/indonux-* archiso/profiledef.sh overlay/etc/profile.d/indonux-banner.sh)
rc=0

for f in "${files[@]}"; do
  bash -n "$f" || { echo "SYNTAX ERROR: $f" >&2; rc=1; }
done

if command -v python3 >/dev/null; then
  for f in scripts/*.py; do
    python3 -I -m py_compile "$f" || { echo "PYTHON ERROR: $f" >&2; rc=1; }
  done
fi

if command -v shellcheck >/dev/null; then
  shellcheck -x --severity=warning "${files[@]}" || rc=1
else
  echo "warning: shellcheck not installed, syntax check only" >&2
fi

[[ ${rc} -eq 0 ]] && echo "lint OK (${#files[@]} shell files)"
exit "${rc}"
