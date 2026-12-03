import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 1)
class TransactionModel extends HiveObject {
  @HiveField(0)
  String tId;

  @HiveField(1)
  CategoryModel category;

  @HiveField(2)
  TransactionType type;

  @HiveField(3)
  double amount;

  @HiveField(4)
  DateTime dateTime;

  @HiveField(5)
  String note;

  /// Local file path to an attached photo.
  @HiveField(6)
  String receiptPath;

  /// Account ID for this transaction (or source account for transfers).
  /// Null on legacy records, which attribute to the default account.
  @HiveField(7)
  String? accountId;

  /// Destination account ID when [type] is [TransactionType.transfer].
  @HiveField(8)
  String? toAccountId;

  TransactionModel({
    required this.tId,
    required this.category,
    required this.amount,
    required this.dateTime,
    required this.type,
    this.note = '',
    this.receiptPath = '',
    this.accountId,
    this.toAccountId,
  });

  bool get hasReceipt => receiptPath.isNotEmpty;
  bool get isTransfer => type == TransactionType.transfer;

  TransactionModel copyWith({
    String? tId,
    CategoryModel? category,
    TransactionType? type,
    double? amount,
    DateTime? dateTime,
    String? note,
    String? receiptPath,
    String? accountId,
    String? toAccountId,
  }) {
    return TransactionModel(
      tId: tId ?? this.tId,
      category: category ?? this.category,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
      receiptPath: receiptPath ?? this.receiptPath,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
    );
  }
}
