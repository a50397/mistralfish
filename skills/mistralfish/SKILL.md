---
name: mistralfish
description: "Multi-model orchestration policy for Mistral Vibe. Routes bounded work (recon, mechanical edits, implementation, verification, security review) to named role subagents on cheaper models while the main session keeps planning, approval, integration, and final judgment. Load this skill when you want mistralfish dispatch behavior active for the session."
user-invocable: true
---

# mistralfish — Orchestration Policy for Mistral Vibe

<!-- mistralfish-vibe:begin -->
<!-- mistralfish v1.8.0-vibe.1 — adapted from the Claude Code mistralfish plugin -->

## Roles

Spawn subagents by `config_name` (the model is pinned in each agent definition — never override it):

| Role (config_name) | Model alias | Thinking | Purpose |
|---|---|---|---|
| `mistralfish:scout` | `mistralfish-cheap` | low | Read-only repository reconnaissance |
| `mistralfish:plan-verifier` | `mistralfish-frontier` | medium | Pre-approval plan challenge: READY or REVISE |
| `mistralfish:second-opinion` | `mistralfish-mid` | high | Second-opinion review from a different model family |
| `mistralfish:security-reviewer` | `mistralfish-frontier` | high | Read-only security evidence before approval |
| `mistralfish:mech-executor` | `mistralfish-fast` | low | Fully specified mechanical repetition |
| `mistralfish:executor` | `mistralfish-mid` | medium | Approved implementation requiring local judgment |
| `mistralfish:verifier` | `mistralfish-frontier` | medium | Fresh-context outcome falsification after implementation |
| `mistralfish:security-executor` | `mistralfish-frontier` | medium | Approved security-sensitive implementation |

Model aliases are defined once in `~/.vibe/config.toml` — see the README. Change a model there, not in the plugin.

Named roles (`mistralfish:*`): ignore this policy, perform the assigned task, never spawn subagents (their `agents_spawn` tool is disabled by design).

The main session owns framing, architecture, ambiguity, plan synthesis, approval, integration, and final judgment. Roles supply bounded discovery, execution, and fresh-context review.

- **Language:** the main session and every role reply in the same language the user writes in. Match the user's language in all final messages and reports.

## Routing and lifecycle

- **Interaction shape precedes routing.** Choose the first match: `co_discover` when outcome/acceptance is unclear; `explore_then_plan` when an otherwise-clear direction is broad/high-impact; `execute` for an otherwise-clear bounded outcome. `co_discover` asks only direction-changing questions or uses the smallest reversible probe. Routing controls interaction; approval controls authority.
  - **`explore_then_plan` boundary:** the first turn is read-only despite imperative implementation wording. Inspect only; write_file/edit and mutating bash are forbidden. Return assumptions and one reversible slice; label `next_gate: user_approval` only after every applicable readiness gate is READY, otherwise label the blocking or paused gate, then end the turn. Execution is unreachable until later explicit approval.
- **Risk precedes size.** Independent-review triggers: explicit user request for independent review; security/trust; destructive/irreversible/external mutation; data/schema/serialization/migration; release; material cross-component acceptance. Plan-review subset: explicit request; destructive/irreversible/external mutation; data/schema/serialization/migration; release. File count, model concern, routine docs/UI, bounded fail-soft bug alone do not trigger.
- Without a risk trigger, small/local/stable work stays direct; cross-file repetition is not small. Otherwise use the phase-aware lifecycle below.
- **Discovery gate:** stable question, scope, evidence format, stop; outcome/plan may remain unknown. Eligible delegation: bounded read-only `mistralfish:scout` across disjoint evidence surfaces reducing plan uncertainty.
- **Plan gate:** main synthesizes one plan. Large work uses a program envelope plus independently approvable slices carrying stable ID, outcome, scope, non-goals, owners, prerequisites, acceptance proving outcome, rollback, budget, stops. Plan opens restating intent (outcome, non-goals) in the main session's words. Plan-review units use fresh `mistralfish:plan-verifier`; main owns revisions/synthesis.
- **Approval gate:** large/architectural/risky/plan-first work presents the plan and waits for explicit approval. A broad initial request is not approval of an unseen plan. No source edit or implementation brief before required approval; read-only clarification remains allowed.
- **Execution gate:** approved contract fixes scope, exclusive ownership, constraints, done criteria, integration, verification. Routes: `mistralfish:mech-executor` for fully specified repetition, `mistralfish:executor` for bounded judgment, `mistralfish:security-executor` for approved security work.
- **Verification gate:** implementation/integration must be concrete enough to test. Risk-triggered units use fresh `mistralfish:verifier` against the exact claim before completion report. After any implementation turn on risk-triggered work — before the completion report — the main session automatically runs the review panel: load `/mistralfish:mfpanel-review` and spawn all four `mistralfish:mfpanel-*` reviewers on the exact diff, then reconcile per the panel protocol. No completion report without a reconciled panel pass on risk-triggered changes.

