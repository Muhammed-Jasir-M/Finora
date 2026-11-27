# Flutter & Dart Coding Standards

These standards govern all Dart and Flutter code written in this project. Every engineer and AI agent must adhere to them.

---

## 1. Official Dart & Flutter Conventions

- **Language Level**: Dart 3.6+ with strict sound null safety.
- **Naming Conventions**:
  - `UpperCamelCase` (PascalCase) for classes, enums, typedefs, and extension names (`TransactionBloc`, `BudgetModel`, `TransactionType`).
  - `lowerCamelCase` for variables, parameters, getters, setters, and methods (`transactionRepository`, `openBoxSafely()`, `getAll()`).
  - `lowercase_with_underscores` (snake_case) for file and folder names (`transaction_tile.dart`, `budget_local_datasource.dart`).
  - Prefix private members with `_` (`_repository`, `_box`, `_onLoad()`).

---

## 2. Null Safety & Type Safety

- **Avoid Force Unwraps (`!`)**:
  - Never use `!` on nullable variables unless guarded by an immediate prior assertion or null check.
  - Prefer null-aware operators (`?.`, `??`, `??=`) or explicit condition guards (`if (item != null)`).
- **Strong Typing**:
  - Specify generic types explicitly: `List<TransactionModel>`, `Map<String, dynamic>`, `openBoxSafely<BudgetModel>('budgets')`.
  - Avoid raw `dynamic` unless interacting with untyped JSON or external dynamic maps. If `dynamic` is unavoidable, validate and convert at the boundary.

---

## 3. Widget Architecture & Performance Optimization

- **Const Constructors**:
  - Add `const` to constructors and widget instantiations wherever properties are compile-time constants.
  - This informs Flutter's framework to skip subtree rebuilds during change notifications.
- **Pure `build()` Methods**:
  - Keep the `build()` method strictly declarative.
  - **Forbidden inside `build()`**:
    - Asynchronous calls (`Future`, `Stream`).
    - Repository or datasource invocations.
    - Creating controllers (`TextEditingController`, `AnimationController`, `ScrollController`).
    - Modifying state (`setState`, adding BLoC events).
- **Widget Decomposition**:
  - Keep widgets focused and small (< 150 lines per widget).
  - Extract complex subtrees into dedicated private `StatelessWidget` classes rather than helper methods returning `Widget` (classes provide proper `const` caching and element lifecycle).
- **Repaint Boundaries**:
  - Wrap high-frequency or complex graphics (e.g. `fl_chart` in `stats/`, animations) with `RepaintBoundary` to isolate repaint operations.

---

## 4. Lifecycle & Resource Management

- **Controller & Subscription Disposal**:
  - Any `StatefulWidget` allocating a `TextEditingController`, `FocusNode`, `AnimationController`, `ScrollController`, or `StreamSubscription` **MUST** release it in `dispose()`:
    ```dart
    @override
    void dispose() {
      _controller.dispose();
      _focusNode.dispose();
      _subscription?.cancel();
      super.dispose();
    }
    ```

---

## 5. Error & Exception Handling

- **Granular Try-Catch**:
  - Wrap I/O, storage, file picker, and biometric operations in dedicated `try-catch` blocks.
  - Catch specific exceptions before fallback `catch (e)` (e.g. `on HiveError catch (e)`, `on PlatformException catch (e)`).
- **User-Facing Feedback**:
  - Do not silently swallow exceptions or print to console in production.
  - Pass user-friendly error messages through BLoC error states to display in `SnackBar` or alert dialogs.

---

## 6. Linter & Static Analysis

- The codebase adheres to `package:flutter_lints/flutter.yaml`.
- Run before finalizing any changes:
  ```bash
  flutter analyze
  dart format lib/
  ```
- **Zero tolerance**: All commits must pass with 0 errors and 0 warnings.
