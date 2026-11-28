part of 'recurring_bloc.dart';

abstract class RecurringState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RecurringInitial extends RecurringState {}

class RecurringLoading extends RecurringState {}

class RecurringLoaded extends RecurringState {
  RecurringLoaded({
    required this.items,
  });

  final List<RecurringTransactionModel> items;

  List<RecurringTransactionModel> get activeItems =>
      items.where((i) => i.isActive).toList();

  List<RecurringTransactionModel> get pausedItems =>
      items.where((i) => !i.isActive).toList();

  double get totalMonthlyCommitment =>
      activeItems.fold(0.0, (sum, item) => sum + item.monthlyEquivalent);

  /// Subscriptions due in the next 3 days
  List<RecurringTransactionModel> get upcomingDueItems {
    final now = DateTime.now();
    final cutoff = now.add(const Duration(days: 3));
    final due = activeItems.where((i) {
      return i.nextDueDate.isBefore(cutoff) ||
          (i.nextDueDate.year == cutoff.year &&
              i.nextDueDate.month == cutoff.month &&
              i.nextDueDate.day == cutoff.day);
    }).toList();
    due.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    return due;
  }

  /// The next upcoming subscription
  RecurringTransactionModel? get nextDueItem {
    final active = [...activeItems];
    if (active.isEmpty) return null;
    active.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    return active.first;
  }

  @override
  List<Object?> get props => [
        items,
        ...items.map((i) => '${i.rId}_${i.isActive}_${i.nextDueDate.millisecondsSinceEpoch}'),
      ];
}

class RecurringError extends RecurringState {
  RecurringError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
