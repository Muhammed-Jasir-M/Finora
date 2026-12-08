import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:finora/data/datasources/account_local_datasource.dart';
import 'package:finora/data/datasources/goal_local_datasource.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/account/account_type.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/account_repository.dart';
import 'package:finora/data/repositories/goal_repository.dart';
import 'package:finora/features/stats/utils/stats_helpers.dart';
import 'package:finora/features/stats/widgets/stats_insights_card.dart';

void main() {
  late Directory tempDir;
  late Box<AccountModel> accountBox;
  late Box<SavingsGoalModel> goalBox;
  late AccountRepository accountRepository;
  late GoalRepository goalRepository;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('finora_acc_goal_test');
    Hive.init(tempDir.path);
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(AccountTypeAdapter());
    Hive.registerAdapter(AccountModelAdapter());
    Hive.registerAdapter(GoalContributionModelAdapter());
    Hive.registerAdapter(SavingsGoalModelAdapter());
    accountBox = await Hive.openBox<AccountModel>('accounts_test');
    goalBox = await Hive.openBox<SavingsGoalModel>('goals_test');
    accountRepository = AccountRepository(
      datasource: AccountLocalDatasource(box: accountBox),
    );
    goalRepository = GoalRepository(
      datasource: GoalLocalDatasource(box: goalBox),
    );
  });

  tearDown(() async {
    await accountBox.clear();
    await goalBox.clear();
  });

  tearDownAll(() async {
    await accountBox.close();
    await goalBox.close();
    await tempDir.delete(recursive: true);
  });

  test('AccountRepository calculates per-account balances and transfers', () async {
    final cash = AccountModel(
      id: 'cash',
      name: 'Cash',
      type: AccountType.cash,
      initialBalance: 1000,
      color: 0xFF10B981,
      iconIndex: 0,
      isDefault: true,
    );
    final bank = AccountModel(
      id: 'bank',
      name: 'Bank',
      type: AccountType.bank,
      initialBalance: 5000,
      color: 0xFF00B2E7,
      iconIndex: 1,
      isDefault: false,
    );
    await accountRepository.add(cash);
    await accountRepository.add(bank);

    final cat = CategoryModel(
      cId: 'c1',
      title: 'General',
      iconIndex: 0,
      color: 0xFF00B2E7,
      type: TransactionType.expense,
    );
    final now = DateTime.now();
    final txs = [
      // Legacy tx with null accountId -> attributed to default (cash)
      TransactionModel(
        tId: 't1',
        category: cat,
        type: TransactionType.expense,
        amount: 200,
        dateTime: now,
        note: 'Legacy lunch',
      ),
      // Income into bank
      TransactionModel(
        tId: 't2',
        category: cat,
        type: TransactionType.income,
        amount: 2000,
        dateTime: now,
        note: 'Salary',
        accountId: 'bank',
      ),
      // Transfer from bank to cash
      TransactionModel(
        tId: 't3',
        category: cat,
        type: TransactionType.transfer,
        amount: 500,
        dateTime: now,
        note: 'ATM',
        accountId: 'bank',
        toAccountId: 'cash',
      ),
    ];

    final balances = accountRepository.calculateAllBalances([cash, bank], txs);
    expect(balances['cash'], 1300); // 1000 - 200 + 500
    expect(balances['bank'], 6500); // 5000 + 2000 - 500

    // StatsHelpers excludes transfers from income/expense trend
    final trend = StatsHelpers.groupByMonth(txs);
    expect(trend.length, 1);
    expect(trend.first.income, 2000);
    expect(trend.first.expense, 200);
  });

  test('GoalRepository tracks deposits and milestone crossings', () async {
    final goal = SavingsGoalModel(
      id: 'g1',
      title: 'Emergency Fund',
      targetAmount: 1000,
      iconIndex: 0,
      color: 0xFF10B981,
      createdAt: DateTime.now(),
    );
    await goalRepository.add(goal);

    final m25 = await goalRepository.addContribution(
      'g1',
      GoalContributionModel(id: 'c1', amount: 300, date: DateTime.now()),
    );
    expect(m25, 25);

    final m50 = await goalRepository.addContribution(
      'g1',
      GoalContributionModel(id: 'c2', amount: 250, date: DateTime.now()),
    );
    expect(m50, 50);

    final m100 = await goalRepository.addContribution(
      'g1',
      GoalContributionModel(id: 'c3', amount: 450, date: DateTime.now()),
    );
    expect(m100, 100);

    final updated = goalRepository.getById('g1')!;
    expect(updated.savedAmount, 1000);
    expect(updated.remainingAmount, 0);
    expect(updated.isCompleted, isTrue);

    // Editing a deposit recalculates savedAmount & isCompleted
    await goalRepository.updateContribution(
      'g1',
      GoalContributionModel(id: 'c3', amount: 200, date: DateTime.now()),
    );
    final afterEdit = goalRepository.getById('g1')!;
    expect(afterEdit.savedAmount, 750);
    expect(afterEdit.remainingAmount, 250);
    expect(afterEdit.isCompleted, isFalse);
  });

  test('StatsInsightsCard computes category comparison and top 3 categories', () {
    final food = CategoryModel(
      cId: 'c_food',
      title: 'Food',
      iconIndex: 0,
      color: 0xFF00B2E7,
      type: TransactionType.expense,
    );
    final travel = CategoryModel(
      cId: 'c_travel',
      title: 'Travel',
      iconIndex: 1,
      color: 0xFF10B981,
      type: TransactionType.expense,
    );
    final now = DateTime.now();
    final prev = [
      TransactionModel(
        tId: 'p1',
        category: food,
        type: TransactionType.expense,
        amount: 1000,
        dateTime: now.subtract(const Duration(days: 32)),
        note: '',
      ),
    ];
    final curr = [
      TransactionModel(
        tId: 'c1',
        category: food,
        type: TransactionType.expense,
        amount: 820,
        dateTime: now,
        note: '',
      ),
      TransactionModel(
        tId: 'c2',
        category: travel,
        type: TransactionType.expense,
        amount: 500,
        dateTime: now,
        note: '',
      ),
    ];

    final insights = StatsInsightsCard.computeInsights(
      expenseTransactions: curr,
      previousExpenseTransactions: prev,
      previousPeriodLabel: 'last month',
    );
    expect(
      insights.categoryComparisonText,
      'You spent 18% less on Food than last month.',
    );
    expect(insights.isCategoryPositive, isTrue);
    expect(insights.topCategories.length, 2);
    expect(insights.topCategories.first.title, 'Food');
  });

  test('AccountRepository.computeMonthlyStatement computes opening, inflow, outflow, and closing', () {
    final bank = AccountModel(
      id: 'bank',
      name: 'Bank',
      type: AccountType.bank,
      initialBalance: 1000,
      color: 0xFF00B2E7,
      iconIndex: 1,
      isDefault: false,
    );
    final cat = CategoryModel(
      cId: 'c1',
      title: 'General',
      iconIndex: 0,
      color: 0xFF00B2E7,
      type: TransactionType.expense,
    );

    final txs = [
      // October: +500 income, -100 expense -> opening for Nov = 1000 + 400 = 1400
      TransactionModel(
        tId: 't_oct_1',
        category: cat,
        type: TransactionType.income,
        amount: 500,
        dateTime: DateTime(2026, 10, 5),
        note: 'Oct income',
        accountId: 'bank',
      ),
      TransactionModel(
        tId: 't_oct_2',
        category: cat,
        type: TransactionType.expense,
        amount: 100,
        dateTime: DateTime(2026, 10, 20),
        note: 'Oct expense',
        accountId: 'bank',
      ),
      // November: +2000 salary, +300 transfer in, -600 expense -> inflow 2300, outflow 600, closing 3100
      TransactionModel(
        tId: 't_nov_1',
        category: cat,
        type: TransactionType.income,
        amount: 2000,
        dateTime: DateTime(2026, 11, 2),
        note: 'Nov salary',
        accountId: 'bank',
      ),
      TransactionModel(
        tId: 't_nov_2',
        category: cat,
        type: TransactionType.transfer,
        amount: 300,
        dateTime: DateTime(2026, 11, 10),
        note: 'Transfer in',
        accountId: 'cash',
        toAccountId: 'bank',
      ),
      TransactionModel(
        tId: 't_nov_3',
        category: cat,
        type: TransactionType.expense,
        amount: 600,
        dateTime: DateTime(2026, 11, 18),
        note: 'Nov rent',
        accountId: 'bank',
      ),
      // December (after Nov): should not affect Nov closing
      TransactionModel(
        tId: 't_dec_1',
        category: cat,
        type: TransactionType.expense,
        amount: 250,
        dateTime: DateTime(2026, 12, 1),
        note: 'Dec expense',
        accountId: 'bank',
      ),
    ];

    final nov = AccountRepository.computeMonthlyStatement(
      account: bank,
      transactions: txs,
      month: DateTime(2026, 11),
      defaultAccountId: 'cash',
    );
    expect(nov.openingBalance, 1400);
    expect(nov.inflow, 2300);
    expect(nov.outflow, 600);
    expect(nov.closingBalance, 3100);

    final dec = AccountRepository.computeMonthlyStatement(
      account: bank,
      transactions: txs,
      month: DateTime(2026, 12),
      defaultAccountId: 'cash',
    );
    expect(dec.openingBalance, 3100);
    expect(dec.inflow, 0);
    expect(dec.outflow, 250);
    expect(dec.closingBalance, 2850);
  });
}
