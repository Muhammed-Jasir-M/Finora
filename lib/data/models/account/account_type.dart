import 'package:hive/hive.dart';

part 'account_type.g.dart';

@HiveType(typeId: 9)
enum AccountType {
  @HiveField(0)
  cash,

  @HiveField(1)
  bank,

  @HiveField(2)
  upi,

  @HiveField(3)
  creditCard;

  String get label => switch (this) {
        AccountType.cash => 'Cash',
        AccountType.bank => 'Bank',
        AccountType.upi => 'UPI',
        AccountType.creditCard => 'Credit Card',
      };
}
