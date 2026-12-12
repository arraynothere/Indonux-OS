# Contributing to Indonux

Thanks for helping. The rules are short:

1. Fork the repository and create a branch: `feat/<name>` or `fix/<name>`.
2. Run `make test` before committing. CI rejects pull requests that fail the lint or structure checks.
3. Use Conventional Commits: `feat:`, `fix:`, `docs:`, `build:`, `sec:`.
4. Shell scripts start with `#!/usr/bin/env bash`, use `set -euo pipefail` and pass `shellcheck`.
5. Packages must exist in the official Arch repositories. Propose AUR packages in an issue first.
6. Changes that touch security (sysctl, firewall, services, kernel parameters) must explain the reason in the pull request.
7. Everything in the repository is written in English.

## Naming and placement

- User-facing tools: `tools/indonux-<name>`.
- Configuration used by both the live ISO and installed systems: `overlay/`, mirroring the real path.
- Configuration used only by the live ISO: `archiso/airootfs/`.
- Visual assets are generated from `branding/icon.png`; run `make assets` instead of editing generated images.
