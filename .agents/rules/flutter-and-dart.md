# Flutter & Dart Rules

Baseline: Flutter 3.50.1, Dart 3.14.0 (verified locally), with `sdk: ^3.6.0` in `pubspec.yaml`. Lints come from `package:flutter_lints/flutter.yaml` (v6).

## Naming and files

- Classes, enums and typedefs: `UpperCamelCase`. Members and variables: `lowerCamelCase`. Files and folders: `snake_case`. Private members start with `_`.
- Imports use absolute `package:finora/...` paths, ordered: `dart:`, `package:flutter` / `package:material_ui` / `package:cupertino_ui`, other packages, `package:finora`. No unused or redundant imports. Use `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart` rather than deprecated `package:flutter/material.dart` / `cupertino.dart`.

## Types and null safety

- Declare generic types explicitly. Avoid `dynamic`; validate and convert at JSON or Hive boundaries.
- Avoid `!` unless an immediately preceding check guarantees non-null.
- Prefer `final` and immutable data. Use `const` constructors and widgets wherever possible.

## Widgets

- `build()` is pure: no I/O, repository calls, futures, controller creation or event dispatch.
- Keep widgets under about 150 lines. Extract private `StatelessWidget` classes, not helper methods that return widgets.
- Dispose every `TextEditingController`, `FocusNode`, `ScrollController`, `AnimationController` and `StreamSubscription` in `dispose()`.
- After an `await`, check `mounted` or `context.mounted` before using `BuildContext`.

## Errors and logging

- Catch specific exceptions first (`HiveError`, `PlatformException`, `FileSystemException`).
- Empty `catch` blocks are forbidden. Handle, rethrow, or convert to a user-facing error state.
- No `print`. `debugPrint` only for non-sensitive diagnostics, never PINs, amounts or notes.

## Modern API

Use `Color.withValues(alpha:)`, `WidgetStateProperty`, `CardThemeData`, `SharePlus.instance.share(ShareParams(...))`, `FilePicker.pickFile(...)`, and `local_auth` v3 direct `authenticate(...)` parameters. Do not introduce deprecated APIs. Check analyzer output when running it is authorized.

## Design values

No raw `Color(0x...)`, `Colors.*` (except `Colors.transparent`), numeric spacing, radius, border width or font-size literals, and no `GoogleFonts.*` outside `lib/core/theme/text_theme.dart`. See `ui-and-design-system.md`.

## Comments

Comment _why_, not what. No commented-out code. Any unexplained numeric constant gets a named constant or a comment.

## Dependencies

No new, removed or upgraded dependency without approval. `pubspec.lock` is never hand-edited.
