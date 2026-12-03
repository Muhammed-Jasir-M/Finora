import 'package:hive/hive.dart';

part 'goal_contribution_model.g.dart';

@HiveType(typeId: 11)
class GoalContributionModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String note;

  @HiveField(4)
  final String? accountId;

  @HiveField(5)
  final String? transactionId;

  GoalContributionModel({
    required this.id,
    required this.amount,
    required this.date,
    this.note = '',
    this.accountId,
    this.transactionId,
  });

  GoalContributionModel copyWith({
    String? id,
    double? amount,
    DateTime? date,
    String? note,
    String? accountId,
    String? transactionId,
  }) {
    return GoalContributionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      accountId: accountId ?? this.accountId,
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
