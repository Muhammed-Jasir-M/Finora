part of 'debt_bloc.dart';

abstract class DebtState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DebtInitial extends DebtState {}

class DebtLoading extends DebtState {}

class DebtLoaded extends DebtState {
  DebtLoaded({
    required this.debts,
    required this.summary,
  });

  final List<DebtModel> debts;
  final DebtSummary summary;

  List<DebtModel> get activeDebts =>
      debts.where((d) => !d.isSettled && d.remainingAmount > 0).toList();

  List<DebtModel> get lentDebts =>
      activeDebts.where((d) => d.type == DebtType.lent).toList();

  List<DebtModel> get borrowedDebts =>
      activeDebts.where((d) => d.type == DebtType.borrowed).toList();

  List<DebtModel> get settledDebts =>
      debts.where((d) => d.isSettled || d.remainingAmount <= 0).toList();

  List<DebtModel> get overdueDebts => debts.where((d) => d.isOverdue).toList();

  @override
  List<Object?> get props => [debts, summary];
}

class DebtSuccess extends DebtState {
  DebtSuccess({
    required this.debts,
    required this.summary,
    required this.message,
  });

  final List<DebtModel> debts;
  final DebtSummary summary;
  final String message;

  @override
  List<Object?> get props => [debts, summary, message];
}

class DebtError extends DebtState {
  DebtError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
