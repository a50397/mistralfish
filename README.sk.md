# mistralfish pre Mistral Vibe

Viacmodelová orchestračná policy pre Mistral Vibe, ktorá smeruje ohraničenú prácu
na lacné role subagentov, zatiaľ čo hlavná session ponecháva plánovanie, schvaľovanie,
integráciu a konečné rozhodovanie. Upravené z [pilotfish](https://github.com/Nanako0129/pilotfish).

## Inštalácia

### Skripty (odporúčané)

```bash
# macOS / Linux
./install.sh        # skopíruje do ~/.vibe/plugins/mistralfish (opakované spustenie ho aktualizuje a prepíše nainštalované súbory pluginu; manuálne prepojenú inštaláciu najprv odstráňte)
./uninstall.sh      # odstráni

# Windows (PowerShell)
# Ak Windows blokuje nepodpísaný skript, spusti ho s jednorazovým obídením:
powershell -ExecutionPolicy Bypass -File .\install.ps1
# (alebo: Unblock-File .\install.ps1, potom .\install.ps1)
.\uninstall.ps1
```

Skripty rešpektujú `VIBE_HOME`. 

Potom spusti `/reload` (alebo `/reload-plugins`) vo Vibe.

### Manuálne

```bash
# Globálne pre používateľa (dostupné v každom projekte)
ln -s "$(pwd)" ~/.vibe/plugins/mistralfish

# Alebo projektové (vyžaduje dôveryhodný priečinok)
mkdir -p /path/to/project/.vibe/plugins
ln -s "$(pwd)" /path/to/project/.vibe/plugins/mistralfish
```

## Aliasy modelov (premenné)

Inštalačné skripty automaticky doplnia štyri aliasy modelov nižšie do `config.toml` (idempotentne, so zálohou `.bak.mistralfish`). Manuálny blok je potrebný, len pri manuálnej inštalácii.


Plugin nikdy nepomenúva konkrétny model — agenti používajú **aliasy** ako
`mistralfish-frontier`. Definujú sa v `~/.vibe/config.toml`:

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

Keď sa modely na strane Mistralu zmenia, aktualizuj `name` pod aliasom — plugin sa nemení.

| Alias | Odporúčaný model | Používajú |
|---|---|---|
| `mistralfish-frontier` | Mistral Large 4 | plan-verifier, security-reviewer, verifier, security-executor, test-writer, mfpanel-frontier |
| `mistralfish-mid` | GLM 5.3 | executor, second-opinion, mfpanel-mid |
| `mistralfish-fast` | Mistral 5 Flash | mech-executor, mfpanel-fast |
| `mistralfish-cheap` | DeepSeek V4.1 Flash | scout, mfpanel-cheap |

## Použitie

- **Aktívne automaticky**: po inštalácii do `~/.vibe/plugins/mistralfish` injektuje
  `session_start` hook kompletnú analytickú policy do každej session
  (startup, resume, clear, fork). Na kompletnú policy nie je potrebné `/mistralfish`.
- **Policy na požiadanie**: skill sa dá načítať aj cez `/mistralfish`.
- **Delegovanie**: subagenti sa spúšťajú podľa `config_name`, napr. `mistralfish:scout`,
  `mistralfish:executor`, `mistralfish:verifier`.
- **Aliasy modelov sú povinné**: spúšťanie zlyhá s chybou neznámeho modelu, kým
  štyri aliasy nezadefinuješ v `~/.vibe/config.toml`.
- **Špecifické pre Vibe**: `mistralfish:second-opinion` (posúdenie druhou rodinou
  modelov) .
- **Review panel**: `/mistralfish:mfpanel-review` spustí štvormodelový nezávislý
  review panel (frontier / mid / fast / cheap) nad diffom alebo PR.

## Jazyk

Hlavná session aj všetci agenti odpovedajú v tom istom jazyku, v ktorom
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
│   └── mfpanel-review/SKILL.md
└── ai.mistral.vibe/
    ├── hooks.toml
    ├── policy/{full,ambient}.json
    ├── knowledge/orchestration-policy/
    └── agents/                              # 13 subagentov (TOML)
```
