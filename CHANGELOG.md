# Changelog

## [0.2.2-alpha] - 2026-12-13
### Fixed
- ISO build: `p7zip` was renamed to `7zip`; `ffuf` is not in the official repositories and was removed from the pentest profile.
- `check-packages.sh` now accepts package groups (`xfce4`, `xfce4-goodies`).
- Stale `archiso/airootfs/etc/mkinitcpio.d` is removed by `build.sh` and reported by the structure test.

## [0.2.1-alpha] - 2026-12-13
### Fixed ( Deleted Release Source )
- CI lint failures (shellcheck SC2148, SC2012, SC2015).
- Live ISO: pacman keyring is now initialized and HTTPS mirrors are enabled, so `archinstall` can verify packages.
- Live ISO: removed custom mkinitcpio presets; the archiso drop-in is used for both kernels like upstream.
- GRUB menu rewritten after the upstream releng profile (font loading, splash, `%KERNEL_PARAMS%`, memtest, UEFI shell).
- GTK theme switched to Adwaita-dark (`gnome-themes-extra`), which is available in the official repositories.
- VirtualBox guest support no longer needs DKMS (the guest modules are in the mainline kernel).
- CI host now installs `grub` and `syslinux`, required by the `uefi.grub` and `bios.syslinux` bootmodes.

### Added
- Memtest86+ and UEFI shell entries, time synchronization in the live session.
- `NOTICE` file with attribution for files adapted from archiso.
- Issue and pull request templates; releases of alpha/beta tags are marked as pre-releases.

## [0.2.0-alpha] - 2026-12-12
### Added ( Deleted Release Source )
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
### Added ( Deleted Release Source )
- First archiso profile, hardening defaults and `indonux-*` tools.
