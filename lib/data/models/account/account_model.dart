import 'package:hive/hive.dart';
import 'package:finora/data/models/account/account_type.dart';

part 'account_model.g.dart';

@HiveType(typeId: 10)
class AccountModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  AccountType type;

  @HiveField(3)
  double initialBalance;

  @HiveField(4)
  int color;

  @HiveField(5)
  int iconIndex;

  @HiveField(6)
  bool isDefault;

  @HiveField(7)
  double? creditLimit;

  AccountModel({
    required this.id,
    required this.name,
    required this.type,
    this.initialBalance = 0.0,
    required this.color,
    required this.iconIndex,
    this.isDefault = false,
    this.creditLimit,
  });

  AccountModel copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? initialBalance,
    int? color,
    int? iconIndex,
    bool? isDefault,
    double? creditLimit,
    bool clearCreditLimit = false,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      color: color ?? this.color,
      iconIndex: iconIndex ?? this.iconIndex,
      isDefault: isDefault ?? this.isDefault,
      creditLimit:
          clearCreditLimit ? null : (creditLimit ?? this.creditLimit),
    );
  }
}
