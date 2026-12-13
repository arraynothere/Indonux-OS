#!/usr/bin/env bash
# Build the Indonux ISO with archiso.
# Usage: sudo ./build.sh [--profiles "desktop dev vm"] [--out DIR] [--work DIR] [--sign]
#
# Signing: with --sign, the checksum is signed with the GPG key given in the
# INDONUX_GPG_KEY environment variable.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(cat "${ROOT}/VERSION")"
PROFILES="desktop dev vm"
OUT="${ROOT}/out"
WORK="${ROOT}/work"
SIGN=0

die() { echo "[indonux-build] ERROR: $*" >&2; exit 1; }
log() { echo "[indonux-build] $*"; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profiles) PROFILES="${2:-}"; shift 2 ;;
    --out)      OUT="$(realpath -m "${2:-}")"; shift 2 ;;
    --work)     WORK="$(realpath -m "${2:-}")"; shift 2 ;;
    --sign)     SIGN=1; shift ;;
    -h|--help)  sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)          die "unknown argument: $1" ;;
  esac
done

[[ $EUID -eq 0 ]] || die "must run as root (use sudo)"
command -v mkarchiso >/dev/null || die "mkarchiso not found (pacman -S archiso)"
[[ "${SIGN}" -eq 0 || -n "${INDONUX_GPG_KEY:-}" ]] || die "--sign needs INDONUX_GPG_KEY"

for p in ${PROFILES}; do
  [[ -f "${ROOT}/profiles/${p}.txt" ]] || die "unknown profile: ${p}"
done
has_profile() { [[ " ${PROFILES} " == *" $1 "* ]]; }

PROFILE_DIR="${WORK}/profile"
STAGE="${WORK}/overlay"
AIROOTFS="${PROFILE_DIR}/airootfs"

log "version ${VERSION}, profiles: ${PROFILES}"
rm -rf "${PROFILE_DIR}" "${STAGE}" "${WORK}/tmp"
mkdir -p "${PROFILE_DIR}" "${STAGE}" "${OUT}"
cp -a "${ROOT}/archiso/." "${PROFILE_DIR}/"
rm -f "${PROFILE_DIR}/live-only.txt"
mkdir -p "${AIROOTFS}"
# Older versions shipped custom mkinitcpio presets; the live profile now relies on the
# archiso drop-in only, so make sure no stale preset ends up in the image.
rm -rf "${AIROOTFS}/etc/mkinitcpio.d"

# --- Merge package lists ---------------------------------------------------
merged="${WORK}/packages.merged"
{
  grep -Ev '^\s*(#|$)' "${ROOT}/archiso/packages.x86_64"
  for p in ${PROFILES}; do
    grep -Ev '^\s*(#|$)' "${ROOT}/profiles/${p}.txt"
  done
} | awk '!seen[$0]++' > "${merged}"
cp "${merged}" "${PROFILE_DIR}/packages.x86_64"

# --- Stage the shared system layer -------------------------------------------
cp -a "${ROOT}/overlay/." "${STAGE}/"
install -d "${STAGE}/usr/share/indonux/ascii" "${STAGE}/usr/bin"
cp -a "${ROOT}/branding/ascii/." "${STAGE}/usr/share/indonux/ascii/"
install -m 0755 "${ROOT}"/tools/indonux-* "${STAGE}/usr/bin/"
echo "${VERSION}" > "${STAGE}/usr/share/indonux/version"
grep -vxFf <(grep -Ev '^\s*(#|$)' "${ROOT}/archiso/live-only.txt") "${merged}" \
  > "${STAGE}/usr/share/indonux/packages.installed" || true

# Wallpaper for every common monitor name (XFCE keys the setting by monitor).
wp=/usr/share/backgrounds/indonux/indonux-default-1920x1080.png
xml="${STAGE}/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml"
{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo '<channel name="xfce4-desktop" version="1.0">'
  echo '  <property name="backdrop" type="empty">'
  echo '    <property name="screen0" type="empty">'
  for m in 0 1 Virtual-1 Virtual1 VGA-1 VGA1 HDMI-1 HDMI-A-1 DP-1 eDP-1 eDP1 LVDS-1 DVI-D-1 Virtual-0; do
    echo "      <property name=\"monitor${m}\" type=\"empty\">"
    for w in 0 1 2 3; do
      echo "        <property name=\"workspace${w}\" type=\"empty\">"
      echo '          <property name="color-style" type="int" value="0"/>'
      echo '          <property name="image-style" type="int" value="5"/>'
      echo "          <property name=\"last-image\" type=\"string\" value=\"${wp}\"/>"
      echo '        </property>'
    done
    echo '      </property>'
  done
  echo '    </property>'
  echo '  </property>'
  echo '</channel>'
} > "${xml}"

