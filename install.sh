#!/bin/sh
# mistralfish installer for macOS and Linux.
# Copies the plugin into ~/.vibe/plugins/mistralfish and injects the model
# aliases into config.toml if missing (appending marked [[models]] blocks without touching existing ones).
set -eu

SRC="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
VIBE_ROOT="${VIBE_HOME:-$HOME/.vibe}"
DEST="$VIBE_ROOT/plugins/mistralfish"
CONFIG="$VIBE_ROOT/config.toml"

if [ ! -f "$SRC/plugin.json" ]; then
    echo "error: plugin.json not found next to this script - run it from the mistralfish repo" >&2
    exit 1
fi

mkdir -p "$VIBE_ROOT/plugins"
if [ -L "$DEST" ]; then
    echo "error: $DEST is a symlink; remove it first (the installer manages a real directory)" >&2
    exit 1
fi
SRC_REAL="$(CDPATH= cd -- "$SRC" && pwd -P)"
DEST_REAL="$(CDPATH= cd -- "$DEST" 2>/dev/null && pwd -P || true)"
if [ -n "$DEST_REAL" ] && [ "$SRC_REAL" = "$DEST_REAL" ]; then
    echo "error: source and destination are the same directory; run the installer from the repo checkout, not the installed copy" >&2
    exit 1
fi
if [ -e "$DEST/plugin.json" ]; then already=1; else already=0; fi
rm -rf "$DEST/ai.mistral.vibe" "$DEST/skills"
mkdir -p "$DEST"
cp -R "$SRC/plugin.json" "$SRC/ai.mistral.vibe" "$SRC/skills" "$SRC/LICENSE" "$DEST/"
if [ "$already" = 1 ]; then
    echo "updated mistralfish at $DEST"
else
    echo "installed mistralfish to $DEST"
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "warning: python3 not found - model aliases not added to $CONFIG; add the mistralfish-* aliases manually (see README)" >&2
    echo "done. run /reload in Vibe (or start a new session)"
    exit 0
fi

python3 - "$CONFIG" <<'PYEOF'
import sys, os, re, tomllib

config = sys.argv[1]
models = [
    ("mistral-large-4-0", "mistralfish-frontier"),
    ("zai-glm-5-3-flash", "mistralfish-mid"),
    ("mistral-5-flash", "mistralfish-fast"),
    ("deepseek-v4-1-flash-1017", "mistralfish-cheap"),
]

text = open(config).read() if os.path.exists(config) else ""
existing = set()
if text:
    try:
        existing = {m.get("alias") for m in tomllib.loads(text).get("models", [])}
    except Exception:
        pass  # unparseable user config: fall back to substring check below
missing = [(n, a) for n, a in models if a not in existing and f'alias = "{a}"' not in text]
if not missing:
    print(f"model aliases already present in {config}")
    sys.exit(0)

if text:
    open(config + ".bak.mistralfish", "w").write(text)
    print(f"backed up {config} to {config}.bak.mistralfish")

text = text.rstrip("\n") + "\n\n# mistralfish model aliases\n"
for n, a in missing:
    text += f'\n[[models]]  # mistralfish-added\nname = "{n}"\nprovider = "mistral"\nalias = "{a}"\n'

try:
    tomllib.loads(text)
except Exception as e:
    print(f"error: generated config is invalid TOML ({e}); config left unchanged")
    sys.exit(1)
open(config, "w").write(text)
print(f"added aliases to {config}: {', '.join(a for _, a in missing)}")
PYEOF

echo "done. run /reload in Vibe (or start a new session)"
