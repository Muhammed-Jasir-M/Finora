import 'package:hive/hive.dart';

part 'debt_type.g.dart';

@HiveType(typeId: 6)
enum DebtType {
  @HiveField(0)
  lent, // "I Lent" - person owes user (receivable)
  @HiveField(1)
  borrowed; // "I Borrowed" - user owes person (payable)

  String get label => switch (this) {
        DebtType.lent => 'I Lent',
        DebtType.borrowed => 'I Borrowed',
      };

  String get counterPartyRole => switch (this) {
        DebtType.lent => 'Owes you',
        DebtType.borrowed => 'You owe',
      };
}
