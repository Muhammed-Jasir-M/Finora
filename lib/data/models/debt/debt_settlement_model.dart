import 'package:hive/hive.dart';

part 'debt_settlement_model.g.dart';

@HiveType(typeId: 7)
class DebtSettlementModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String note;

  @HiveField(4)
  final String? transactionId;

  DebtSettlementModel({
    required this.id,
    required this.amount,
    required this.date,
    this.note = '',
    this.transactionId,
  });

  DebtSettlementModel copyWith({
    String? id,
    double? amount,
    DateTime? date,
    String? note,
    String? transactionId,
  }) {
    return DebtSettlementModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
