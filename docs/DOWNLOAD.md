# Downloading Indonux

Releases are published on GitHub: <https://github.com/arraynothere/Indonux-OS/releases>

Each edition has its own files:

| Edition | File names |
|---------|------------|
| Standard | `indonux-<date>-x86_64.iso...` |
| Pentest | `indonux-pentest-<date>-x86_64.iso...` |

GitHub does not accept release files of 2 GiB or more, so an ISO that is larger is published as numbered parts (`.iso.part00`, `.iso.part01`, ...). Download every part of the edition you want plus its `.sha256` file, then join the parts.

## Linux and macOS

```bash
cat indonux-<date>-x86_64.iso.part* > indonux-<date>-x86_64.iso
sha256sum -c indonux-<date>-x86_64.iso.sha256
```

## Windows (Command Prompt, in the download folder)

```bat
copy /b indonux-<date>-x86_64.iso.part00 + indonux-<date>-x86_64.iso.part01 indonux-<date>-x86_64.iso
certutil -hashfile indonux-<date>-x86_64.iso SHA256
```

The printed hash must match the one inside the `.sha256` file. Then continue with [INSTALL.md](INSTALL.md).
