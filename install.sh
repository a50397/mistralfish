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
    echo "error: plugin.json not found next to this script — run it from the mistralfish repo" >&2
    exit 1
fi

mkdir -p "$VIBE_ROOT/plugins"
if [ -e "$DEST" ]; then
    echo "mistralfish already installed at $DEST"
else
    mkdir -p "$DEST"
    cp -R "$SRC/plugin.json" "$SRC/ai.mistral.vibe" "$SRC/skills" "$SRC/LICENSE" "$DEST/"
    echo "installed mistralfish to $DEST"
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
