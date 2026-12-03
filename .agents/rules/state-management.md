# State Management (BLoC) Rules

Packages: `flutter_bloc`, `bloc`, `equatable`. No other state-management package.

## Structure

One BLoC per feature in `lib/features/<feature>/bloc/` as `_bloc.dart`, `_event.dart`, `_state.dart`. BLoCs are registered in `main.dart`'s `MultiBlocProvider`. Current list and dependencies: `references/project-structure.md`.

## Events

- Extend an abstract `<Feature>Event extends Equatable` with `props`.
- Follow the naming already used in that feature (for example `LoadTransaction`, `LoadBudgets`, `LoadDebts`). For new events use `<Verb><Subject>`.
- Payloads are immutable.

## States

- Extend an abstract `<Feature>State extends Equatable` with correct `props`.
- Existing lifecycle: `Initial`, `Loading`, `Loaded`, `Error`. Transactions, Budgets, Categories and Debts also have a transient `Success`; Recurring and Settings do not. Match the feature you are editing.
- Collections inside states are unmodifiable copies.
- `Error` carries a user-friendly `message`. Do not pass `e.toString()` to the UI (`DebtBloc` does today, KI-17; do not copy it).

## Handlers

- Register with `on<Event>(_handler)`; inject repositories through the constructor.
- Wrap async handlers in `try/catch` and emit an error state. A handler that returns early must still emit a state when the user is waiting (KI-16).
- Dispatch the initial load from the provider in `main.dart`. New BLoCs must not dispatch events from their own constructor (`DebtBloc` and `SettingsBloc` do today).
- `bloc_concurrency` is **not** a dependency. Do not add it without approval. Keep handlers idempotent and do not interleave read-modify-write across `await`s on shared data. Multi-repository mutations: see `architecture.md`.
- BLoCs never access Hive, and never import widgets or `BuildContext`.

## UI integration

- `BlocBuilder`: rebuild UI. Use `buildWhen`, `BlocSelector` or `context.select` when a widget depends on a slice of state, especially lists and charts.
- `BlocListener` (with `listenWhen`): one-off side effects only (navigation, SnackBars).
- `BlocConsumer`: only when one widget needs both.
- Dispatch events from callbacks or `initState`, never from `build()`.
- Read **actual** field names from the state class before using them. Do not assume them.

```dart
BlocSelector<FeatureBloc, FeatureState, int>(
  selector: (state) => /* read the real field from the Loaded state */ 0,
  builder: (context, value) => Text('$value'),
)
```
