# Data & Hive Rules

Treat user financial data as irreplaceable. Registry: `references/hive-type-registry.md`. Known defects: `references/known-issues.md`.

## Type IDs and field IDs

- Before adding any `@HiveType`, read the registry **and** the local `lib/data/models` source. The registry may lag unpushed edits.
- Never reuse a type ID. Never renumber, repurpose or reuse a field ID, even for a deleted field.
- New fields take the next unused index and must be nullable or have a safe default so old records still load.
- Changing a field's type, or removing a field, is a schema change. Treat it as high-risk and write a tested migration.
- Enums: append new values only, with new field indexes. Never reorder or remove.
- After changing annotated models, regenerate adapters only when authorized: `dart run build_runner build --delete-conflicting-outputs`. Commit generated `*.g.dart` files with the model change.
- Register every adapter in `main.dart` **before** any box is opened.
- Adding a persisted model follows the checklist in the registry file, including backup export, import and clear, and the sample-data seeder.

## Layer rules

- Only `*_local_datasource.dart` files hold a `Box`. Repositories orchestrate. BLoCs and UI never see boxes.
- Multi-step writes (cascades, restore, seeding, linked transactions) are validated first, then applied in a defined order with a failure plan (KI-16).

## Opening boxes and error recovery

`openBoxSafely` and `openUntypedBoxSafely` currently delete the box on `HiveError` (KI-01). Therefore:

- **Never delete a box, file or record as automatic recovery.** Do not copy this pattern. Do not add new callers beyond what exists.
- Replacing the helper's behavior is a high-risk, user-approved task.
- Required recovery policy for that task:
  1. Never delete. Preserve the original box files, and copy them to a timestamped quarantine location before any further attempt.
  2. Surface a clear, recoverable error state in the UI. Offer restore from backup.
  3. Deletion happens only through an explicit user action, with a destructive `MConfirmDialog` and a prior offer to export.

## Destructive operations

`clearAll()` and similar are allowed only inside a validated restore, an explicit user-confirmed reset, or the debug-only sample-data loader. Never from error handlers, startup or seeding in release builds. A confirmation dialog for a destructive action must list **everything** that will be erased and use `isDestructive: true` (the sample-data dialog today omits debts and recurring and uses `false`, KI-18).

## Backup and restore requirements

Targets for any approved backup task. Current gaps: KI-02.

1. **Completeness:** every persisted box (transactions, categories, budgets, **recurring**, debts), all settings including `autoLockTimeoutSeconds`, and receipt files. The raw JSON export must match the ZIP export in coverage, or be clearly labeled partial.
2. **Versioned format:** `backupVersion` is 2 today. Raise it whenever the format gains or changes a section (adding debts without a bump caused KI-02c). Reject newer versions with a clear message. Migrate older ones.
3. **Never clear what the backup cannot replace.** Restore clears a box only if the backup's version guarantees that section is present and valid. A missing section means "leave current data untouched", never "delete".
4. **Validate before touching data:** parse the whole archive (version, required fields, types, enum names, receipt references) into models **before** any `clearAll()`.
5. **Atomic outcome:** snapshot current data before applying. On any failure, roll back and report. Never leave partial data.
6. **All repositories are required** for backup and restore. An optional repository silently drops data (KI-02d).
7. **Secrets:** the PIN hash and secure storage are never included in backups and never altered by restore, unless a separate approved change says so.
8. **Tests:** round trip including debts and recurring, corrupt archive, truncated archive, wrong version, pre-debts backup, failure mid-restore with rollback.
9. Exported files contain financial data. See `security-and-privacy.md`.

## Settings box

`app_settings` is an untyped box (not a Hive type). Keys in `settings_local_datasource.dart`: `themeMode`, `userName`, `currencySymbol`, `lockEnabled`, `useBiometric`, `onboardingCompleted`, `autoLockTimeoutSeconds`. Never rename a key without a migration.

## Seed data

The sample-data seeder clears user data (KI-18). It is debug-only: the UI entry must stay behind `kDebugMode`, and release builds must not be able to reach it.
