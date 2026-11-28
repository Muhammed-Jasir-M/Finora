import 'package:finora/data/datasources/recurring_local_datasource.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/transaction_repository.dart';

class RecurringRepository {
  RecurringRepository({
    required RecurringLocalDatasource datasource,
    required TransactionRepository transactionRepository,
  })  : _datasource = datasource,
        _transactionRepository = transactionRepository;

  final RecurringLocalDatasource _datasource;
  final TransactionRepository _transactionRepository;

  List<RecurringTransactionModel> getAll() => _datasource.getAll();

  Future<List<RecurringTransactionModel>> getRecurring() async {
    return _datasource.getAll();
  }

  Future<void> addRecurring(RecurringTransactionModel item) async {
    await _datasource.add(item);
  }

  Future<void> updateRecurring(RecurringTransactionModel item) async {
    await _datasource.update(item);
  }

  Future<void> toggleActive(String rId) async {
    final items = _datasource.getAll();
    final item = items.firstWhere((e) => e.rId == rId);
    item.isActive = !item.isActive;
    await _datasource.update(item);
  }

  Future<void> deleteRecurring(String rId) async {
    await _datasource.delete(rId);
  }

  Future<void> clearAll() async {
    await _datasource.clearAll();
  }

  /// Calculates next due date after [currentDate] based on [frequency]
  DateTime calculateNextDueDate(
    DateTime currentDate,
    RecurrenceFrequency frequency,
  ) {
    return switch (frequency) {
      RecurrenceFrequency.daily => currentDate.add(const Duration(days: 1)),
      RecurrenceFrequency.weekly => currentDate.add(const Duration(days: 7)),
      RecurrenceFrequency.monthly => _addMonth(currentDate),
      RecurrenceFrequency.yearly => DateTime(
          currentDate.year + 1,
          currentDate.month,
          currentDate.day,
          currentDate.hour,
          currentDate.minute,
        ),
    };
  }

  DateTime _addMonth(DateTime date) {
    final nextMonth = date.month == 12 ? 1 : date.month + 1;
    final nextYear = date.month == 12 ? date.year + 1 : date.year;
    final daysInNextMonth = DateTime(nextYear, nextMonth + 1, 0).day;
    final day = date.day > daysInNextMonth ? daysInNextMonth : date.day;
    return DateTime(nextYear, nextMonth, day, date.hour, date.minute);
  }

  /// Processes active recurring items that are due (nextDueDate <= now).
  /// Logs a TransactionModel for each and advances nextDueDate.
  Future<List<TransactionModel>> processDueItems() async {
    final now = DateTime.now();
    final items = _datasource.getAll();
    final generatedTransactions = <TransactionModel>[];

    for (final item in items) {
      if (!item.isActive || !item.autoLog) continue;

      // Check if due
      while (item.nextDueDate.isBefore(now) ||
          (item.nextDueDate.year == now.year &&
              item.nextDueDate.month == now.month &&
              item.nextDueDate.day == now.day)) {
        // Prevent multi-logging on the exact same date
        if (item.lastLoggedDate != null &&
            item.lastLoggedDate!.year == item.nextDueDate.year &&
            item.lastLoggedDate!.month == item.nextDueDate.month &&
            item.lastLoggedDate!.day == item.nextDueDate.day) {
          item.nextDueDate =
              calculateNextDueDate(item.nextDueDate, item.frequency);
          await _datasource.update(item);
          continue;
        }

        final transaction = TransactionModel(
          tId: 'rec_${item.rId}_${item.nextDueDate.millisecondsSinceEpoch}',
          amount: item.amount,
          category: item.category,
          dateTime: item.nextDueDate,
          type: item.type,
          note: item.note.isNotEmpty
              ? '${item.title} (${item.note})'
              : item.title,
        );

        await _transactionRepository.add(transaction);
        generatedTransactions.add(transaction);

        item.lastLoggedDate = DateTime.now();
        item.nextDueDate =
            calculateNextDueDate(item.nextDueDate, item.frequency);
        await _datasource.update(item);
      }
    }

    return generatedTransactions;
  }
}
