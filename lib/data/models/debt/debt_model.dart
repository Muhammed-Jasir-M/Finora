import 'package:hive/hive.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';

part 'debt_model.g.dart';

@HiveType(typeId: 8)
class DebtModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String personName;

  @HiveField(2)
  DebtType type;

  @HiveField(3)
  double totalAmount;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  DateTime? dueDate;

  @HiveField(6)
  String note;

  @HiveField(7)
  List<DebtSettlementModel> settlements;

  @HiveField(8)
  bool isSettled;

  @HiveField(9)
  String? transactionId;

  DebtModel({
    required this.id,
    required this.personName,
    required this.type,
    required this.totalAmount,
    required this.date,
    this.dueDate,
    this.note = '',
    List<DebtSettlementModel>? settlements,
    this.isSettled = false,
    this.transactionId,
  }) : settlements = settlements ?? [];

  String get capitalizedPersonName {
    if (personName.trim().isEmpty) return '';
    return personName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .map((part) =>
            '${part[0].toUpperCase()}${part.length > 1 ? part.substring(1).toLowerCase() : ''}')
        .join(' ');
  }

  String get initials {
    final parts = personName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  double get paidAmount =>
      settlements.fold<double>(0.0, (sum, s) => sum + s.amount);

  double get remainingAmount {
    final remaining = totalAmount - paidAmount;
    return remaining > 0 ? remaining : 0.0;
  }

  double get progress {
    if (totalAmount <= 0) return 1.0;
    return (paidAmount / totalAmount).clamp(0.0, 1.0);
  }

  bool get isOverdue {
    if (isSettled || remainingAmount <= 0 || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return today.isAfter(target);
  }

  DebtModel copyWith({
    String? id,
    String? personName,
    DebtType? type,
    double? totalAmount,
    DateTime? date,
    DateTime? dueDate,
    String? note,
    List<DebtSettlementModel>? settlements,
    bool? isSettled,
    String? transactionId,
  }) {
    return DebtModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      type: type ?? this.type,
      totalAmount: totalAmount ?? this.totalAmount,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      settlements: settlements ?? List.from(this.settlements),
      isSettled: isSettled ?? this.isSettled,
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
