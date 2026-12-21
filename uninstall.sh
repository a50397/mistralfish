#!/bin/sh
# mistralfish uninstaller for macOS and Linux.
# Removes the plugin and strips the mistralfish model aliases from config.toml.
set -eu

VIBE_ROOT="${VIBE_HOME:-$HOME/.vibe}"
DEST="$VIBE_ROOT/plugins/mistralfish"
CONFIG="$VIBE_ROOT/config.toml"

if [ -e "$DEST" ]; then
    rm -rf "$DEST"
    echo "removed $DEST"
else
    echo "mistralfish is not installed at $DEST"
fi

python3 - "$CONFIG" <<'PYEOF'
import sys, re, os

config = sys.argv[1]
if not os.path.exists(config):
    sys.exit(0)
text = open(config).read()
if "mistralfish-" not in text:
    print(f"no mistralfish aliases in {config}")
    sys.exit(0)

open(config + ".bak.mistralfish", "w").write(text)

# Remove only [[models]] blocks whose header line carries # mistralfish-added; never touch user blocks or alias lines
# (only blocks that contained a mistralfish alias).
blocks = re.split(r'(?m)^(?=\[\[models\]\])', text)
out = []
for b in blocks:
    if re.match(r'\s*\[\[models\]\]\s*#\s*mistralfish-added\s*$', b.split("\n")[0]):
        continue  # block created by install.sh -> remove entirely
    out.append(b)
text = "".join(out)
text = re.sub(r"# mistralfish model aliases\r?\n", "", text)
import tomllib
try:
    tomllib.loads(text)
except Exception as e:
    print(f"error: result is invalid TOML ({e}); config left unchanged")
    sys.exit(1)
open(config, "w").write(text)
print(f"removed mistralfish aliases from {config} (backup: {config}.bak.mistralfish)")
PYEOF

echo "run /reload (or start a new session) in Vibe"
