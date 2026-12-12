# Changelog

## [0.2.0-alpha] - 2026-12-12
### Added
- Branding: emblem, wordmark, ASCII banner, wallpapers, application icons, boot splash images.
- Red/black terminal theme (Alacritty, XFCE Terminal, zsh prompt, fastfetch).
- XFCE desktop defaults, LightDM greeter, Whisker menu, GTK red accent.
- Kali-style pentest menu categories for the pentest edition.
- `indonux-overlay`, `indonux-wallpaper`, `indonux-banner` tools.
- `vm` profile (VirtualBox, QEMU/KVM, VMware guest support).
- Shared `overlay/` layer used by the live ISO and installed systems.
- Release checklist, install guide and branding guide.

### Changed
- All text is now in English.
- Installer applies the Indonux layer after archinstall.
- Firewall replaces only its own nftables table instead of flushing the ruleset.
- Dropped module blacklist entries that break common hardware (Thunderbolt, UDF, HFS).
- Hardened kernel: unprivileged user namespaces re-enabled for browsers and containers.
- CI builds two editions in an Arch container and publishes them on tags.

## [0.1.0-alpha] - 2026-12-09
### Added
- First archiso profile, hardening defaults and `indonux-*` tools.
