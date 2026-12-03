# AGENTS.md — Finora

Finora (`com.finora.app`, package `finora`) is an offline-first **Android** personal-finance app built with Flutter, BLoC and Hive. This file is the entry point for every AI coding agent (Claude Code, Antigravity, OpenCode, others). It stays short; details live in `.agents/`.

## 1. Baseline

- Toolchain: Flutter 3.50.1 stable, Dart 3.14.0, DevTools 2.61.0 (verified locally; supersedes earlier 3.41.9 baseline).
- UI imports: `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart` (Flutter 3.47+ split UI packages; `package:flutter/material.dart` and `package:flutter/cupertino.dart` are deprecated).
- Officially supported platform: **Android only.** The `ios/`, `linux/` and `web/` folders exist but are unsupported: do not edit, build for or add code specific to them.
- Do not upgrade the SDK, add, remove or upgrade dependencies, or change SDK constraints in `pubspec.yaml` without explicit approval.
- Architecture: `UI → BLoC → Repository → Datasource → Hive`. Do not introduce another architecture, state-management package or routing package.

## 2. Non-negotiables

1. **Financial data integrity comes first.** Never delete, overwrite or silently alter user data.
2. **Never delete a Hive box or user data as automatic error recovery.**
3. Never reuse or renumber a Hive type ID or field ID. Use `.agents/references/hive-type-registry.md` as the source.
4. No hardcoded reusable design values (colors, spacing, radii, border widths, font sizes) in screens or widgets. Use the centralized tokens.
5. Do not log or display PINs, secrets, amounts or notes in logs or error messages.
6. Inspect before changing. Make the smallest justified change. No unrelated refactoring.
7. Never claim a command, test or check passed unless you actually ran it.

## 3. Instruction precedence

Highest first:

1. The user's explicit instruction in the current task. High-risk operations (section 5) still need explicit approval. A request to inspect, audit or plan is **not** approval to implement.
2. Sections 1–5 of this file.
3. `.agents/rules/*` (mandatory requirements).
4. `.agents/skills/*` (workflows; never override rules).
5. `.agents/references/*` (facts about the project).

If two rules conflict, follow the stricter one and tell the user. If a reference contradicts the source code, the code is right about facts: report the discrepancy and do not silently edit the documentation.

## 4. Operating modes

**Planning / Audit.** Read and inspect only. Identify risks, then propose a plan. Do not modify files. Do not run builds, tests, formatters, code generators, migrations or destructive commands unless explicitly authorized.

**Implementation.** Change only the files the approved task needs. Preserve existing behavior and layouts unless the task requires otherwise. Run checks only when authorized and feasible; if not run, say so.

**High-risk.** See section 5. Stop and ask first.

## 5. High-risk operations (explicit approval required)

- Deleting user data or Hive boxes, or any destructive migration.
- Changing Hive type IDs, field IDs, field types or schemas.
- Changing authentication, PIN, biometric or secure-storage behavior.
- Changing backup or restore semantics.
- Removing or upgrading dependencies, or changing the SDK or constraints.
- Changing Android signing, `AndroidManifest.xml` permissions, release config or CI.

## 6. What to read for which task (all paths under `.agents/`)

| Task touches                                | Read first                                                                                        |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| Any code                                    | `rules/flutter-and-dart.md`, `rules/architecture.md`                                              |
| BLoC, events, states                        | `rules/state-management.md`                                                                       |
| Hive, repositories, backup, restore, models | `rules/data-and-hive.md`, `references/hive-type-registry.md`                                      |
| Any UI, color, spacing, text, widget        | `rules/ui-and-design-system.md`, `references/design-tokens.md`, `references/component-catalog.md` |
| PIN, lock, export, permissions, logging     | `rules/security-and-privacy.md`                                                                   |
| Tests, verification, reporting              | `rules/testing-and-quality.md`                                                                    |
| Known problems before touching a file       | `references/known-issues.md`                                                                      |
| New feature                                 | `skills/finora-feature-development/SKILL.md`                                                      |
| Screen or widget work                       | `skills/finora-ui-development/SKILL.md`                                                           |
| Bug                                         | `skills/finora-bug-fixing/SKILL.md`                                                               |

Tool discovery: Antigravity loads `GEMINI.md`/`AGENTS.md` and `.agents/skills/`; Claude Code loads `CLAUDE.md` (which inlines `@AGENTS.md`); OpenCode loads `AGENTS.md` and `.agents/skills/`. None preload `.agents/rules/` or `.agents/references/` automatically—read them by path.

## 7. Final report (every implementation task)

Files changed · behavior changed · tests added or updated · commands actually run, with results · known limitations · verification **not** performed.

## 8. Keeping these docs accurate

Update `.agents/references/*` only in an approved documentation task, never as a side effect. Mark uncertain facts "unverified". Do not state proposed or future items as current implementation.
