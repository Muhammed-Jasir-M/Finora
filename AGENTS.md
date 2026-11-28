# AI Engineering & Architecture Guidelines — Money-Tracker-App (Finora)

This document is the **single source of truth** for all AI engineering assistants (Antigravity, Cursor, Codex, Claude Code, etc.) and software engineers working on this repository. Every agent working in this codebase must strictly adhere to these instructions.

---

## 1. Executive Summary & Technology Stack

- **Application**: **Finora** (`finora`) — Offline-first personal finance tracker (income, expense, budgeting, analytics, local receipt storage, biometric app lock, CSV/PDF export).
- **Flutter & Dart SDK**: Flutter `>=3.29.0`, Dart SDK `^3.6.0`.
- **State Management**: `flutter_bloc: ^9.0.0` with `bloc: ^9.0.0` and `equatable: ^2.0.7`.
- **Persistence**: `hive: ^2.2.3` & `hive_flutter: ^1.1.0` with `hive_generator: ^2.0.1` and `build_runner: ^2.4.6`.
- **UI & Theming**: Material 3 (Light & Dark), Google Fonts (`Poppins`, `Lato`), `fl_chart: ^0.70.1`, FontAwesome, custom design system (`MColors`, `MSizes`, `MAppTheme`).
- **Security & Storage**: `local_auth: ^2.3.0`, `flutter_secure_storage: ^9.2.4`, `path_provider: ^2.1.5`.

---

## 2. Architecture & Layer Separation

The codebase strictly follows a **Feature-First + Clean Architecture** model with four distinct layers:

```
lib/
├── app.dart                   # Root MaterialApp (Theme, CurrencyScope, LockGate)
├── main.dart                  # Hive bootstrap, adapter registration, DI, MultiBlocProvider
├── core/                      # Global cross-cutting infrastructure & utilities
│   ├── app/                   # App lifecycle / routing infrastructure
│   ├── backup/                # Backup & restore services
│   ├── bloc/                  # SimpleBlocObserver & shared bloc infrastructure
│   ├── bootstrap/             # App launch routines
│   ├── constants/             # AppBranding, MColors, MSizes, CategoryIcons, Currencies
│   ├── currency/              # CurrencyScope InheritedWidget
│   ├── export/                # CsvExportService, MonthlyReportService
│   ├── extensions/            # Context, String, DateTime Dart extensions
│   ├── hive/                  # Custom Hive adapters or migration utilities
│   ├── security/              # LockGate, LockService (Biometric & PIN)
│   ├── storage/               # hive_box_helper.dart (openBoxSafely), receipt_storage.dart
│   ├── theme/                 # MAppTheme, TextTheme, AppBarTheme
│   └── utils/                 # MoneyFormat, HelperFunctions
├── data/                      # Persistence, models, repositories, seeders
│   ├── datasources/           # Direct local Hive box wrappers (*_local_datasource.dart)
│   ├── migration/             # Schema & data version migrations
│   ├── models/                # Domain entities extending HiveObject (*_model.dart + *.g.dart)
│   ├── repositories/          # Domain repositories coordinating datasources
│   └── seed/                  # DefaultCategoriesSeeder, sample data seeders
├── features/                  # Vertical feature slices
│   ├── budgets/               # Budget management & progress tracking
│   ├── categories/            # Category management (add/edit/delete/color/icon)
│   ├── dashboard/             # Home overview, balance cards, quick actions
│   ├── onboarding/            # First-run experience & currency selection
│   ├── security/              # Lock screen & PIN entry sheets
│   ├── settings/              # Settings, backup, export, theme, categories manager
│   ├── shell/                 # Bottom navigation shell (MainScreen)
│   ├── stats/                 # Charts, category breakdowns, monthly trends
│   └── transactions/          # Add/edit/detail/filter transactions
└── shared/                    # Reusable cross-feature UI components
    └── widgets/               # Canonical design system widgets (MButton, MTextFormField, etc.)
```

### Dependency Flow & Communication Rules

```
UI (View / Screen / Widget)
        ↓  dispatches Event / listens to State
BLoC (Feature BLoC)
        ↓  calls domain methods
Repository (Domain Repository)
        ↓  calls CRUD methods
Datasource (Local Datasource)
        ↓  reads / writes
Hive Box Storage
```

