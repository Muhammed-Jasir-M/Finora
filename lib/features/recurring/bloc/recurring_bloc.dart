import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/repositories/recurring_repository.dart';

part 'recurring_event.dart';
part 'recurring_state.dart';

class RecurringBloc extends Bloc<RecurringEvent, RecurringState> {
  RecurringBloc({required RecurringRepository repository})
      : _repository = repository,
        super(RecurringInitial()) {
    on<LoadRecurring>(_onLoadRecurring);
    on<AddRecurring>(_onAddRecurring);
    on<UpdateRecurring>(_onUpdateRecurring);
    on<ToggleRecurringActive>(_onToggleRecurringActive);
    on<DeleteRecurring>(_onDeleteRecurring);
    on<LogRecurringOccurrence>(_onLogRecurringOccurrence);
    on<ProcessDueRecurring>(_onProcessDueRecurring);
  }

  final RecurringRepository _repository;

  RecurringRepository get repository => _repository;

  Future<void> _onLoadRecurring(
    LoadRecurring event,
    Emitter<RecurringState> emit,
  ) async {
    emit(RecurringLoading());
    try {
      final items = await _repository.getRecurring();
      emit(RecurringLoaded(items: items));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }

  Future<void> _onAddRecurring(
    AddRecurring event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _repository.addRecurring(event.item);
      final items = await _repository.getRecurring();
      emit(RecurringLoaded(items: items));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }

  Future<void> _onUpdateRecurring(
    UpdateRecurring event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _repository.updateRecurring(event.item);
      final items = await _repository.getRecurring();
      emit(RecurringLoaded(items: items));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }

  Future<void> _onToggleRecurringActive(
    ToggleRecurringActive event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _repository.toggleActive(event.rId);
      final items = await _repository.getRecurring();
      emit(RecurringLoaded(items: List.of(items)));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }

  Future<void> _onDeleteRecurring(
    DeleteRecurring event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _repository.deleteRecurring(event.rId);
      final items = await _repository.getRecurring();
      emit(RecurringLoaded(items: items));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }

  Future<void> _onLogRecurringOccurrence(
    LogRecurringOccurrence event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _repository.logOccurrence(
        item: event.item,
        scheduledDate: event.scheduledDate,
        paidDate: event.paidDate,
      );
      final items = await _repository.getRecurring();
      emit(RecurringLoaded(items: items));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }

  Future<void> _onProcessDueRecurring(
    ProcessDueRecurring event,
    Emitter<RecurringState> emit,
  ) async {
    try {
      await _repository.processDueItems();
      final items = await _repository.getRecurring();
      emit(RecurringLoaded(items: items));
    } catch (e) {
      emit(RecurringError(e.toString()));
    }
  }
}
