# Project Structure (facts)

Verified (V) against GitHub `master` commit `d943e36a86f20d87a175f58fc9df0dcf72ef508f` (2026-11-30). A = maintainer audit only. U = unverified. Git does not track empty folders, so audit claims about empty folders cannot be verified from GitHub.

## Identity

Finora, package `finora`, `applicationId` `com.finora.app`, version `1.5.0+3` (V). Debug builds append `.debug` to the application ID and are labeled "Finora (Debug)"; release builds are labeled "Finora" (V, `build.gradle`, manifest placeholder `appName`). The debug banner shows only in debug mode (V). Android only (decision). Backend: none (A).

## Toolchain

| Item                                    | Value                                             | Source                                                   |
| --------------------------------------- | ------------------------------------------------- | -------------------------------------------------------- |
| Flutter / Dart / DevTools baseline      | 3.41.9 stable / 3.11.5 / 2.54.2                   | maintainer-declared, not run by the documentation author |
| `pubspec.yaml` SDK constraint           | `^3.6.0`                                          | V (do not change)                                        |
| CI Flutter                              | 3.29.1, Java 17 (APK build, release on `v*` tags) | V                                                        |
| `pubspec.lock`                          | Dart ≥ 3.11.0 / Flutter ≥ 3.41.0                  | A                                                        |
| README: "Flutter 3.6+", "Android · iOS" | stale                                             | V                                                        |

## Dependencies (V, `pubspec.yaml`, unchanged since `bb3f13a`)

`flutter_bloc ^9.0.0`, `bloc ^9.0.0`, `equatable ^2.0.7`, `hive ^2.2.3`, `hive_flutter ^1.1.0`, `fl_chart ^0.70.1`, `google_fonts ^6.2.1`, `font_awesome_flutter ^10.8.0`, `flutter_colorpicker ^1.1.0`, `intl ^0.20.1`, `image_picker ^1.1.2`, `file_picker ^8.1.7`, `path_provider ^2.1.5`, `share_plus ^10.1.4`, `archive ^4.0.9`, `csv ^6.0.0`, `pdf 3.11.3`, `local_auth ^2.3.0`, `flutter_secure_storage ^9.2.4`, `crypto ^3.0.6`, `url_launcher ^6.3.0`, `path ^1.9.1`, `cupertino_icons ^1.0.8`. Dev: `flutter_lints ^5.0.0`, `hive_generator ^2.0.1`, `build_runner ^2.4.6`, `flutter_launcher_icons ^0.14.3`. Override: `path_provider_android 2.2.17`.

## Directory map

```
lib/
├── app.dart, main.dart
├── core/
│   ├── backup/        backup_service.dart
│   ├── bloc/          simple_bloc_observer.dart
│   ├── constants/     app_branding, category_colors, category_icons, colors, currencies, sizes
│   ├── currency/      currency_scope.dart
│   ├── export/        csv_export_service, monthly_report_service
│   ├── security/      lock_gate, lock_service
│   ├── storage/       hive_box_helper, receipt_storage
│   ├── theme/         appbar_theme, text_theme, theme
│   └── utils/         helper_functions, math_evaluator, money_format
├── data/
│   ├── datasources/   budget, category, debt, recurring, settings, transaction (*_local_datasource.dart)
│   ├── models/        budget, category, debt, enum, recurring, settings, transaction
│   ├── repositories/  budget, category, debt, recurring, settings, transaction (*_repository.dart)
│   └── seed/          default_categories.dart, sample_data_seeder.dart
├── features/
│   ├── budgets/  categories/  dashboard/  onboarding/  recurring/  security/
│   ├── settings/  shell/  stats/  tools/  transactions/
│   ├── debts/
│   │   ├── bloc/      debt_bloc, debt_event, debt_state
│   │   ├── view/      add_debt_screen, debt_detail_screen, manage_debts_screen
│   │   └── widgets/   debt_card, debt_summary_header, debts_dashboard_card, record_settlement_sheet
│   └── hub/
│       └── view/      hub_screen.dart
└── shared/widgets/    appbar, bottom_navbar, button, confirm_dialog, currency_picker_sheet, empty_state,
                       floating_button, math_operator_bar, month_picker_sheet, period_filter_section,
                       price_info_tile, radio_button, receipt_attachment_field, section_heading,
                       text_form_field, transaction_tile
```

Empty folders per audit, not verifiable from git (A): `core/app`, `core/bootstrap`, `core/extensions`, `core/hive`, `data/migration`, `features/settings/cubit`.

## Composition root (`lib/main.dart`, V)

Initialize Hive → register nine adapters → open six boxes (`transactions`, `categories`, `budgets`, `recurring`, `debts`, `app_settings`; table in `hive-type-registry.md`) → datasources → repositories → `MultiBlocProvider` with six BLoCs.