**Non-Negotiable Layer Boundaries:**
1. **Zero Database Access in UI & BLoC**: UI widgets and BLoCs must **NEVER** import or interact with Hive `Box` directly. All data access flows through `Datasource` $\rightarrow$ `Repository`.
2. **Feature Isolation**: A feature within `lib/features/<feature>/` contains its own `bloc/`, `view/`, `widgets/`, and `utils/`. Feature-specific widgets live in `features/<feature>/widgets/` and must not be imported by other features.
3. **Cross-Feature Reusability**: Components used across two or more features **MUST** live in `lib/shared/widgets/`.
4. **Data Isolation**: `data/` has zero dependency on `features/` or UI widgets.

---

## 3. Core Engineering & Architecture Principles

- **SOLID Principles**:
  - **Single Responsibility (SRP)**: Each class has one job. Datasources handle storage; Repositories handle data orchestration; BLoCs handle state transitions; Widgets handle rendering.
  - **Open/Closed (OCP)**: Extend existing functionality through composition and interfaces rather than modifying core contracts.
  - **Liskov Substitution (LSP)**: Derived state/model classes must be substitutable for their base types.
  - **Interface Segregation (ISP)**: Keep interfaces lean and focused on specific consumer needs.
  - **Dependency Inversion (DIP)**: Depend on abstractions; inject repositories into BLoCs via constructors.
