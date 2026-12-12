<p align="center">
  <img src="branding/banner.png" alt="Indonux" width="520">
</p>

# Indonux OS

Indonux is an open source Linux distribution based on **Arch Linux**, built for developers, penetration testers and everyday use. It is assembled with `archiso` (the official Arch tooling): Indonux curates packages, ships its own hardening, desktop, theme and tools, and keeps everything declarative in this repository.

Repository: <https://github.com/arraynothere/Indonux-OS>

> **Status: `0.2.1-alpha`.** The source tree is complete, but no ISO has been published yet. See [docs/RELEASE.md](docs/RELEASE.md) for what is done and what remains before a stable release.

> **Btw** If you can't see the logo above, just change your GitHub theme to Dark Mode `(Profile > Appearance > Dark Mode)`, yeah I did that on purpose to make it more interesting :v

> **Btw** If you can't see the logo above, just change your GitHub theme to Dark Mode `(Profile > Appearance > Dark Mode)`, yeah I did that on purpose to make it more interesting :v

## Highlights

| Area | What Indonux provides |
|------|-----------------------|
| Base | Arch Linux rolling, `linux-hardened` kernel with `linux-lts` as fallback |
| Desktop | A simple and comfortable desktop with a red and black appearance, custom wallpapers, and easy-to-use menus |
| Terminal | A customized terminal with a red and black design, a cleaner command display, and a unique welcome screen |
| Security | Includes built-in security settings to help protect the system, control network connections, and monitor system activity, `indonux-harden` audit |
| Development | Ready-to-use tools for programming, including Compilers, Python, Rust, Go, Java, Node.js, and other development tools (`dev` profile) |
| Penetration Testing | Includes a collection of security testing tools to help users learn about computer and network security (`pentest` profile, separate edition) |
| Virtual machines | VirtualBox, QEMU/KVM and VMware guest support (`vm` profile) |
| Tools | `indonux-hub`, `indonux-harden`, `indonux-mode`, `indonux-update`, `indonux-install`, `indonux-overlay`, `indonux-wallpaper`, `indonux-banner` |

## Repository layout

```
Indonux-OS/
├── archiso/          Live ISO profile: boot menus, live user, kernel presets, base packages
├── overlay/          System layer shared by the live ISO and installed systems
│   ├── etc/          sysctl, nftables, modprobe, skel (theme and dotfiles), greeter, menus
│   └── usr/          os-release, wallpapers, icons, desktop entries
├── profiles/         Optional package sets: desktop, dev, vm, pentest
├── tools/            The indonux-* command line tools (installed to /usr/bin)
├── branding/         Logo, banner image and the ASCII banner
├── scripts/          Lint, package check, QEMU runner, asset generators
├── tests/            Repository checks
├── docs/             Architecture, install guide, roadmap, release checklist, branding
├── .github/          CI: lint, ISO build for both editions, release upload
├── build.sh          ISO build entry point
└── Makefile
```

## Build

Build on Arch Linux (or in an Arch container started with `--privileged`).

```bash
sudo pacman -S archiso qemu-desktop shellcheck
git clone https://github.com/arraynothere/Indonux-OS.git
cd Indonux-OS
make test               # lint and repository checks
make iso                # standard edition -> out/indonux-*.iso
make iso-pentest        # pentest edition  -> out/indonux-pentest-*.iso
make run                # boot the newest ISO in QEMU
```

Choose profiles yourself: `sudo ./build.sh --profiles "desktop dev vm pentest"`.

## Install

Boot the ISO (VirtualBox, QEMU or a USB stick), open a terminal and run `sudo indonux-install`. Details and VirtualBox settings are in [docs/INSTALL.md](docs/INSTALL.md).

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

MIT for the code in this repository (see [LICENSE](LICENSE)). Bundled packages keep their own licenses.
