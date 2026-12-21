#!/bin/sh
# mistralfish uninstaller for macOS and Linux.
set -eu

DEST="${VIBE_HOME:-$HOME/.vibe}/plugins/mistralfish"

if [ ! -e "$DEST" ]; then
    echo "mistralfish is not installed at $DEST"
    exit 0
fi

rm -rf "$DEST"
echo "removed $DEST"
echo "note: model aliases in config.toml were left untouched; remove them by hand if you want"
echo "run /reload (or start a new session) in Vibe"
