# Architecture

## Principles

1. **Do not reinvent.** Use `archiso`, `pacman` and `archinstall`. Indonux is a curation, hardening and tooling layer on top of Arch Linux.
2. **Declarative.** Everything that ends up on the ISO is defined in this repository: packages, configuration, services, branding.
3. **One source of truth.** Configuration shared by the live ISO and installed systems lives in `overlay/` only.
4. **Secure by default.** Risky features (pentest tools, network services) are opt-in.
5. **Reproducible.** Builds run in the same Arch container as CI and honor `SOURCE_DATE_EPOCH`.

## Layers

| Layer | Purpose | Location |
|-------|---------|----------|
| Live profile | Boot menus, live user, kernel presets, live-only config | `archiso/` |
| System layer | Branding, hardening, theme, desktop defaults, menus | `overlay/` |
| Profiles | Optional package sets | `profiles/*.txt` |
| Tools | `indonux-*` commands | `tools/` |
| Branding | Logo and ASCII banner (source of generated assets) | `branding/` |

## Build flow

```
build.sh
 ├─ copy archiso/ to work/profile
 ├─ merge archiso/packages.x86_64 and the selected profiles/*.txt
 ├─ stage overlay/ + ASCII banner + tools + version
 │    ├─ generate the XFCE wallpaper settings for common monitor names
 │    └─ generate pentest menu launchers (pentest profile only)
 ├─ copy the tools and /usr/share/indonux (including the overlay copy) into airootfs/
 │    (files owned by packages must NOT be in airootfs: mkarchiso copies it before installing packages)
 ├─ a pacman hook applies the overlay after all packages are installed (indonux-overlay --live)
 ├─ append file permissions and enable services
 ├─ mkarchiso -> out/indonux-<date>-x86_64.iso
 └─ sha256 checksum (+ optional GPG signature)
```

## Installing to disk

`indonux-install` runs `archinstall` for partitioning and the base system, then `indonux-overlay --target /mnt/archinstall` applies the Indonux layer: it copies `/usr/share/indonux/overlay`, installs the extra packages (`packages.installed`), gives existing users the Indonux dotfiles, enables services, adds AppArmor kernel parameters to GRUB or systemd-boot, and removes live-session leftovers (passwordless sudo, autologin).

A pacman hook restores `os-release` when the `filesystem` package is upgraded.

## System modes (`indonux-mode`)

- `dev`: Docker enabled.
- `pentest`: Docker disabled; inbound firewall stays default-deny.
- `privacy`: random MAC addresses and IPv6 privacy addresses.

## Editions

- **Standard**: `desktop dev vm` profiles.
- **Pentest**: standard plus the `pentest` profile (ISO name `indonux-pentest`).
