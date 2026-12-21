# mistralfish pre Mistral Vibe

Viacmodelová orchestračná policy pre Mistral Vibe, ktorá smeruje ohraničenú prácu
na lacné role subagentov, zatiaľ čo hlavná session ponecháva plánovanie, schvaľovanie,
integráciu a konečné rozhodovanie. Upravené z [pilotfish](https://github.com/Nanako0129/pilotfish).

## Čo sa zmenilo oproti pôvodnému Claude Code pluginu

| mistralfish (Claude Code) | mistralfish (Vibe) |
|---|---|
| `.claude-plugin/plugin.json` + markdown agenti | Natívny Agent Plugins 1.0 `plugin.json` + TOML subagenti |
| `Agent` tool s `model`/`effort` frontmatter | `agents.spawn` s `config_name`; model fixovaný ako `activeModel`, úsilie ako `thinking` |
| SessionStart shell hook → blok v `CLAUDE.md` | `session_start` hook → `additional_context` + skill `/mistralfish` |
| `opus` / `sonnet` / `haiku` | aliasy `mistralfish-frontier` / `mistralfish-mid` / `mistralfish-cheap` |
| `disallowedTools: Agent` | `disabledTools = ["agents_spawn"]` |

## Inštalácia

### Skripty (odporúčané)

```bash
# macOS / Linux
./install.sh        # skopíruje do ~/.vibe/plugins/mistralfish
./uninstall.sh      # odstráni

# Windows (PowerShell)
.\install.ps1
.\uninstall.ps1
```

Skripty rešpektujú `VIBE_HOME`. Potom spusti `/reload` (alebo `/reload-plugins`) vo Vibe.

### Manuálne

```bash
# Globálne pre používateľa (dostupné v každom projekte)
ln -s "$(pwd)" ~/.vibe/plugins/mistralfish

# Alebo projektové (vyžaduje dôveryhodný priečinok)
mkdir -p /path/to/project/.vibe/plugins
ln -s "$(pwd)" /path/to/project/.vibe/plugins/mistralfish
```

## Aliasy modelov (premenné)

Plugin nikdy nepomenúva konkrétny model — agenti používajú **aliasy** ako
`mistralfish-frontier`. Definuj ich raz v `~/.vibe/config.toml`:

```toml
[[models]]
name = "mistral-large-4-0"
provider = "mistral"
alias = "mistralfish-frontier"

[[models]]
name = "glm-5.3"                  # cez vášho GLM providera
provider = "glm"
alias = "mistralfish-mid"

[[models]]
name = "mistral-5-flash"
provider = "mistral"
alias = "mistralfish-fast"

[[models]]
name = "deepseek-flash"      # cez vášho DeepSeek providera
provider = "deepseek"
alias = "mistralfish-cheap"
```

Keď sa modely na strane Mistralu zmenia, aktualizuj `name` pod aliasom — plugin sa nemení.

| Alias | Odporúčaný model | Používajú |
|---|---|---|
| `mistralfish-frontier` | Mistral Large 4 | plan-verifier, security-reviewer, verifier, security-executor |
| `mistralfish-mid` | GLM 5.3 | executor, second-opinion |
| `mistralfish-fast` | Mistral 5 Flash | mech-executor |
| `mistralfish-cheap` | DeepSeek V4.1 Flash | scout |

## Použitie

- **Aktívne automaticky**: po inštalácii do `~/.vibe/plugins/mistralfish` vstrekne
  `session_start` hook kompletnú orch Analytickú policy do každej session
  (startup, resume, clear, fork). Na kompletnú policy nie je potrebné `/mistralfish`.
- **Policy na požiadanie**: skill sa dá načítať aj cez `/mistralfish`.
- **Delegovanie**: subagenti sa spúšťajú podľa `config_name`, napr. `mistralfish:scout`,
  `mistralfish:executor`, `mistralfish:verifier`.
- **Aliasy modelov sú povinné**: spúšťanie zlyhá s chybou neznámeho modelu, kým
  štyri aliasy nezadefinuješ v `~/.vibe/config.toml`.
- **Špecifické pre Vibe**: `mistralfish:second-opinion` (posúdenie druhou rodinou
  modelov) nemá ekvivalent v pôvodnom Claude Code plugine.
- **Review panel**: `/mistralfish:panel-review` spustí štvormodelový nezávislý
  review panel (frontier / mid / fast / cheap) nad diffom alebo PR.

## Jazyk

Hlavná session aj všetci roloví agenti odpovedajú v tom istom jazyku, v ktorom
píše používateľ.

## Štruktúra

```
mistralfish/ (koreň tohto repozitára)
├── plugin.json
├── LICENSE
├── install.sh / uninstall.sh
├── install.ps1 / uninstall.ps1
├── skills/
│   ├── mistralfish/SKILL.md
│   └── panel-review/SKILL.md
└── ai.mistral.vibe/
    ├── hooks.toml
    ├── policy/{full,ambient}.json
    ├── knowledge/orchestration-policy/
    └── agents/                              # 12 subagentov (TOML)
```
