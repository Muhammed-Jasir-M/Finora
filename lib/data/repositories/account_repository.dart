import 'package:finora/data/datasources/account_local_datasource.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';

typedef AccountMonthlyStatement = ({
  double openingBalance,
  double inflow,
  double outflow,
  double closingBalance,
});

class AccountRepository {
  AccountRepository({required AccountLocalDatasource datasource})
      : _datasource = datasource;

  final AccountLocalDatasource _datasource;

  List<AccountModel> getAll() => _datasource.getAll();

  AccountModel? getById(String id) => _datasource.getById(id);

  Future<void> add(AccountModel model) async {
    await _datasource.add(model);
  }

  Future<void> update(AccountModel model) async {
    await _datasource.update(model);
  }

  Future<void> delete(String id) async {
    await _datasource.delete(id);
  }

  Future<void> clearAll() async {
    await _datasource.clearAll();
  }

  AccountModel? getDefaultAccount([List<AccountModel>? accounts]) {
    final list = accounts ?? _datasource.getAll();
    if (list.isEmpty) return null;
    for (final account in list) {
      if (account.isDefault) return account;
    }
    return list.first;
  }

  Future<void> setDefault(String id) async {
    final accounts = _datasource.getAll();
    for (final account in accounts) {
      final shouldBeDefault = account.id == id;
      if (account.isDefault != shouldBeDefault) {
        await _datasource.update(account.copyWith(isDefault: shouldBeDefault));
      }
    }
  }

  String? resolveAccountId(
    TransactionModel tx, {
    String? defaultAccountId,
  }) {
    return tx.accountId ?? defaultAccountId;
  }

  double calculateBalance(
    AccountModel account,
    List<TransactionModel> transactions, {
    String? defaultAccountId,
  }) {
    final resolvedDefaultId =
        defaultAccountId ?? getDefaultAccount()?.id;
    double balance = account.initialBalance;

    for (final tx in transactions) {
      final fromId = tx.accountId ?? resolvedDefaultId;
      switch (tx.type) {
        case TransactionType.income:
          if (fromId == account.id) balance += tx.amount;
        case TransactionType.expense:
          if (fromId == account.id) balance -= tx.amount;
        case TransactionType.transfer:
          if (fromId == account.id) balance -= tx.amount;
          if (tx.toAccountId == account.id) balance += tx.amount;
      }
    }
    return balance;
  }

  Map<String, double> calculateAllBalances(
    List<AccountModel> accounts,
    List<TransactionModel> transactions,
  ) {
    final defaultId = getDefaultAccount(accounts)?.id;
    final balances = <String, double>{
      for (final account in accounts) account.id: account.initialBalance,
    };

    for (final tx in transactions) {
      final fromId = tx.accountId ?? defaultId;
      switch (tx.type) {
        case TransactionType.income:
          if (fromId != null && balances.containsKey(fromId)) {
            balances[fromId] = balances[fromId]! + tx.amount;
          }
        case TransactionType.expense:
          if (fromId != null && balances.containsKey(fromId)) {
            balances[fromId] = balances[fromId]! - tx.amount;
          }
        case TransactionType.transfer:
          if (fromId != null && balances.containsKey(fromId)) {
            balances[fromId] = balances[fromId]! - tx.amount;
          }
          final toId = tx.toAccountId;
          if (toId != null && balances.containsKey(toId)) {
            balances[toId] = balances[toId]! + tx.amount;
          }
      }
    }
    return balances;
  }

  AccountMonthlyStatement calculateMonthlyStatement(
    AccountModel account,
    List<TransactionModel> transactions,
    DateTime month, {
    String? defaultAccountId,
  }) {
    final resolvedDefaultId = defaultAccountId ?? getDefaultAccount()?.id;
    return computeMonthlyStatement(
      account: account,
      transactions: transactions,
      month: month,
      defaultAccountId: resolvedDefaultId,
    );
  }

  static AccountMonthlyStatement computeMonthlyStatement({
    required AccountModel account,
    required List<TransactionModel> transactions,
    required DateTime month,
    String? defaultAccountId,
  }) {
    final monthStart = DateTime(month.year, month.month, 1);
    final nextMonthStart = DateTime(month.year, month.month + 1, 1);

    double openingBalance = account.initialBalance;
    double inflow = 0;
    double outflow = 0;

    for (final tx in transactions) {
      final fromId = tx.accountId ?? defaultAccountId;
      double delta = 0;

      switch (tx.type) {
        case TransactionType.income:
          if (fromId == account.id) delta += tx.amount;
        case TransactionType.expense:
          if (fromId == account.id) delta -= tx.amount;
        case TransactionType.transfer:
          if (fromId == account.id) delta -= tx.amount;
          if (tx.toAccountId == account.id) delta += tx.amount;
      }

      if (delta == 0) continue;

      if (tx.dateTime.isBefore(monthStart)) {
        openingBalance += delta;
      } else if (tx.dateTime.isBefore(nextMonthStart)) {
        if (delta > 0) {
          inflow += delta;
        } else {
          outflow += -delta;
        }
      }
    }

    return (
      openingBalance: openingBalance,
      inflow: inflow,
      outflow: outflow,
      closingBalance: openingBalance + inflow - outflow,
    );
  }
}
