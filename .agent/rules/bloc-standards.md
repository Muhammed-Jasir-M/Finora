# BLoC & State Management Standards

This project uses `flutter_bloc: ^9.0.0` with `bloc: ^9.0.0` and `equatable: ^2.0.7` for predictable, reactive, and testable state management.

---

## 1. Feature BLoC Structure

Each feature boundary maintains its own BLoC trio inside `lib/features/<feature>/bloc/`:
```
lib/features/<feature>/bloc/
├── <feature>_bloc.dart
├── <feature>_event.dart
└── <feature>_state.dart
```

---

## 2. Event Standards

- **Class Definition**:
  - All events must extend `Equatable` with an abstract base event:
    ```dart
    abstract class TransactionEvent extends Equatable {
      const TransactionEvent();
      @override
      List<Object?> get props => [];
    }
    ```
- **Naming Convention**:
  - Name events imperatively using `<Verb><Subject>` (e.g. `LoadTransaction`, `AddTransaction`, `UpdateTransaction`, `DeleteTransaction`).
  - Events must contain immutable payload data (e.g. `final TransactionModel transaction;`).

---

## 3. State Standards

- **Class Definition**:
  - All states must extend `Equatable` and accurately implement `List<Object?> get props`:
    ```dart
    abstract class TransactionState extends Equatable {
      const TransactionState();
      @override
      List<Object?> get props => [];
    }
    ```
- **Canonical Lifecycle States**:
  Every feature BLoC should define standard lifecycle states:
  - `<Feature>Initial`: Default state before data is requested.
  - `<Feature>Loading`: Emitted while an asynchronous operation is in flight.
  - `<Feature>Loaded`: Emitted on successful resolution with the strongly typed payload.
  - `<Feature>Error`: Emitted on failure, containing a descriptive error message (`final String message`).
- **Immutability**:
  - States and their nested collections must be immutable. Use `List.unmodifiable` or create new list instances when updating.

---

## 4. BLoC Logic Implementation

- **Handler Registration**:
  - Register handlers in the constructor via `on<Event>(_handler)`:
    ```dart
    class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
      TransactionBloc({required TransactionRepository repository})
          : _repository = repository,
            super(TransactionInitial()) {
        on<LoadTransaction>(_onLoadTransaction);
        on<AddTransaction>(_onAddTransaction);
      }
      final TransactionRepository _repository;
      ...
    }
    ```
- **Error Handling**:
  - All async handlers must be wrapped in `try-catch`:
    ```dart
    Future<void> _onLoadTransaction(
      LoadTransaction event,
      Emitter<TransactionState> emit,
    ) async {
      emit(TransactionLoading());
      try {
        final data = await _repository.getAll();
        emit(TransactionLoaded(data));
      } catch (e) {
        emit(TransactionError(e.toString()));
      }
    }
    ```
- **Zero UI Knowledge**:
  - BLoCs must never import `BuildContext`, `MaterialApp`, or UI widgets.
  - BLoCs must never interact directly with Hive boxes; they consume repositories.

---

## 5. UI Integration & Rebuild Prevention

- **`BlocBuilder`**: Use for rebuilding UI widgets based on state. Always provide `buildWhen` when only a sub-property triggers the rebuild:
  ```dart
  BlocBuilder<TransactionBloc, TransactionState>(
    buildWhen: (previous, current) => previous.runtimeType != current.runtimeType,
    builder: (context, state) { ... },
  )
  ```
- **`BlocListener`**: Use strictly for one-off side effects (navigation, SnackBars, dialogs). Never mutate state or rebuild UI inside `listener`.
- **`BlocConsumer`**: Use when a single widget needs both UI rebuild and side-effect execution.
- **Dispatching Events**:
  - Dispatch events in response to user actions (`onPressed`, `onTap`) or lifecycle initialization (`initState`):
    ```dart
    context.read<TransactionBloc>().add(AddTransaction(transaction));
    ```
  - **Never** dispatch events inside a widget's `build()` method.