- **DRY (Don't Repeat Yourself)**: Never duplicate widget trees, calculations, or formatting logic. Reuse canonical components from `shared/widgets/` and helpers from `core/utils/`.
- **KISS (Keep It Simple, Stupid)**: Do not introduce unnecessary abstractions, micro-packages, or boilerplate.
- **Clean State Flow**: One-way data flow. Events go in $\rightarrow$ State comes out.

---

## 4. Performance & Production-Readiness Guidelines

1. **Const Constructors Everywhere**: Always mark widget constructors as `const` when inputs are compile-time constants to avoid subtree rebuilds.
2. **Pure & Lightweight `build()`**:
   - Never perform data fetching, repository calls, file I/O, or heavy calculations inside `build()`.
   - Never instantiate controllers or listeners inside `build()`.
3. **Selective Widget Rebuilding**:
   - Use `buildWhen` in `BlocBuilder` to rebuild only when relevant state properties change:
     ```dart
     BlocBuilder<TransactionBloc, TransactionState>(
       buildWhen: (previous, current) => previous.transactions != current.transactions,
       builder: (context, state) { ... },
     )
     ```
   - Use `listenWhen` in `BlocListener` for side effects (navigation, SnackBars).
   - Use `context.select<Bloc, T>((bloc) => ...)` when listening to a specific slice of state.
4. **List & Chart Rendering**:
   - Always use `ListView.builder` or `CustomScrollView` with `SliverList` for collections to ensure lazy rendering.
   - Wrap complex charts (`fl_chart` in `stats/`) in `RepaintBoundary` to prevent chart redraws when parent widgets update.
5. **Resource Disposal**:
   - Always cancel stream subscriptions and dispose `TextEditingController`, `FocusNode`, `AnimationController`, and `PageController` in `dispose()`.

---

## 5. Hive Data Layer & Registry

### Central Hive Type ID Registry
Before introducing any new Hive model, inspect this table to prevent type ID collisions:

| Type ID | Model Class | File Path |
| :--- | :--- | :--- |
| `0` | `CategoryModel` | `lib/data/models/category/category_model.dart` |
| `1` | `TransactionModel` | `lib/data/models/transaction/transaction_model.dart` |
| `2` | `TransactionType` (enum) | `lib/data/models/enum/enum.dart` |
| `3` | `BudgetModel` | `lib/data/models/budget/budget_model.dart` |
| `4` | `RecurringTransactionModel` | `lib/data/models/recurring/recurring_transaction_model.dart` |
| `5` | `RecurrenceFrequency` (enum) | `lib/data/models/recurring/recurrence_frequency.dart` |
| **6** | *Next Available ID* | — |

### Safe Box Opening & Code Generation
- **NEVER** call `Hive.openBox()`.
- **ALWAYS** use `openBoxSafely<T>(name)` or `openUntypedBoxSafely(name)` from `lib/core/storage/hive_box_helper.dart`.
- Whenever modifying models or fields, run:
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```
- Always register new adapters in `main.dart` before opening boxes.

---

## 6. UI & Design System Standards

1. **Canonical Shared Widgets (`lib/shared/widgets/`)**:
   Check this list before writing any custom UI element:
   - `MButton`: Primary/secondary button with gradient, loading state, and border support.
   - `MTextFormField`: Styled form input with prefix/suffix icons, read-only mode, and validation.
   - `MAppBar`: Standard application bar styled for the theme.
   - `MFloatingButton`: Floating action button with the branded gradient.
   - `MEmptyState`: Standard empty list placeholder with illustration, title, subtitle, and action button.
   - `MConfirmDialog`: Standard confirmation/delete bottom sheet.
   - `MTransactionTile`: Standard transaction row item with category icon, amount, and date.
   - `MPriceInfoTile`: Summary tile for balance/income/expense.
   - `MonthPickerSheet` & `PeriodFilterSection`: Standard date filtering components.
   - `ReceiptAttachmentField`: Image picker for transaction receipt attachments.
   - `MSectionHeading`: Standard header with optional trailing action.
2. **Design Tokens (`MColors` & `MSizes`)**:
   - **Centralized Constants Enforcement**: NEVER declare raw color hex codes (`Color(0xFF...)`), ad-hoc color variables, or magic spacing numbers in single widget or feature files.
   - **Always Import**: Always import and use `MColors` (`lib/core/constants/colors.dart`) and `MSizes` (`lib/core/constants/sizes.dart`).
   - **Colors**: Use `MColors.primary`, `MColors.secondary`, `MColors.tertiary`, `MColors.bgLight`, `MColors.cardDark`, `MColors.lightBorder`, `MColors.darkBorder`, etc.
   - **Sizes**: Never use arbitrary integers for spacing/radii. Use `MSizes.xs` (4), `MSizes.sm` (8), `MSizes.md` (16), `MSizes.lg` (24), `MSizes.spaceBtwItems` (16), `MSizes.spaceBtwSections` (32), `MSizes.borderRadiusMd` (8), `MSizes.buttonRadius` (12).
3. **Currency & Localization**:
   - Never hardcode `$`, `€`, or `₹` in UI strings.
   - Access selected currency via `CurrencyScope.of(context)` or format using `MoneyFormat.format(amount, symbol: ...)`.
4. **Theme Support**:
   - Support both Light and Dark themes. Never assume a white background.
   - Use `Theme.of(context)` or `MHelperFunctions.isDarkMode(context)` for brightness-dependent rendering.

---

## 7. Modular Rules Reference

For detailed standards on specific subsystems, consult the modular rule files:
- [Architecture & Layer Organization](.agents/rules/architecture.md)
- [Flutter & Dart Coding Standards](.agents/rules/flutter-standards.md)
- [BLoC & State Management Standards](.agents/rules/bloc-standards.md)
- [Hive Local Database Standards](.agents/rules/hive-standards.md)
- [UI & Reusable Widget Standards](.agents/rules/ui-standards.md)
- [Editorial Design System](.agents/rules/editorial-design-system.md)
- [Editorial Frontend Design Skill](.agents/skills/editorial-frontend-design/SKILL.md)

---

## 8. AI Agent Pre-Completion Checklist & Zero Problems Policy

> [!IMPORTANT]
> **Zero Problems in IDE Policy**: Before ending ANY turn or submitting any response, the agent **MUST** ensure the IDE Problems tab has **0 errors, 0 warnings, and 0 infos**.
> - **Clean Imports**: No unused imports (`dart:math`), no redundant imports (`dart:ui` when importing `material.dart`).
> - **SDK Version Accuracy**: Use Flutter 3.29+ compatible types (e.g. `CardThemeData` instead of `CardTheme` in `ThemeData.cardTheme`).
> - **No Broken Contracts**: Type arguments must be valid, null safety respected, and const applied cleanly.

Before marking any task as complete, every AI agent must execute this verification workflow:

1. [ ] **Verify Reusability**: Did you reuse `MButton`, `MTextFormField`, `MColors`, `MSizes`, and `shared/widgets/` instead of reinventing them?
2. [ ] **Verify Architecture**: Does the change respect `UI -> BLoC -> Repository -> Datasource` without layer bypassing?
3. [ ] **Verify Type Safety & Null Safety**: Are all types explicit and sound null-safe?
4. [ ] **Run Code Generation** (if Hive models were modified):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
5. [ ] **Verify Zero IDE Problems**:
   Ensure **0 errors**, **0 warnings**, and **0 infos** across all modified files. Check imports, deprecated API aliases, and type compatibility.
6. [ ] **Format Dart Files**:
   ```bash
   dart format lib/
   ```
