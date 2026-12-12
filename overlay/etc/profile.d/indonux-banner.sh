# shellcheck shell=sh
# Print the Indonux banner in interactive login shells.
# Set INDONUX_NO_BANNER=1 to disable it.
case "$-" in
  *i*)
    if [ -t 1 ] && [ -z "${INDONUX_NO_BANNER:-}" ] && [ -r /usr/share/indonux/ascii/banner.ansi ]; then
      cat /usr/share/indonux/ascii/banner.ansi
      echo
    fi
    ;;
esac
