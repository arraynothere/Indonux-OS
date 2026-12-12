# Roadmap

## 0.2 (current): complete source tree
- [x] archiso profile, hardening, desktop, theme, banner
- [x] Installer wrapper and overlay applier
- [x] CI for two editions

## 0.3: first bootable release
- [ ] Fix whatever the first real build and boot tests reveal
- [ ] Publish the first ISO and checksums on GitHub Releases
- [ ] Memtest entry in the boot menus
- [ ] Plymouth boot splash

## 0.4: packaging
- [ ] PKGBUILDs for `indonux-base`, `indonux-desktop`, `indonux-tools`, `indonux-pentest-menu`
- [ ] Signed `[indonux]` package repository
- [ ] Switch the installer from file copy to packages

## 0.5: installer and security
- [ ] Calamares graphical installer
- [ ] LUKS2 + btrfs snapshots as installer defaults
- [ ] Secure Boot (shim or sbctl-managed keys) and TPM2 unlock
- [ ] AppArmor profiles for browser and common tools
- [ ] Application sandboxing profiles (bubblewrap or firejail)

## 1.0
- [ ] Everything in [RELEASE.md](RELEASE.md) under "Required before a stable release"
