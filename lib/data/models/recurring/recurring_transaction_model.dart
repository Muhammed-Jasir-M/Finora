import 'package:hive/hive.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';

part 'recurring_transaction_model.g.dart';

@HiveType(typeId: 4)
class RecurringTransactionModel extends HiveObject {
  @HiveField(0)
  final String rId;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  TransactionType type;

  @HiveField(4)
  CategoryModel category;

  @HiveField(5)
  RecurrenceFrequency frequency;

  @HiveField(6)
  DateTime startDate;

  @HiveField(7)
  DateTime nextDueDate;

  @HiveField(8)
  DateTime? lastLoggedDate;

  @HiveField(9)
  bool autoLog;

  @HiveField(10)
  bool isActive;

  @HiveField(11)
  String note;

  RecurringTransactionModel({
    required this.rId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.frequency,
    required this.startDate,
    required this.nextDueDate,
    this.lastLoggedDate,
    this.autoLog = false,
    this.isActive = true,
    this.note = '',
  });

  /// Monthly equivalent amount for total commitments
  double get monthlyEquivalent {
    return switch (frequency) {
      RecurrenceFrequency.daily => amount * 30.42,
      RecurrenceFrequency.weekly => amount * 4.33,
      RecurrenceFrequency.monthly => amount * 1.0,
      RecurrenceFrequency.yearly => amount / 12.0,
    };
  }

  RecurringTransactionModel copyWith({
    String? rId,
    String? title,
    double? amount,
    TransactionType? type,
    CategoryModel? category,
    RecurrenceFrequency? frequency,
    DateTime? startDate,
    DateTime? nextDueDate,
    DateTime? lastLoggedDate,
    bool? autoLog,
    bool? isActive,
    String? note,
  }) {
    return RecurringTransactionModel(
      rId: rId ?? this.rId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      lastLoggedDate: lastLoggedDate ?? this.lastLoggedDate,
      autoLog: autoLog ?? this.autoLog,
      isActive: isActive ?? this.isActive,
      note: note ?? this.note,
    );
  }
}