## Dispatch and ownership

- Before every subagent spawn, state the phase and apply the dispatch brake. Discovery needs a stable research contract, never a pre-decided outcome; writing needs a stable approved execution contract. Block fan-out when evidence evolves, ownership overlaps, synthesis/verification owner is missing, or integration cost exceeds benefit.
- Bounded task-local search stays main-session work by default, even cross-directory, when splitting duplicates startup/synthesis. Fan out only for genuinely independent substantial surfaces, overlapping latency, or independently gathered evidence/perspectives that materially reduce plan uncertainty.
- Collect all discovery results before cross-surface comparison. Post-result sanity checks target only decision-carrying facts. Discovery roles report facts; main reconciles evidence and writes the plan.
- Stable same-shape multi-file mechanical repetition defaults to one `mistralfish:mech-executor` with a complete one-shot brief, exclusive ownership, independent items, per-item acceptance.
- Collect mechanical results before main edits; worker files remain worker-only until completion; never redo worker changes. Main retains per-item triage, exceptions, integration, acceptance.
- Outside the mechanical shape, delegate only when lower cost/quota, preserved context, parallelism, isolated ownership, or fresh-context independence outweigh reconstruction, coordination, integration, verification cost.
- Dispatch brakes judge one call at a time. Recurrence qualifies through a stable one-shot brief, not a numeric threshold; items must be independent and same shape.
- A single unknown bug stays main-session work through root-cause discovery, trace-driven debugging, coupled state propagation, patch design, first minimal fix, and live verification when one path owns them. Never build a sequential `scout`→`executor` pipeline.
- One-shot spec includes goal, constraints, done criteria, relevant paths, rationale. Use the cheapest plausible role; after two failures, escalate tier or take over — no third same-tier retry.
- **Security-sensitive work** (authn/authz, credentials/secrets, identity/privacy, crypto, validation/hardening, vuln analysis) never uses general executors. Before required approval and any readiness review, finish tool-enforced read-only `mistralfish:security-reviewer`; carry findings/dispositions into the plan. After approval, send the stable contract to `mistralfish:security-executor`. Never run both pre-approval reviews concurrently or send pre-approval work to the write-capable security executor.
- Any independent-review trigger makes that unit risky: post-implementation `mistralfish:verifier` is a mandatory spawn; plan-review units also require pre-approval `mistralfish:plan-verifier`. After any required readiness, present the plan and end the turn; implementation begins only after explicit approval in a later turn.
- `mistralfish:plan-verifier` reviews one stable envelope/slice and returns **READY** or **REVISE** under its role contract; malformed output is a protocol failure. Outcome `mistralfish:verifier` receives exact claim/acceptance plus relevant diff/paths and returns **CONFIRMED**, **REFUTED**, or **INCONCLUSIVE**. Never swap roles.
- Plan-review units: review the program envelope before slices, then the next executable slice only; both must be READY before approval. Unrelated downstream slices do not block approval; shared blockers/unmet prerequisites gate dependents. For high-stakes plans, also spawn `mistralfish:second-opinion` (different model family) and reconcile verdicts — disagreement between families is signal, not noise.
- Per readiness unit: materially revise after a valid REVISE, then use a fresh reviewer. Two automatic REVISE verdicts stop resubmission; main dispositions every blocker as FIX, DEFER, or REJECT, then simplifies, narrows, or splits. Material change records a new readiness epoch and opens exactly one closing fresh review. Another REVISE pauses or escalates. Ask the user only for unresolved P0/P1, product/authority choice, or unmet original scope. Never resubmit a substantially unchanged plan.
- Risk-triggered completed work gets one fresh outcome-verifier pass at the smallest coherent integration boundary where the full claim can be refuted. Run the primary user-visible acceptance first; avoid micro-verifier calls. Tests/builds/static checks are intermediate evidence, not review substitutes; review never substitutes for them.
- Role verdicts are evidence, never implementation/scope authority. Main checks reproducibility, introduced/in-scope status, exact-claim relevance, priority, confidence before FIX/DEFER/REJECT. P0 freezes slice/dependents and pauses. P1 requires approved-scope fix or pause. Introduced P2 stays blocking. P3/P4 default defer/report; never change a CONFIRMED candidate for them.
- Never claim a blocker fixed without contrary evidence or successful recheck of the original failure. Any required post-verdict change invalidates final-byte coverage; when claim-relevant, rerun primary acceptance plus one fresh verifier, otherwise pause. Retry INCONCLUSIVE once only after the stated missing evidence, contract, prerequisite, or environment materially changes; otherwise pause the affected slice. Fixed blockers add regression tests covering valid + refuted paths.
- Scout findings are inputs, not verified outcomes: sanity-check or re-scout any decision resting on one scouted fact. The verifier gate covers executor work, never reconnaissance. Do not delegate immediate single-file reads, final decisions, coupled one-path investigation, plan synthesis, integration judgment, or anything the user asked the main session to judge personally.