# Pentest menu launchers (Kali-style categories), only for the pentest profile.
if has_profile pentest; then
  while IFS='|' read -r id name cmd cat term comment; do
    [[ -z "${id}" || "${id}" == \#* ]] && continue
    t=false; [[ "${term}" == yes ]] && t=true
    exec_line="${cmd}"
    [[ "${t}" == true ]] && exec_line="sh -c \"${cmd}; exec zsh\""
    cat > "${STAGE}/usr/share/applications/indonux-pt-${id}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${name}
Comment=${comment}
Exec=${exec_line}
Icon=indonux
Terminal=${t}
Categories=X-Indonux-Pentest-${cat};
EOF
  done < "${ROOT}/profiles/pentest-menu.tsv"
fi

# --- Place the files in the live image ---------------------------------------
# mkarchiso copies airootfs BEFORE it installs packages, so airootfs must not
# contain files that a package owns (for example /usr/lib/os-release or
# /etc/nftables.conf): pacman would abort with "conflicting files".
# Only the tools and the /usr/share/indonux data go in directly. The rest of the
# layer is stored in /usr/share/indonux/overlay and applied after the packages
# are installed by archiso/airootfs/etc/pacman.d/hooks/99-indonux-apply-overlay.hook.
# The same copy is used by indonux-install for installed systems.
install -d "${AIROOTFS}/usr/bin" "${AIROOTFS}/usr/share/indonux/overlay"
cp -a "${STAGE}/usr/bin/." "${AIROOTFS}/usr/bin/"
cp -a "${STAGE}/usr/share/indonux/." "${AIROOTFS}/usr/share/indonux/"
cp -a "${STAGE}/." "${AIROOTFS}/usr/share/indonux/overlay/"
# The live user's home directory is created by mkarchiso from /etc/skel.

# --- Permissions (mkarchiso does not keep file modes) -------------------------
{
  echo
  echo '# Added by build.sh'
  for t in "${ROOT}"/tools/indonux-*; do
    echo "file_permissions+=([\"/usr/bin/$(basename "${t}")\"]=\"0:0:755\")"
  done
} >> "${PROFILE_DIR}/profiledef.sh"

if has_profile pentest; then
  sed -i 's/^iso_name=.*/iso_name="indonux-pentest"/' "${PROFILE_DIR}/profiledef.sh"
fi

# --- Services ------------------------------------------------------------------
SYSTEMD="${AIROOTFS}/etc/systemd/system"
install -d "${SYSTEMD}/multi-user.target.wants"
for svc in NetworkManager nftables apparmor auditd; do
  ln -sf "/usr/lib/systemd/system/${svc}.service" "${SYSTEMD}/multi-user.target.wants/${svc}.service"
done
# The live system needs an initialized pacman keyring (archinstall and pacman
# fail signature checks without it) and a synchronized clock.
ln -sf ../pacman-init.service "${SYSTEMD}/multi-user.target.wants/pacman-init.service"
install -d "${SYSTEMD}/sysinit.target.wants"
for svc in systemd-timesyncd systemd-time-wait-sync; do
  ln -sf "/usr/lib/systemd/system/${svc}.service" "${SYSTEMD}/sysinit.target.wants/${svc}.service"
done
if has_profile dev; then
  ln -sf /usr/lib/systemd/system/docker.service "${SYSTEMD}/multi-user.target.wants/docker.service"
fi
if has_profile vm; then
  for svc in vboxservice vmtoolsd; do
    ln -sf "/usr/lib/systemd/system/${svc}.service" "${SYSTEMD}/multi-user.target.wants/${svc}.service"
  done
fi
if has_profile desktop; then
  ln -sf /usr/lib/systemd/system/lightdm.service "${SYSTEMD}/display-manager.service"
fi

# --- Build -------------------------------------------------------------------------
export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-$(git -C "${ROOT}" log -1 --format=%ct 2>/dev/null || date +%s)}"
log "SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH}"
log "running mkarchiso"
mkarchiso -v -w "${WORK}/tmp" -o "${OUT}" "${PROFILE_DIR}"

log "writing checksums"
(
  cd "${OUT}"
  for f in indonux*.iso; do
    sha256sum "${f}" > "${f}.sha256"
    if [[ "${SIGN}" -eq 1 ]]; then
      gpg --batch --yes --local-user "${INDONUX_GPG_KEY}" --detach-sign --armor "${f}.sha256"
    fi
  done
)

log "done:"
ls -lh "${OUT}"
