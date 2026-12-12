# Release readiness

An honest checklist of what stands between this source tree and a public release.

## Done in the source tree

- [x] archiso profile with BIOS (syslinux) and UEFI (GRUB) boot, hardened and LTS kernels
- [x] Shared system layer (`overlay/`): branding, sysctl, nftables, module blacklist, AppArmor kernel parameters
- [x] Red/black terminal theme, ASCII banner at login, fastfetch with the Indonux emblem
- [x] XFCE desktop: panel, Whisker menu, GTK red accent, LightDM greeter, default wallpaper plus three more
- [x] Kali-style pentest menu categories (pentest edition)
- [x] Installer wrapper (`indonux-install`) and overlay applier (`indonux-overlay`)
- [x] VirtualBox, QEMU and VMware guest support profile
- [x] CI: lint, package existence check, ISO build for two editions, release upload on tags
- [x] Checksums and optional GPG signing

## Must be verified by the first real build

These could not be tested without an Arch Linux build machine. Expect small fixes.

- [ ] `./scripts/check-packages.sh` passes (all package names exist)
- [ ] `mkarchiso` completes; both kernels get an `archiso` initramfs (see `archiso/airootfs/etc/mkinitcpio.d/`)
- [ ] ISO boots in QEMU with BIOS and with UEFI, and in VirtualBox (EFI on and off)
- [ ] GRUB and syslinux menus show the splash and both kernel entries work
- [ ] LightDM auto-logs in the live user; wallpaper, panel and theme apply
- [ ] `virtualbox-guest-dkms` builds for both kernels during the image build
- [ ] `indonux-install` completes on a blank disk; the installed system boots with AppArmor active (`indonux-harden audit` passes)
- [ ] Pentest launchers appear in the menu and start

## Required before a stable (1.0) release

| Item | Why it matters |
|------|----------------|
| Native packages (PKGBUILDs) for branding, tools and desktop config | Updates to Indonux files must arrive through `pacman`, not through the installer copy |
| Own package repository `[indonux]` with signed packages | Needed for the item above and for Indonux-only software |
| Graphical installer (Calamares) | `archinstall` is text-based; Calamares is not in the official Arch repos, so it needs a self-built package |
| Secure Boot | Requires a signed shim/loader; today the ISO boots only with Secure Boot off |
| Plymouth boot splash and GRUB theme on installed systems | Branding currently covers the ISO boot menu only |
| Default AppArmor profiles for browser and common tools | AppArmor is enabled, but few profiles ship with it |
| ISO signing key, published fingerprint, mirrors | Users must be able to verify downloads |
| License and source compliance | The ISO contains GPL software; publish package lists and an offer for sources |
| Test matrix (hardware, VMs, upgrade path) | Rolling release needs upgrade tests between ISO builds |
| Website, docs hosting, issue templates, security contact | Project hygiene |

## Version policy

- `0.x-alpha`: structure may change; not for production.
- `0.x-beta`: first ISO builds boot and install; bugs expected.
- `1.0`: all "Required before stable" items done.
