---
name: mfpanel-review
description: "Multi-model review panel: freeze the change, spawn several read-only reviewers on different model aliases in parallel with identical input, then reconcile their findings. Use to review a diff, PR, or plugin change before merging."
user-invocable: true
---

# mistralfish panel review

Run an independent multi-model review of a change (diff, PR, or file set) using
the four panel reviewers, then reconcile.

## Panel members

| config_name | Model alias | Thinking |
|---|---|---|
| `mistralfish:mfpanel-frontier` | `mistralfish-frontier` | high |
| `mistralfish:mfpanel-mid` | `mistralfish-mid` | high |
| `mistralfish:mfpanel-fast` | `mistralfish-fast` | medium |
| `mistralfish:mfpanel-cheap` | `mistralfish-cheap` | medium |

All are read-only leaf subagents; none can edit or delegate.

## Protocol

1. **Freeze the input.** Pin the exact base commit, diff (or file list), changed
   files, and review criteria. Do not modify the code while the panel runs.
2. **Spawn independently.** Launch all four panel reviewers back-to-back with the
   *identical* brief: what to review, the criteria, and the required output format
   (severity P0-P4, confidence, file:line, issue, minimal fix). Do not show any
   reviewer another's findings. Collect all four before reconciling.
3. **Reconcile.**
   - Group duplicates by location and underlying issue, not by wording.
   - Check every unique finding against the actual diff and source.
   - Preserve each finding's reviewer model, severity, and confidence.
   - Label claims that could not be verified instead of presenting them as fact.
   - Do not discard a unique finding just because other models missed it —
     model agreement is not proof.
   - Preserve persistent disagreement explicitly in the final report.
4. **Act.** Send actionable findings to an executor for correction, then re-run
   the affected verification. At most 3 review/fix rounds; after that, report the
   exact failing checks and unresolved findings rather than iterating further.

## Final report format

- What was reviewed (base commit, diff scope)
- Which panel models participated
- Findings grouped by issue, each with reviewer model(s), severity, confidence
- Verified vs unverified claims
- Persistent disagreements between reviewers
- Actions taken / outstanding
