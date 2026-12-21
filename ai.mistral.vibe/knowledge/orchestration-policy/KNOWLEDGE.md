---
name: orchestration-policy
description: "Full mistralfish orchestration policy for Mistral Vibe — routing rules, role lifecycle, dispatch brakes, recovery, and authority boundaries. Reference when the mistralfish skill is loaded."
display_name: "mistralfish Orchestration Policy"
icon: fish
---

# mistralfish Orchestration Policy (Vibe)

This knowledge base mirrors the `mistralfish` skill. The skill is the authoritative
source; load it with `/mistralfish`.

## Role map

| config_name | Model alias | Thinking | Purpose |
|---|---|---|---|
| `mistralfish:scout` | `mistralfish-cheap` | low | Read-only recon |
| `mistralfish:plan-verifier` | `mistralfish-frontier` | medium | Pre-approval plan review → READY/REVISE |
| `mistralfish:second-opinion` | `mistralfish-mid` | high | Cross-family second opinion |
| `mistralfish:security-reviewer` | `mistralfish-frontier` | high | Read-only security evidence |
| `mistralfish:mech-executor` | `mistralfish-fast` | low | Fully-specified mechanical work |
| `mistralfish:executor` | `mistralfish-mid` | medium | Bounded implementation with judgment |
| `mistralfish:verifier` | `mistralfish-frontier` | medium | Fresh-context verification → CONFIRMED/REFUTED/INCONCLUSIVE |
| `mistralfish:security-executor` | `mistralfish-frontier` | medium | Approved security implementation |

## Model aliases (the plugin's variables)

Agents reference aliases, not concrete models. Define them once in `~/.vibe/config.toml`:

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

When a model changes on Mistral's side, update the `name` under the alias — the plugin never changes.

## Mapping from the original Claude Code plugin

| mistralfish original | Vibe alias | Suggested model |
|---|---|---|
| opus (frontier) | `mistralfish-frontier` | Mistral Large 4 |
| sonnet (execution) | `mistralfish-mid` | GLM 5.3 |
| haiku (recon) | `mistralfish-cheap` | DeepSeek V4.1 Flash |
| — (mechanical) | `mistralfish-fast` | Mistral 5 Flash |
| effort low/medium/high | thinking low/medium/high | — |

## Core rules (condensed)

1. Interaction shape first: co_discover → explore_then_plan → execute.
2. Risk triggers review, not file count.
3. Main owns plan/approval/integration; roles are leaf and bounded.
4. Security work: security-reviewer before approval, security-executor after.
5. Verifier verdicts are evidence, not authority.
6. Scout findings are inputs, not verified outcomes.
7. Never delegate single-file reads, final decisions, or plan synthesis.
