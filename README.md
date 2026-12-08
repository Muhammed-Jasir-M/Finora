# Finora

Offline-first personal finance app built with Flutter. Track income and expenses, set budgets, view charts, and keep everything on your device — no account, no cloud.

| | |
|---|---|
| **App name** | Finora |
| **Package ID** | `com.finora.app` |
| **Version** | 1.6.0 |
| **Platform** | Android |

## About

Finora helps you manage day-to-day money: log transactions with categories and notes, attach receipt photos, automate recurring subscriptions, forecast investments and loans with financial planners, set monthly budgets, and review spending trends. All data is stored locally using Hive. Optional PIN and biometric lock protect the app on your device.

## Features

- **Dashboard & Home Widget** — Total balance across accounts, monthly net cashflow, recent transactions, plus an Android home-screen widget with today's spend, account balances, and 1-tap `+ Expense` / `+ Transfer`
- **Multiple Accounts & Transfers** — Track Cash, Bank, UPI, and Credit Card balances, transfer between accounts, and inspect month-wise Opening/Inflow/Outflow/Closing statements
- **Transactions** — Add, edit, delete, multi-criteria filter, search, swipe-to-edit/delete, clickable URLs in notes, and compressed image/receipt attachments
- **Savings Goals & Debts** — Sinking funds with milestone tracking and deposit history, plus lending/borrowing debt tracking with partial settlements
- **Recurring Transactions & Subscriptions** — Manage daily, weekly, monthly, and yearly recurring commitments with auto-logging and offline due-date reminders
- **Financial Planning Suite** — Built-in offline calculators:
  - **Loan / EMI Calculator** with annual amortization schedule
  - **SIP Investment Calculator** with annual wealth growth schedule
  - **Compound Interest Calculator** with periodic compounding schedules
  - **Savings Goal Planner** with weekly & monthly savings roadmap
  - **Standard & Scientific Calculator** with real-time live preview and calculation history
- **Stats & Analytics** — Interactive category breakdown donut charts, daily/monthly spending trend lines, insights, and Year-in-Review / Range Summary
- **Budgets** — Total or per-category monthly spending limits with live progress
- **Categories** — Customizable income/expense categories (icons & colors)
- **Settings** — Theme (Light & Dark), currency selection, profile name, app lock, biometrics, in-app feedback
- **Backup, Reminders & Export** — Full ZIP archive backup/restore (database + receipt images), weekly/monthly backup reminders, CSV export, and PDF/CSV monthly reports
- **Offline & Private** — 100% offline-first storage (no login, no tracking, no cloud dependencies)

## Tech stack

| Layer | Tools |
|-------|--------|
| **Framework** | Flutter, Dart 3.6+ |
| **State management** | `flutter_bloc`, `equatable` |
| **Local database** | Hive, `hive_flutter` |
| **Charts** | `fl_chart` |
| **Security** | `local_auth`, `flutter_secure_storage`, `crypto` |
| **Media & files** | `image_picker`, `file_picker`, `path_provider` |
| **Export / share** | `share_plus`, `csv`, `pdf`, `archive`, `url_launcher` |
| **Notifications** | `flutter_local_notifications`, `timezone` |
| **UI** | Material 3, bundled `Poppins` & `Lato` fonts, `font_awesome_flutter` |

## Architecture

```
lib/
├── core/           # Theme, backup, CSV export, app lock, Hive helpers
├── data/           # Models, datasources, repositories
├── features/       # Feature modules (dashboard, transactions, stats, …)
└── shared/         # Reusable widgets (app bar, tiles, dialogs, …)
```

Each feature follows **BLoC → Repository → Datasource** with Hive as the single source of truth on device.

## Getting started

### Prerequisites

1. Install [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.6 or newer)
2. Install [Git](https://git-scm.com/)
3. Use **VS Code** or **Android Studio** with Flutter/Dart plugins
4. Connect a device or start an emulator, then verify:

```bash
flutter doctor
```

### Clone & run

```bash
git clone https://github.com/Muhammed-Jasir-M/Money-Tracker-App.git
cd Money-Tracker-App
flutter pub get
flutter run
```

When prompted, pick your device (Android phone, emulator, Chrome, etc.).

### Release build (optional)

```bash
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Developer notes

**Regenerate app icon** — replace `assets/icon/app_icon.png` (1024×1024), then:

```bash
dart run flutter_launcher_icons
```

**Regenerate Hive adapters** — after changing `@HiveType` models:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Author

**Muhammed Jasir** — [GitHub](https://github.com/Muhammed-Jasir-M)
