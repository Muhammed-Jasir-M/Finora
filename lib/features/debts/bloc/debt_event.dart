part of 'debt_bloc.dart';

abstract class DebtEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadDebts extends DebtEvent {}

class AddDebt extends DebtEvent {
  AddDebt({
    required this.debt,
    this.logTransaction = true,
    this.category,
  });

  final DebtModel debt;
  final bool logTransaction;
  final CategoryModel? category;

  @override
  List<Object?> get props => [debt, logTransaction, category];
}

class UpdateDebt extends DebtEvent {
  UpdateDebt(this.debt);

  final DebtModel debt;

  @override
  List<Object?> get props => [debt];
}

class DeleteDebt extends DebtEvent {
  DeleteDebt({
    required this.debtId,
    this.deleteLinkedTransactions = true,
  });

  final String debtId;
  final bool deleteLinkedTransactions;

  @override
  List<Object?> get props => [debtId, deleteLinkedTransactions];
}

class AddSettlement extends DebtEvent {
  AddSettlement({
    required this.debtId,
    required this.settlement,
    this.logTransaction = true,
    this.category,
  });

  final String debtId;
  final DebtSettlementModel settlement;
  final bool logTransaction;
  final CategoryModel? category;

  @override
  List<Object?> get props => [debtId, settlement, logTransaction, category];
}

class DeleteSettlement extends DebtEvent {
  DeleteSettlement({
    required this.debtId,
    required this.settlementId,
    this.deleteLinkedTransaction = true,
  });

  final String debtId;
  final String settlementId;
  final bool deleteLinkedTransaction;

  @override
  List<Object?> get props => [debtId, settlementId, deleteLinkedTransaction];
}
