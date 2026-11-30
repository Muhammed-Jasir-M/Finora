---
name: finora-bug-fixing
description: Workflow for diagnosing and fixing a Finora bug with minimal, evidence-based changes and no data loss. Use when something behaves incorrectly.
---

# Finora Bug Fixing

Follow `AGENTS.md`. Fix the reported bug only.

## Steps

1. **Reproduce in your head or in code.** Record expected vs actual behavior and the exact trigger. If you cannot determine either, ask.
2. **Locate the layer.** Trace UI → BLoC → Repository → Datasource → Hive. Read the code; do not guess. Check `references/known-issues.md`: the bug may be a known issue.
3. **Find the root cause**, not the symptom. Identify the smallest change that fixes it.
4. **Assess data risk.** If the fix touches Hive models, IDs, backup, restore, PIN or box opening, stop and get approval first. Never "fix" an error by deleting a box or clearing data.
5. **Write a failing test first** where feasible (financial calculation, repository, BLoC). Run it only if authorized.
6. **Fix minimally.** Keep behavior elsewhere unchanged. Do not refactor, rename or restyle nearby code.
7. **Check neighbors:** other callers of the changed function, other features sharing the widget, light and dark themes if UI.
8. **Verify** with tests and analyzer only if authorized. State what was and was not run.
9. **Report** with the `AGENTS.md` format: root cause, fix, tests, residual risk.

## If the bug is data corruption or loss

Do not attempt repair on real data. Describe how it happens, how to preserve the user's files, and propose a plan for approval.