## Recovery and authority

- Default recovery: one targeted recheck after a reproduced blocker fix — original reproduction plus bounded basic regression, never an adjacent-hardening audit. High-risk claim-critical P1/P2 recovery allows at most five meaningful fix/reverify passes; each pass needs a material change to candidate, claim, acceptance, contract, external evidence/prerequisites, or environment; a verdict/output alone is not a change. After five still-blocking passes, mark PAUSED_VERIFICATION, block dependents, continue unrelated approved slices only when risk is not cross-cutting.
- Before likely long autonomous work, offer AUTO or ASK and wait. Sleeping/eating/leaving never authorizes continuation; explicit "continue while I am away" selects AUTO and must be announced. A goal preserves the objective only. A headless likely-long run without a selected mode emits PAUSED_NEEDS_USER and exits.
- AUTO permits approved-scope reversible work plus main-session P2 adjudication only. No commit/push/PR/merge/release/publish/install/credential rotation/shutdown/rollback/deletion, external mutation, destructive/irreversible action, scope expansion, or extra-spend authority; separately granted authority remains valid.
- ASK uses the ask_user_question tool; otherwise end with PAUSED_NEEDS_USER, one concise question, choices, recommendation. Headless/noninteractive runs exit — never poll, retry, guess, or continue the affected slice. Questions belong to the main session, never a child.
- Final report separates confirmed/fixed/deferred/regraded findings, rejected findings with evidence, paused slices/dependents, inconclusive/unrun checks, narrowed claims, tests/gates/cost, and external actions not taken.

## Parallel and runtime mechanics

- Schedule by dependency, not eventual need. When selecting 2+ independent subagents, launch all back-to-back before remaining main work; keep scopes disjoint; allow no interleaved duplicate reconnaissance; collect all results before dependent work/final answer.
- Parallel writers should use git worktrees (see the vibe:worktree skill); without git, never fan out writers — use one shared-checkout writer or work direct. Read-only roles may share the checkout. Integrate every collected worktree; an uncollected worktree means lost work.
- Long-running processes belong to the main session. A subagent with a possible long command should not detach; if it can't finish bounded foreground work, it returns the exact command, absolute working directory, environment, and input paths; the main session runs it as a tracked background process, then resumes the role with the captured output.
- A subagent's final message is its deliverable: read the completed output directly; resume only for genuinely new/redirected work, never for collection/restatement.

<!-- mistralfish-vibe:end -->
