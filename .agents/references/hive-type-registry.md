# Hive Type & Field Registry

Verified from source at GitHub `master` commit `d943e36a86f20d87a175f58fc9df0dcf72ef508f` (2026-11-30): the `@HiveType` annotations, the generated `*.g.dart` adapters, and `lib/main.dart`. Unpushed local edits are not covered (U). Re-read the local model files before any Hive change.

## Type IDs (all V)

|    ID | Model                        | File                                                         |
| ----: | ---------------------------- | ------------------------------------------------------------ |
|     0 | `CategoryModel`              | `lib/data/models/category/category_model.dart`               |
|     1 | `TransactionModel`           | `lib/data/models/transaction/transaction_model.dart`         |
|     2 | `TransactionType` (enum)     | `lib/data/models/enum/enum.dart`                             |
|     3 | `BudgetModel`                | `lib/data/models/budget/budget_model.dart`                   |
|     4 | `RecurringTransactionModel`  | `lib/data/models/recurring/recurring_transaction_model.dart` |
|     5 | `RecurrenceFrequency` (enum) | `lib/data/models/recurring/recurrence_frequency.dart`        |
|     6 | `DebtType` (enum)            | `lib/data/models/debt/debt_type.dart`                        |
|     7 | `DebtSettlementModel`        | `lib/data/models/debt/debt_settlement_model.dart`            |
|     8 | `DebtModel`                  | `lib/data/models/debt/debt_model.dart`                       |
| **9** | **next available**           | n/a                                                          |

IDs 0–8 are unique across all `@HiveType` annotations in `lib/`. No existing type changed since the previous inspection.

## Field IDs (all V)

| Type                            | Fields                                                                                                                                                                                                                                                                                          |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `CategoryModel` (0)             | 0 `cId` String · 1 `title` String · 2 `iconIndex` int · 3 `color` int · 4 `type` TransactionType                                                                                                                                                                                                |
| `TransactionModel` (1)          | 0 `tId` String · 1 `category` CategoryModel · 2 `type` TransactionType · 3 `amount` double · 4 `dateTime` DateTime · 5 `note` String · 6 `receiptPath` String                                                                                                                                   |
| `TransactionType` (2)           | 0 `expense` · 1 `income`                                                                                                                                                                                                                                                                        |
| `BudgetModel` (3)               | 0 `bId` String · 1 `categoryId` String? · 2 `amountLimit` double                                                                                                                                                                                                                                |
| `RecurringTransactionModel` (4) | 0 `rId` String · 1 `title` String · 2 `amount` double · 3 `type` TransactionType · 4 `category` CategoryModel · 5 `frequency` RecurrenceFrequency · 6 `startDate` DateTime · 7 `nextDueDate` DateTime · 8 `lastLoggedDate` DateTime? · 9 `autoLog` bool · 10 `isActive` bool · 11 `note` String |
| `RecurrenceFrequency` (5)       | 0 `daily` · 1 `weekly` · 2 `monthly` · 3 `yearly`                                                                                                                                                                                                                                               |
| `DebtType` (6)                  | 0 `lent` ("I Lent", user is owed) · 1 `borrowed` ("I Borrowed", user owes)                                                                                                                                                                                                                      |
| `DebtSettlementModel` (7)       | 0 `id` String · 1 `amount` double · 2 `date` DateTime · 3 `note` String (default `''`) · 4 `transactionId` String?                                                                                                                                                                              |
| `DebtModel` (8)                 | 0 `id` String · 1 `personName` String · 2 `type` DebtType · 3 `totalAmount` double · 4 `date` DateTime · 5 `dueDate` DateTime? · 6 `note` String (default `''`) · 7 `settlements` List<DebtSettlementModel> (default empty) · 8 `isSettled` bool (default false) · 9 `transactionId` String?    |

Next unused field index (verify locally before use):

| Type                        | Next index |
| --------------------------- | ---------: |
| `CategoryModel`             |          5 |
| `TransactionModel`          |          7 |
| `BudgetModel`               |          3 |
| `RecurringTransactionModel` |         12 |
| `DebtSettlementModel`       |          5 |
| `DebtModel`                 |         10 |

Enums (`TransactionType`, `RecurrenceFrequency`, `DebtType`): append only, next index is highest + 1.

## Boxes and registration (V, `lib/main.dart`)

Adapter registration order (lines 42–50): `BudgetModelAdapter`, `CategoryModelAdapter`, `TransactionModelAdapter`, `TransactionTypeAdapter`, `RecurringTransactionModelAdapter`, `RecurrenceFrequencyAdapter`, `DebtTypeAdapter`, `DebtSettlementModelAdapter`, `DebtModelAdapter`. All run before any box is opened.

Boxes, opened in this order through `openBoxSafely` (see KI-01):

| Box name       | Type                             | Datasource                   |
| -------------- | -------------------------------- | ---------------------------- |
| `transactions` | `TransactionModel`               | `TransactionLocalDatasource` |
| `categories`   | `CategoryModel`                  | `CategoryLocalDatasource`    |
| `budgets`      | `BudgetModel`                    | `BudgetLocalDatasource`      |
| `recurring`    | `RecurringTransactionModel`      | `RecurringLocalDatasource`   |
| `debts`        | `DebtModel`                      | `DebtLocalDatasource`        |
| `app_settings` | untyped (`openUntypedBoxSafely`) | `SettingsLocalDatasource`    |

Debts are stored as `DebtModel` objects keyed by `id`. Settlements are nested inside `DebtModel.settlements`, not stored in a separate box.

## Not Hive types

`AppSettings` (`lib/data/models/settings/app_settings.dart`) has no Hive annotations. Settings are stored in the untyped `app_settings` box with keys (V, `settings_local_datasource.dart`): `themeMode`, `userName`, `currencySymbol`, `lockEnabled`, `useBiometric`, `onboardingCompleted`, `autoLockTimeoutSeconds`.

## Adding a persisted model: checklist

1. Next type ID from this file, re-verified against the local source.
2. Field IDs from 0, nullable or defaulted.
3. Register the adapter in `main.dart` before boxes open, and open the box there.
4. Datasource, repository, and BLoC registration in `main.dart`.
5. Backup export, backup import, and restore-clear handling. Bump `backupVersion` (currently 2) if the format changes.
6. Sample-data seeder handling, if the seeder clears this data.
7. Tests (round trip, migration if applicable). Regenerate adapters only when authorized.
