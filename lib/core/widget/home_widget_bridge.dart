import 'package:flutter/services.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';

class HomeWidgetBridge {
  HomeWidgetBridge._();

  static const _channel = MethodChannel('com.finora.app/widget');

  static Future<void> sync({
    required List<TransactionModel> transactions,
    required List<AccountModel> accounts,
    required Map<String, double> balances,
    required String currencySymbol,
  }) async {
    final now = DateTime.now();
    final todayExpense = transactions
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              MHelperFunctions.isSameDay(t.dateTime, now),
        )
        .fold<double>(0.0, (sum, t) => sum + t.amount);

    final todayText =
        'Today: ${MoneyFormat.amount(todayExpense, currencySymbol, decimals: 0)}';

    final nonZeroAccounts = accounts
        .where((a) => (balances[a.id] ?? 0.0).abs() >= 0.01)
        .toList();

    final accountsSummary = nonZeroAccounts.isEmpty
        ? (accounts.isEmpty ? 'No accounts yet' : 'All account balances are 0')
        : nonZeroAccounts.map((a) {
            final bal = balances[a.id] ?? 0.0;
            final formatted = bal < 0
                ? '-${MoneyFormat.amount(bal.abs(), currencySymbol, decimals: 0)}'
                : MoneyFormat.amount(bal, currencySymbol, decimals: 0);
            return '${a.name}: $formatted';
          }).join('  •  ');

    try {
      await _channel.invokeMethod('updateWidget', {
        'todaySpend': todayText,
        'accountsSummary': accountsSummary,
      });
    } on MissingPluginException {
      // Safe no-op in tests or non-Android environments.
    } on PlatformException {
      // Safe no-op if widget channel is unavailable.
    }
  }
}
