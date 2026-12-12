# Security Policy

## Reporting a vulnerability

Do not open a public issue for a security problem. Use **GitHub Security Advisories** (the *Security* tab, then *Report a vulnerability*) on this repository. We aim to reply within 7 days.

## Scope

- Build scripts, the `indonux-*` tools and the default configuration in `overlay/` and `archiso/airootfs/`.
- Vulnerabilities in upstream packages should be reported to Arch Linux or to the upstream project.

## Default hardening

- Firewall drops all inbound connections except replies to outbound traffic.
- No network service listens by default.
- `linux-hardened` kernel, strict sysctl settings, AppArmor and auditd enabled.
- Rarely used protocols and filesystems are disabled.
- Pentest tools are installed only in the pentest edition.

## Known live-session trade-offs

The live ISO uses an automatic login with a passwordless `sudo` for the live user. `indonux-install` removes both from the installed system.
