# mistralfish for Mistral Vibe

[Slovenčina](./README.sk.md) · English

A multi-model orchestration policy for Mistral Vibe that routes bounded work to
cheap role subagents while the main session keeps planning, approval, integration,
and final judgment. Adapted from [pilotfish](https://github.com/Nanako0129/pilotfish).

## What changed from the Claude Code original

| mistralfish (Claude Code) | mistralfish (Vibe) |
|---|---|
| `.claude-plugin/plugin.json` + markdown agents | Native Agent Plugins 1.0 `plugin.json` + TOML subagents |
| `Agent` tool with `model`/`effort` frontmatter | `agents.spawn` with `config_name`; model pinned as `activeModel`, effort as `thinking` |
| SessionStart shell hook → `CLAUDE.md` policy block | `session_start` hook → `additional_context` + loadable `/mistralfish` skill |
| `opus` / `sonnet` / `haiku` | `mistralfish-frontier` / `mistralfish-mid` / `mistralfish-cheap` aliases |
| `disallowedTools: Agent` | `disabledTools = ["agents_spawn"]` |

## Install

### Scripts (recommended)

```bash
# macOS / Linux
./install.sh        # copies to ~/.vibe/plugins/mistralfish
./uninstall.sh      # removes it

# Windows (PowerShell)
.\install.ps1
.\uninstall.ps1
```

Both honor `VIBE_HOME` if set. Then run `/reload` (or `/reload-plugins`) in Vibe.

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

The plugin never names a concrete model — agents reference **aliases** like
`mistralfish-frontier`. Define them once in `~/.vibe/config.toml`:

```toml
[[models]]
name = "mistral-large-4-0"
provider = "mistral"
alias = "mistralfish-frontier"

[[models]]
name = "glm-5.3"                  # via your GLM provider/endpoint
provider = "glm"
alias = "mistralfish-mid"

[[models]]
name = "mistral-5-flash"
provider = "mistral"
alias = "mistralfish-fast"

[[models]]
name = "deepseek-flash"      # via your DeepSeek provider/endpoint
provider = "deepseek"
alias = "mistralfish-cheap"
```

When Mistral (or another provider) changes models, update the `name` under the
alias — the plugin files never change.

| Alias | Suggested model | Used by |
|---|---|---|
| `mistralfish-frontier` | Mistral Large 4 | plan-verifier, security-reviewer, verifier, security-executor |
| `mistralfish-mid` | GLM 5.3 | executor, second-opinion |
| `mistralfish-fast` | Mistral 5 Flash | mech-executor |
| `mistralfish-cheap` | DeepSeek V4.1 Flash | scout |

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
  review) has no equivalent in the original Claude Code plugin; the main session
  reconciles its verdict with the primary reviewer's.
- **Review panel**: load `/mistralfish:panel-review` to run the four-model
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
│   └── panel-review/SKILL.md                # Multi-model review panel (/mistralfish:panel-review)
└── ai.mistral.vibe/
    ├── hooks.toml                           # session_start ambient activation
    ├── policy/ambient.json                  # Condensed reminder injected at start
    ├── knowledge/orchestration-policy/      # Reference knowledge base
    └── agents/                              # 12 subagents (TOML)
        ├── scout.toml
        ├── plan-verifier.toml
        ├── second-opinion.toml
        ├── security-reviewer.toml
        ├── mech-executor.toml
        ├── executor.toml
        ├── verifier.toml
        ├── security-executor.toml
        └── panel-{frontier,mid,fast,cheap}.toml
```
