# Project Architecture & Folder Organization

This project strictly adheres to a **Feature-First + Clean Architecture** structure.

---

## 1. Directory Structure & Responsibilities

```
lib/
├── app.dart                   # MaterialApp setup with Theme, CurrencyScope, LockGate
├── main.dart                  # Hive bootstrap, box opening, DI & MultiBlocProvider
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

---

## 2. Feature Slicing Anatomy

Every active feature under `lib/features/<feature>/` should maintain the following internal structure:
- `bloc/`: `<feature>_bloc.dart`, `<feature>_event.dart`, `<feature>_state.dart`.
- `view/`: Complete screen widgets (`<action>_<entity>_screen.dart`, `<entity>_detail_screen.dart`).
- `widgets/`: Feature-scoped reusable UI components used only inside this feature.
- `utils/`: Feature-scoped calculation helpers, filters, or formatters.

### Naming Conventions for Feature Folders
- Use **pluralized names** consistently for collection features:
  - `features/categories/` (Active — do NOT use empty `category/`)
  - `features/transactions/` (Active — do NOT use empty `transaction/`)
  - `features/budgets/` (Active)

---

## 3. Layer Dependency Rules

```
UI (Screens & Feature Widgets)
        ↓
BLoC (lib/features/<feature>/bloc/)
        ↓
Repositories (lib/data/repositories/)
        ↓
Datasources (lib/data/datasources/)
        ↓
Storage Engine (Hive Boxes)
```

1. **Downwards Only**: Upper layers can depend on lower layers, never the reverse.
2. **No Skipping Layers**: UI widgets must not access Repositories or Datasources directly.
3. **Cross-Feature Decoupling**: Feature A must never import widgets or internal utilities from Feature B. If a widget or utility is needed by multiple features, promote it to `lib/shared/widgets/` or `lib/core/utils/`.
4. **Data Layer Independence**: `lib/data/` must never import from `lib/features/` or `lib/shared/`.
