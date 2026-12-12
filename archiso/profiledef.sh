#!/usr/bin/env bash
# shellcheck disable=SC2034
# archiso profile definition for Indonux OS.
# build.sh copies this file to the work directory and appends the permissions
# of the Indonux tools and of the live user's home directory.

iso_name="indonux"
iso_label="INDONUX_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Indonux OS <https://github.com/arraynothere/Indonux-OS>"
iso_application="Indonux OS Live/Install"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="indonux"
buildmodes=('iso')
bootmodes=('bios.syslinux'
           'uefi.grub')
arch="x86_64"
kernel_params_x86_64="apparmor=1 lsm=landlock,lockdown,yama,integrity,apparmor,bpf"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d/10-indonux-live"]="0:0:440"
  ["/root"]="0:0:750"
)
