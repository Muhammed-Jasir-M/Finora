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

  /// Generates a deterministic occurrence identifier for a recurring transaction.
  /// Format: rec_{rId}_{yyyyMMdd} based on the scheduled occurrence date.
  static String buildOccurrenceId(String rId, DateTime scheduledDate) {
    final y = scheduledDate.year.toString().padLeft(4, '0');
    final m = scheduledDate.month.toString().padLeft(2, '0');
    final d = scheduledDate.day.toString().padLeft(2, '0');
    return 'rec_${rId}_$y$m$d';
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

  /// Logs an occurrence for a recurring transaction, either manually or automatically.
  ///
  /// [scheduledDate] is the scheduled recurrence date being satisfied.
  /// [paidDate] is the actual date the payment was made (defaults to now).
  ///
  /// Guarantees:
  /// 1. Uses a deterministic occurrence identifier [buildOccurrenceId].
  /// 2. If already logged, returns null and prevents duplicate entries.
  /// 3. Advances [nextDueDate] anchored on [scheduledDate] so that early logging
  ///    preserves the normal monthly/weekly recurrence cadence.
  Future<TransactionModel?> logOccurrence({
    required RecurringTransactionModel item,
    required DateTime scheduledDate,
    DateTime? paidDate,
  }) async {
    final occurrenceId = buildOccurrenceId(item.rId, scheduledDate);

    // Reliable duplicate check against TransactionRepository
    final allTransactions = await _transactionRepository.getAll();
    final alreadyExists = allTransactions.any((t) => t.tId == occurrenceId);
    if (alreadyExists) {
      return null;
    }

    final effectiveDate = paidDate ?? DateTime.now();
    final transaction = TransactionModel(
      tId: occurrenceId,
      amount: item.amount,
      category: item.category,
      dateTime: effectiveDate,
      type: item.type,
      note: item.note.isNotEmpty
          ? '${item.title} (${item.note})'
          : item.title,
    );

    await _transactionRepository.add(transaction);

    // Advance nextDueDate from scheduledDate to maintain the original recurring cadence
    item.lastLoggedDate = effectiveDate;
    item.nextDueDate = calculateNextDueDate(scheduledDate, item.frequency);
    await _datasource.update(item);

    return transaction;
  }

  /// Processes active recurring items that have autoLog == true and are due.
  ///
  /// Handles missed dates with an explicit catch-up policy:
  /// - Processes up to [maxCatchUpOccurrences] per item (default 12) to prevent runaways.
  /// - If an item is older than the catch-up window, its nextDueDate is advanced to
  ///   the earliest current or future occurrence.
  Future<List<TransactionModel>> processDueItems({
    int maxCatchUpOccurrences = 12,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final items = _datasource.getAll();
    final generatedTransactions = <TransactionModel>[];

    for (final item in items) {
      if (!item.isActive || !item.autoLog) continue;

      var occurrencesLogged = 0;

      // Keep logging while nextDueDate is today or in the past
      while (true) {
        final itemDueDateOnly = DateTime(
          item.nextDueDate.year,
          item.nextDueDate.month,
          item.nextDueDate.day,
        );

        if (itemDueDateOnly.isAfter(today)) {
          break;
        }

        if (occurrencesLogged >= maxCatchUpOccurrences) {
          // Catch-up policy limit reached: advance nextDueDate to next future cycle
          while (DateTime(
            item.nextDueDate.year,
            item.nextDueDate.month,
            item.nextDueDate.day,
          ).isBefore(today) ||
              DateTime(
                item.nextDueDate.year,
                item.nextDueDate.month,
                item.nextDueDate.day,
              ).isAtSameMomentAs(today)) {
            item.nextDueDate =
                calculateNextDueDate(item.nextDueDate, item.frequency);
          }
          await _datasource.update(item);
          break;
        }

        final currentScheduledDate = item.nextDueDate;
        final occurrenceId = buildOccurrenceId(item.rId, currentScheduledDate);

        // Check if this occurrence was already logged (e.g. via manual early log)
        final allTransactions = await _transactionRepository.getAll();
        final alreadyLogged = allTransactions.any((t) => t.tId == occurrenceId);

        if (alreadyLogged) {
          // Already logged; just advance nextDueDate
          item.nextDueDate =
              calculateNextDueDate(currentScheduledDate, item.frequency);
          await _datasource.update(item);
          occurrencesLogged++;
          continue;
        }

        final logged = await logOccurrence(
          item: item,
          scheduledDate: currentScheduledDate,
          paidDate: currentScheduledDate,
        );

        if (logged != null) {
          generatedTransactions.add(logged);
        }

        occurrencesLogged++;
      }
    }

    return generatedTransactions;
  }
}
