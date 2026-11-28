part of 'recurring_bloc.dart';

abstract class RecurringEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadRecurring extends RecurringEvent {}

class AddRecurring extends RecurringEvent {
  AddRecurring(this.item);

  final RecurringTransactionModel item;

  @override
  List<Object?> get props => [item];
}

class UpdateRecurring extends RecurringEvent {
  UpdateRecurring(this.item);

  final RecurringTransactionModel item;

  @override
  List<Object?> get props => [item];
}

class ToggleRecurringActive extends RecurringEvent {
  ToggleRecurringActive(this.rId);

  final String rId;

  @override
  List<Object?> get props => [rId];
}

class DeleteRecurring extends RecurringEvent {
  DeleteRecurring(this.rId);

  final String rId;

  @override
  List<Object?> get props => [rId];
}

class ProcessDueRecurring extends RecurringEvent {}
