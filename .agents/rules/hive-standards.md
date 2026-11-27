# Hive Local Database Standards

Finora is an offline-first application that relies on **Hive** (`hive: ^2.2.3`, `hive_flutter: ^1.1.0`) for fast, key-value and object storage.

---

## 1. Central Hive Type ID Registry

To prevent catastrophic type adapter ID collisions, maintain and verify this registry before adding any `@HiveType`:

| Type ID | Model Class | File Path |
| :--- | :--- | :--- |
| `0` | `CategoryModel` | `lib/data/models/category/category_model.dart` |
| `1` | `TransactionModel` | `lib/data/models/transaction/transaction_model.dart` |
| `2` | `TransactionType` (enum) | `lib/data/models/enum/enum.dart` |
| `3` | `BudgetModel` | `lib/data/models/budget/budget_model.dart` |
| **4** | *Next Available ID* | — |

---

## 2. Model Authoring Standards

1. **Class Definition**:
   - Persisted models must extend `HiveObject`.
   - Annotate with `@HiveType(typeId: N)`.
   - Annotate every persistable field with unique `@HiveField(index)`.
   - Include `part '<name>.g.dart';`.
2. **Immutability & Copying**:
   - Provide a complete `copyWith(...)` method for every model to support immutable updates.
3. **Code Generation**:
   - After adding or modifying `@HiveType` or `@HiveField`, run:
     ```bash
     dart run build_runner build --delete-conflicting-outputs
     ```
4. **Adapter Registration**:
   - Register all adapters in `lib/main.dart` before any box is opened:
     ```dart
     Hive.registerAdapter(BudgetModelAdapter());
     Hive.registerAdapter(CategoryModelAdapter());
     Hive.registerAdapter(TransactionModelAdapter());
     Hive.registerAdapter(TransactionTypeAdapter());
     ```

---

## 3. Safe Box Opening

**Never** call `Hive.openBox()` directly. An unexpected crash or schema mismatch can throw a `HiveError`.

**Always** use the safe helper functions from `lib/core/storage/hive_box_helper.dart`:
```dart
// For strongly typed boxes:
final box = await openBoxSafely<TransactionModel>('transactions');

// For untyped / settings boxes:
final settingsBox = await openUntypedBoxSafely('app_settings');
```

---

## 4. Encapsulation & Separation of Concerns

1. **Datasources (`lib/data/datasources/`)**:
   - The **only** layer permitted to import and operate directly on Hive `Box<T>` is `lib/data/datasources/*_local_datasource.dart`.
   - A datasource injects the `Box<T>` via its constructor:
     ```dart
     class BudgetLocalDatasource {
       BudgetLocalDatasource({required Box<BudgetModel> box}) : _box = box;
       final Box<BudgetModel> _box;
       ...
     }
     ```
2. **Repositories (`lib/data/repositories/`)**:
   - Repositories coordinate datasources and expose high-level domain operations to BLoCs.
   - BLoCs and UI widgets must **NEVER** import datasources or boxes directly.
