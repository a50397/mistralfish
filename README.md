# mistralfish for Mistral Vibe

[Slovenčina](./README.sk.md) · English

A multi-model orchestration policy for Mistral Vibe that routes bounded work to
cheap role subagents while the main session keeps planning, approval, integration,
and final judgment. Adapted from [pilotfish](https://github.com/Nanako0129/pilotfish).

## Install

### Scripts (recommended)

```bash
# macOS / Linux
./install.sh        # copies to ~/.vibe/plugins/mistralfish (re-running updates it, overwriting the installed plugin files; a manually symlinked install must be removed first)
./uninstall.sh      # removes it

# Windows (PowerShell)
# If Windows blocks the unsigned script, run it with a one-off bypass:
powershell -ExecutionPolicy Bypass -File .\install.ps1
# (or: Unblock-File .\install.ps1, then .\install.ps1)
.\uninstall.ps1
```

Both honor `VIBE_HOME` if set. 

Then run `/reload` (or `/reload-plugins`) in Vibe.

### Manual

Copy or symlink this directory into your Vibe plugins folder:

```bash
# User-global (available in every project)
ln -s "$(pwd)" ~/.vibe/plugins/mistralfish

# Or project-local (requires trusted folder)
mkdir -p /path/to/project/.vibe/plugins
ln -s "$(pwd)" /path/to/project/.vibe/plugins/mistralfish
```

## Model aliases (variables)

The install scripts also inject the four model aliases below into `config.toml` automatically (idempotent, with a `.bak.mistralfish` backup). You only need the manual block if you install by hand.


The plugin never names a concrete model — agents reference **aliases** like
`mistralfish-frontier`. Define them once in `~/.vibe/config.toml`:

```toml
[[models]]
name = "mistral-large-4-0"
provider = "mistral"
alias = "mistralfish-frontier"

[[models]]
name = "zai-glm-5-3-flash"     # GLM 5.3, hosted on Mistral
provider = "mistral"
alias = "mistralfish-mid"

[[models]]
name = "mistral-5-flash"
provider = "mistral"
alias = "mistralfish-fast"

[[models]]
name = "deepseek-v4-1-flash-1017"  # DeepSeek V4.1 Flash, hosted on Mistral
provider = "mistral"
alias = "mistralfish-cheap"
```

When Mistral (or another provider) changes models, update the `name` under the
alias — the plugin files never change.

| Alias | Suggested model | Used by |
|---|---|---|
| `mistralfish-frontier` | Mistral Large 4 | plan-verifier, security-reviewer, verifier, security-executor, test-writer, mfpanel-frontier |
| `mistralfish-mid` | GLM 5.3 | executor, second-opinion, mfpanel-mid |
| `mistralfish-fast` | Mistral 5 Flash | mech-executor, mfpanel-fast |
| `mistralfish-cheap` | DeepSeek V4.1 Flash | scout, mfpanel-cheap |

## Usage

- **Active by default**: once installed under `~/.vibe/plugins/mistralfish`, a
  `session_start` hook injects the full orchestration policy into every session
  (startup, resume, clear, fork) — no `/mistralfish` needed. To get only the
  condensed reminder instead, point the hook command at
  `ai.mistral.vibe/policy/ambient.json`.
- **Full policy on demand**: the skill is also loadable with `/mistralfish`.
- **Delegate**: spawn subagents by `config_name`, e.g. `mistralfish:scout`,
  `mistralfish:executor`, `mistralfish:verifier`.
- **Model aliases required**: spawning fails with an unknown-model error until
  the four aliases are defined in `~/.vibe/config.toml` (see above).
- **Vibe-specific addition**: `mistralfish:second-opinion` (cross-model-family
  review); the main session
  reconciles its verdict with the primary reviewer's.
- **Review panel**: load `/mistralfish:mfpanel-review` to run the four-model
  independent review panel (frontier / mid / fast / cheap) over a diff or PR and
  reconcile structured findings.

## Structure

```
mistralfish/ (this repository root)
├── plugin.json                              # Agent Plugins 1.0 manifest
├── LICENSE
├── install.sh / uninstall.sh                # macOS + Linux
├── install.ps1 / uninstall.ps1              # Windows
├── skills/
│   ├── mistralfish/SKILL.md                 # Full orchestration policy (/mistralfish)
│   └── mfpanel-review/SKILL.md                # Multi-model review panel (/mistralfish:mfpanel-review)
└── ai.mistral.vibe/
    ├── hooks.toml                           # session_start ambient activation
    ├── policy/{full,ambient}.json           # full.json injected at session start (default)
    ├── knowledge/orchestration-policy/      # Reference knowledge base
    └── agents/                              # 13 subagents (TOML)
        ├── scout.toml
        ├── plan-verifier.toml
        ├── second-opinion.toml
        ├── security-reviewer.toml
        ├── mech-executor.toml
        ├── executor.toml
        ├── test-writer.toml
        ├── verifier.toml
        ├── security-executor.toml
        └── mfpanel-{frontier,mid,fast,cheap}.toml
```
