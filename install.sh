#!/bin/sh
# mistralfish installer for macOS and Linux.
# Copies the plugin into ~/.vibe/plugins/mistralfish so Vibe loads it in every session.
set -eu

SRC="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
DEST="${VIBE_HOME:-$HOME/.vibe}/plugins/mistralfish"

if [ ! -f "$SRC/plugin.json" ]; then
    echo "error: run this script from the plugin-vibe directory (plugin.json not found next to it)" >&2
    exit 1
fi

if [ -e "$DEST" ]; then
    echo "mistralfish already installed at $DEST"
    echo "remove it first with uninstall.sh, or start Vibe and run /reload"
    exit 0
fi

mkdir -p "$(dirname "$DEST")"
cp -R "$SRC" "$DEST"
echo "installed mistralfish to $DEST"
echo "next: define the four model aliases (mistralfish-frontier/-mid/-fast/-cheap) in ${VIBE_HOME:-$HOME/.vibe}/config.toml, then run /reload in Vibe"