| BLoC              | Constructor dependencies                                                                                                                         |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| `TransactionBloc` | `TransactionRepository`                                                                                                                          |
| `CategoryBloc`    | `CategoryRepository` (extra dependencies not read, U)                                                                                            |
| `BudgetBloc`      | `BudgetRepository`                                                                                                                               |
| `RecurringBloc`   | `RecurringRepository` (the repository itself takes a `TransactionRepository`); `main.dart` dispatches `LoadRecurring` then `ProcessDueRecurring` |
| `DebtBloc`        | `DebtRepository`, `TransactionRepository`, `CategoryRepository`; dispatches `LoadDebts` from its own constructor                                 |
| `SettingsBloc`    | `SettingsRepository` (more not read, U)                                                                                                          |

Every BLoC read in UI exposes a `repository` getter. UI uses it, for example `context.read<DebtBloc>().repository` (KI-03).

## Debts feature (V)

- **Data:** `DebtLocalDatasource` (box wrapper: `getAll`, `getById`, `add`, `update`, `delete`, `clearAll`; reads return copies). `DebtRepository` (`getAll`, `getById`, `add`, `update`, `delete`, `addSettlement`, `deleteSettlement`, `getSummary`, `clearAll`; also defines `DebtSummary`: `totalLentRemaining`, `totalBorrowedRemaining`, `activeLentCount`, `activeBorrowedCount`, `settledCount`, `netBalance`). `isSettled` is recomputed when settlements change.
- **Events:** `LoadDebts`, `AddDebt` (`debt`, `logTransaction`, `category`), `UpdateDebt`, `DeleteDebt` (`debtId`, `deleteLinkedTransactions`), `AddSettlement` (`debtId`, `settlement`, `logTransaction`, `category`), `DeleteSettlement` (`debtId`, `settlementId`, `deleteLinkedTransaction`).
- **States:** `DebtInitial`, `DebtLoading`, `DebtLoaded(debts, summary)`, `DebtSuccess(debts, summary, message)`, `DebtError(message)`.
- **Behavior:** optionally logs a linked transaction (lent = expense, settlement of lent = income, and the reverse for borrowed). Transaction IDs are `tx_debt_<ms>` and `tx_settle_<ms>`, generated in the BLoC. If no category is supplied it picks one by title keywords (`loan`, `debt`, `borrow`, `lend`, `friend`), else it creates `cat_debt_expense` or `cat_debt_income` (KI-20).
- **Dependencies:** screens and widgets import `core` (`colors`, `sizes`, `helper_functions`, `currency_scope`, `money_format`), `shared/widgets` (`appbar`, `button`, `text_form_field`, `empty_state`, `confirm_dialog`), `data/models`, and `flutter_bloc`. `debt_summary_header.dart` also imports `DebtRepository` (KI-03). `DebtsDashboardCard` is used by `dashboard/home_screen.dart`, and `settings_screen.dart` imports `DebtBloc`.

## Hub (V)

`features/hub/view/hub_screen.dart` is the fourth tab of `MainScreen`. It imports `core` colors, sizes and helpers, `shared/widgets/appbar`, and the entry screens of budgets, debts, recurring, settings (`manage_categories_screen`, `settings_screen`) and five tools screens. It uses no BLoC and no repository. `features/shell/view/main_screen.dart` likewise imports other features' screens. Both are navigation aggregators (see `rules/architecture.md`).

## Navigation

`Navigator` with `MaterialPageRoute` via `MHelperFunctions.navigateToScreen`. Bottom navbar tabs: Home, Transactions, Stats, Hub; the Settings screen is reached from the Hub (V). The central FAB opens `AddTransactionScreen` (V import in `floating_button.dart`).

## Platform and Android configuration

Supported: Android. `ios/`, `linux/`, `web/` exist and are unsupported.

Main manifest permissions (V): `INTERNET`, `CAMERA`, `READ_MEDIA_IMAGES`, `USE_BIOMETRIC`, `USE_FINGERPRINT`, `READ_EXTERNAL_STORAGE` (max SDK 32). The debug manifest also declares `INTERNET`. Release signing uses the debug signing config (TODO in `build.gradle`) (KI-19).

## Tests and CI

Tests: `test/math_evaluator_test.dart`, `test/financial_formulas_test.dart` (V, unchanged). CI builds Android APKs and releases on `v*` tags (V); no analyze or test step seen in the part read.

## Agent documentation in the repository

`AGENTS.md`, `.agents/rules/*` (6 files) and `.agents/skills/editorial-frontend-design/` are unchanged since `bb3f13a` (V). They are the old, stale versions this proposal replaces.
