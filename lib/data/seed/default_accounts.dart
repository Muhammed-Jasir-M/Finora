import 'package:finora/core/constants/category_colors.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/account/account_type.dart';
import 'package:finora/data/repositories/account_repository.dart';

class DefaultAccountsSeeder {
  DefaultAccountsSeeder._();

  static Future<void> seedIfEmpty({
    required AccountRepository accountRepository,
  }) async {
    final existing = accountRepository.getAll();
    if (existing.isNotEmpty) return;

    for (final account in _defaults()) {
      await accountRepository.add(account);
    }
  }

  static List<AccountModel> _defaults() {
    return [
      AccountModel(
        id: 'acc_cash',
        name: 'Cash',
        type: AccountType.cash,
        initialBalance: 0.0,
        color: categoryColorSwatches[4].toARGB32(),
        iconIndex: 0,
        isDefault: true,
      ),
      AccountModel(
        id: 'acc_bank',
        name: 'Bank Account',
        type: AccountType.bank,
        initialBalance: 0.0,
        color: categoryColorSwatches[0].toARGB32(),
        iconIndex: 1,
        isDefault: false,
      ),
      AccountModel(
        id: 'acc_upi',
        name: 'UPI Wallet',
        type: AccountType.upi,
        initialBalance: 0.0,
        color: categoryColorSwatches[3].toARGB32(),
        iconIndex: 2,
        isDefault: false,
      ),
    ];
  }
}
