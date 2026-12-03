import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:finora/data/models/account/account_type.dart';

class AccountGoalIcons {
  AccountGoalIcons._();

  static const List<IconData> accountIcons = [
    Icons.payments_rounded,
    Icons.account_balance_rounded,
    Icons.qr_code_2_rounded,
    Icons.credit_card_rounded,
    Icons.account_balance_wallet_rounded,
    Icons.savings_rounded,
  ];

  static IconData accountIcon(int index, [AccountType? fallbackType]) {
    if (index >= 0 && index < accountIcons.length) {
      return accountIcons[index];
    }
    return switch (fallbackType) {
      AccountType.cash => Icons.payments_rounded,
      AccountType.bank => Icons.account_balance_rounded,
      AccountType.upi => Icons.qr_code_2_rounded,
      AccountType.creditCard => Icons.credit_card_rounded,
      null => Icons.account_balance_wallet_rounded,
    };
  }

  static const List<IconData> goalIcons = [
    Icons.shield_rounded,
    Icons.smartphone_rounded,
    Icons.flight_takeoff_rounded,
    Icons.directions_car_rounded,
    Icons.home_rounded,
    Icons.school_rounded,
    CupertinoIcons.heart_fill,
    Icons.laptop_mac_rounded,
    Icons.flag_rounded,
  ];

  static IconData goalIcon(int index) {
    if (index >= 0 && index < goalIcons.length) {
      return goalIcons[index];
    }
    return Icons.flag_rounded;
  }
}
