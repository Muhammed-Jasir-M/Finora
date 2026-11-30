# Flutter & Dart Rules

Baseline: Flutter 3.41.9, Dart 3.11.5, with `sdk: ^3.6.0` in `pubspec.yaml` unchanged. Lints come from `package:flutter_lints/flutter.yaml`.

## Naming and files

- Classes, enums and typedefs: `UpperCamelCase`. Members and variables: `lowerCamelCase`. Files and folders: `snake_case`. Private members start with `_`.
- Imports use absolute `package:finora/...` paths, ordered: `dart:`, `package:flutter`, other packages, `package:finora`. No unused or redundant imports.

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

Use `Color.withValues(alpha:)`, `WidgetStateProperty`, `CardThemeData`. Do not introduce deprecated APIs. Check analyzer output when running it is authorized.

## Design values

No raw `Color(0x...)`, `Colors.*` (except `Colors.transparent`), numeric spacing, radius, border width or font-size literals, and no `GoogleFonts.*` outside `lib/core/theme/text_theme.dart`. See `ui-and-design-system.md`.

## Comments

Comment _why_, not what. No commented-out code. Any unexplained numeric constant gets a named constant or a comment.

## Dependencies

No new, removed or upgraded dependency without approval. `pubspec.lock` is never hand-edited.
