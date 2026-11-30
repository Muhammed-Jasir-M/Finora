---
name: finora-feature-development
description: Workflow for adding or changing a Finora feature safely (BLoC, repository, Hive, UI, tests). Use for any new or modified behavior beyond a one-line fix.
---

# Finora Feature Development

Follow `AGENTS.md` first. This skill is a workflow; the rules in `.agents/rules/` always win.

## Steps

1. **Understand the behavior.** Restate the request. If an ambiguity would change the implementation materially, ask one focused question before building. Do not silently change existing business rules.
2. **Inspect.** Read the relevant screens, BLoC, repository, datasource and models. Read `references/known-issues.md` for the files you will touch.
3. **Map affected layers** (UI, BLoC, repository, datasource, model) and the files you expect to change. Keep the list small.
4. **Reuse first.** Check `references/component-catalog.md`, `lib/shared/widgets`, `lib/core/utils`. Do not duplicate.
5. **Data impact.** If a model, field, box or backup format changes, read `rules/data-and-hive.md` and the **local** model source. Schema or ID changes and backup or restore changes need approval first.
6. **Design impact.** If UI changes, also follow `finora-ui-development`.
7. **Plan the smallest change.** State it in a few lines. In Planning/Audit mode, stop here.
8. **Implement** within the layers: UI → BLoC → Repository → Datasource. Register new BLoCs and repositories in `main.dart`. Dispose resources. Show loading, empty and error states.
9. **Tests.** Add or update tests per `rules/testing-and-quality.md`. Run them only if authorized.
10. **Verify.** Run `flutter analyze` and tests only if authorized, and say if not.
11. **Report** using the `AGENTS.md` final-report format, including remaining concerns.

## Stop and ask when

Hive IDs or schema change · backup or restore semantics change · PIN or lock behavior · a new dependency · a request that conflicts with a rule.

## Do not

Refactor unrelated code · rename existing APIs · change SDK or dependencies · edit `ios/`, `linux/`, `web/`.
