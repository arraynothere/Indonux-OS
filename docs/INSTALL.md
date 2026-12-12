# Installing Indonux

## Requirements

| | Minimum | Recommended |
|---|---|---|
| RAM | 2 GB (4 GB for the desktop live session) | 8 GB |
| Disk | 25 GB | 60 GB or more |
| CPU | x86_64, 2 cores | 4 cores |
| Firmware | BIOS or UEFI | UEFI |

These are estimates until the first ISO is built and measured.

## VirtualBox

1. New VM: type `Linux`, version `Arch Linux (64-bit)`.
2. RAM: 4096 MB or more. Disk: 40 GB or more (VDI, dynamically allocated).
3. System > Motherboard: enable **EFI**. Processor: 2 or more CPUs.
4. Display: Graphics Controller **VMSVGA**, Video Memory 128 MB.
5. Storage: attach the Indonux ISO to the optical drive and boot.

The `vm` profile installs the VirtualBox guest tools (`virtualbox-guest-utils`) so screen resizing and the shared clipboard work. The guest kernel modules are part of the mainline kernel, so no extra modules are needed.

## QEMU

```bash
make run          # boots the newest ISO in out/ with UEFI and KVM
```

## USB stick

```bash
sudo dd if=indonux-<date>-x86_64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

Replace `/dev/sdX` with your USB device. This erases it. Verify the checksum first: `sha256sum -c indonux-*.iso.sha256`.

## Install to disk

1. Boot the live ISO. You are logged in as `indonux` (no password).
2. Open a terminal and run `sudo indonux-install`.
3. In archinstall choose btrfs, LUKS2 encryption, the `linux-hardened` kernel, the Minimal profile and NetworkManager.
4. Do not reboot when archinstall finishes. The installer then applies the Indonux layer automatically.
5. Reboot, log in, and run `indonux-harden audit`.
