#!/bin/sh

set -eu

if [ "$#" -eq 0 ]; then
  echo "Usage: $0 COMMAND [ARG ...]" >&2
  exit 2
fi

exec env -i \
  HOME="$HOME" \
  USER="${USER-}" \
  LOGNAME="${LOGNAME-${USER-}}" \
  SHELL="${SHELL-/bin/bash}" \
  PATH="/usr/bin:/bin" \
  TERM="${TERM-dumb}" \
  DISPLAY="${DISPLAY-}" \
  WAYLAND_DISPLAY="${WAYLAND_DISPLAY-}" \
  XAUTHORITY="${XAUTHORITY-}" \
  XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR-/run/user/$(id -u)}" \
  XDG_DATA_HOME="$HOME/.local/share" \
  XDG_DATA_DIRS="$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share" \
  XDG_CONFIG_HOME="$HOME/.config" \
  XDG_CACHE_HOME="$HOME/.cache" \
  DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS-}" \
  "$@"
