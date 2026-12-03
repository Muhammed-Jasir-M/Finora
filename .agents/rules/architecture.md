# Architecture Rules

Folder facts live in `references/project-structure.md`. Current deviations live in `references/known-issues.md`.

## Layers

```
UI (screens, widgets) → BLoC → Repository → Datasource → Hive
```

Dependencies point downward only. Do not skip a layer.

| Layer      | Location                                                 | Responsibility                                 | Must not                                                      |
| ---------- | -------------------------------------------------------- | ---------------------------------------------- | ------------------------------------------------------------- |
| UI         | `lib/features/<f>/view`, `widgets`; `lib/shared/widgets` | Render state, dispatch events                  | Import Hive, datasources or repositories; hold business logic |
| BLoC       | `lib/features/<f>/bloc`                                  | Turn events into states via repositories       | Import widgets or `BuildContext`; touch Hive                  |
| Repository | `lib/data/repositories`                                  | Domain operations over one or more datasources | Import features or UI                                         |
| Datasource | `lib/data/datasources`                                   | The **only** code holding a Hive `Box`         | Contain business rules                                        |
| Models     | `lib/data/models`                                        | Persisted entities and enums                   | Import UI                                                     |

UI may import `data/models` types. It may not import `data/repositories`, `data/datasources` or Hive.

## Import boundaries (enforceable)

- `lib/data/**` imports nothing from `features/`, `shared/` or widget libraries.
- `lib/core/**` imports nothing from `features/` or `shared/`.
- `lib/shared/**` imports nothing from `features/`.
- A feature never imports another feature's `widgets`, `bloc` or `utils`. Code needed by two features moves to `lib/shared/widgets` (UI) or `lib/core` (logic).
- **Navigation aggregators.** `features/shell` and `features/hub` may import other features' top-level `view/` screens, for navigation only. No widgets, BLoCs or utils, and no data layer. Do not turn another feature into an aggregator without approval.
- Composition roots (`main.dart`, `app.dart`) may construct datasources, repositories and BLoCs.
- BLoC files import only the UI types they genuinely need, narrowly (for example `import 'package:material_ui/material_ui.dart' show ThemeMode;`), never widgets or `BuildContext`.

Do not add new violations. When touching a file that already violates a boundary, do not widen the violation. Fix it only if the fix is within the task or the user approves.

## Repository access from UI

Every BLoC exposes a `repository` getter and UI currently uses it to build services (KI-03). Do **not** add new `context.read<XBloc>().repository` uses. Expose a BLoC event, or a provider created at the composition root, instead.

## Multi-repository workflows

An operation that writes through more than one repository (for example a debt plus its linked transaction, KI-16) needs a single owner with a documented order and failure behavior. Put new workflows in a repository or service method. Do not extend existing BLoC orchestration without handling partial failure (validate first, apply in a safe order, undo on error, report).

## Feature anatomy

```
lib/features/<feature>/
├── bloc/     <feature>_bloc.dart, _event.dart, _state.dart
├── view/     full screens
├── widgets/  used only by this feature
└── utils/    pure helpers for this feature
```

Use the names already in the tree. Do not create parallel empty folders.

## Services and orchestration

Backup, export, lock and receipt logic live in `lib/core/*`. Screens must not construct services or repositories.

## Dependency injection and initialization

`main.dart` is the single bootstrap path: initialize Hive → register **all** adapters → open boxes → datasources → repositories → `MultiBlocProvider`. New repositories and BLoCs are registered there. Constructors take dependencies as `required` parameters. No service locator package.

## Navigation

`Navigator` with `MaterialPageRoute`, via `MHelperFunctions.navigateToScreen`. Do not add a routing package.

## Errors and loading

Every async user flow has loading, success/empty and error handling in the BLoC state, with user-friendly messages. Never show raw exception text.

## Reuse

Search `lib/shared/widgets` and `lib/core/utils` before writing new code. Duplicating business logic or formatting is a defect. Create a new abstraction only when it removes real duplication.
