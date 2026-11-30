# Testing & Quality Rules

## Toolchain

Baseline: Flutter 3.41.9 stable, Dart 3.11.5, DevTools 2.54.2. Only commands supported by this SDK are used. CI is currently pinned to Flutter 3.29.1 (KI-08): treat that as drift, and do not edit CI without approval.

## Commands (run only when authorized)

| Command                                                    | Purpose                                             |
| ---------------------------------------------------------- | --------------------------------------------------- |
| `flutter analyze`                                          | Static analysis (target: 0 errors, warnings, infos) |
| `flutter test`                                             | Unit and widget tests                               |
| `dart run build_runner build --delete-conflicting-outputs` | After Hive model changes                            |
| `dart format <files>`                                      | Format only the files you changed                   |

Never run `dart format lib/` over the whole tree. It can create a large unrelated diff. Do not run any command in Planning/Audit mode. If a command was not run, say so in the report.

## Zero-problems policy

In Implementation mode with execution authorized, leave modified files with 0 analyzer issues. Otherwise state "analyzer not run".

## Test expectations

| Area                                               | Expectation                                                      |
| -------------------------------------------------- | ---------------------------------------------------------------- |
| Financial calculations, formatting, math evaluator | Unit tests for every change                                      |
| Repositories and datasources                       | Tests with a temporary Hive directory (no new dependency needed) |
| BLoCs                                              | Tests for load, success, empty and error paths                   |
| Backup and restore                                 | Round-trip, corrupt, wrong-version, rollback tests               |
| Migrations                                         | Old-schema fixture → new schema, no data loss                    |
| Authentication                                     | Correct PIN, wrong PIN, legacy-hash upgrade                      |
| Widgets                                            | Light and dark, and text scale 1.0 and 1.5 for shared widgets    |

Existing tests: `test/math_evaluator_test.dart`, `test/financial_formulas_test.dart`. No BLoC, repository, backup, security or currency tests exist yet (KI-07). `bloc_test` and `mocktail` are **not** dependencies. Use hand-written fakes unless adding them is approved.

## Before and after a change

Before: read the code and relevant tests, and note current behavior. After: run the tests that cover the change (if authorized), and add tests for new or changed behavior. Report per `AGENTS.md` section 7. Never claim success without evidence.
