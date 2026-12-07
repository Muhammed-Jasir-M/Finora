import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:finora/core/backup/backup_service.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/data/datasources/account_local_datasource.dart';
import 'package:finora/data/datasources/budget_local_datasource.dart';
import 'package:finora/data/datasources/category_local_datasource.dart';
import 'package:finora/data/datasources/debt_local_datasource.dart';
import 'package:finora/data/datasources/goal_local_datasource.dart';
import 'package:finora/data/datasources/recurring_local_datasource.dart';
import 'package:finora/data/datasources/settings_local_datasource.dart';
import 'package:finora/data/datasources/transaction_local_datasource.dart';
import 'package:finora/data/models/account/account_model.dart';
import 'package:finora/data/models/account/account_type.dart';
import 'package:finora/data/models/budget/budget_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/goal/goal_contribution_model.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/account_repository.dart';
import 'package:finora/data/repositories/budget_repository.dart';
import 'package:finora/data/repositories/category_repository.dart';
import 'package:finora/data/repositories/debt_repository.dart';
import 'package:finora/data/repositories/goal_repository.dart';
import 'package:finora/data/repositories/recurring_repository.dart';
import 'package:finora/data/repositories/settings_repository.dart';
import 'package:finora/data/repositories/transaction_repository.dart';

class _FakeReceiptStorage extends ReceiptStorage {
  @override
  Future<void> clearAll() async {}

  @override
  File? fileAt(String? path) => null;

  @override
  Future<String?> saveFromBytes(
    String transactionId,
    List<int> bytes, {
    String extension = '.jpg',
  }) async =>
      null;

  @override
  Future<void> deleteForTransaction(String transactionId) async {}
}

void main() {
  late Directory tempDir;
  late Box<TransactionModel> txBox;
  late Box<CategoryModel> catBox;
  late Box<BudgetModel> budgetBox;
  late Box<DebtModel> debtBox;
  late Box<RecurringTransactionModel> recBox;
  late Box<AccountModel> accBox;
  late Box<SavingsGoalModel> goalBox;
  late Box settingsBox;
  late BackupService backupService;
  late AccountRepository accountRepository;
  late TransactionRepository transactionRepository;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('finora_backup_test');
    Hive.init(tempDir.path);
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(RecurringTransactionModelAdapter());
    Hive.registerAdapter(RecurrenceFrequencyAdapter());
    Hive.registerAdapter(DebtTypeAdapter());
    Hive.registerAdapter(DebtSettlementModelAdapter());
    Hive.registerAdapter(DebtModelAdapter());
    Hive.registerAdapter(AccountTypeAdapter());
    Hive.registerAdapter(AccountModelAdapter());
    Hive.registerAdapter(GoalContributionModelAdapter());
    Hive.registerAdapter(SavingsGoalModelAdapter());

    txBox = await Hive.openBox<TransactionModel>('b_tx');
    catBox = await Hive.openBox<CategoryModel>('b_cat');
    budgetBox = await Hive.openBox<BudgetModel>('b_budget');
    debtBox = await Hive.openBox<DebtModel>('b_debt');
    recBox = await Hive.openBox<RecurringTransactionModel>('b_rec');
    accBox = await Hive.openBox<AccountModel>('b_acc');
    goalBox = await Hive.openBox<SavingsGoalModel>('b_goal');
    settingsBox = await Hive.openBox('b_settings');

    transactionRepository = TransactionRepository(
      datasource: TransactionLocalDatasource(box: txBox),
    );
    accountRepository = AccountRepository(
      datasource: AccountLocalDatasource(box: accBox),
    );
    backupService = BackupService(
      transactionRepository: transactionRepository,
      categoryRepository: CategoryRepository(
        datasource: CategoryLocalDatasource(box: catBox),
      ),
      budgetRepository: BudgetRepository(
        datasource: BudgetLocalDatasource(box: budgetBox),
      ),
      settingsRepository: SettingsRepository(
        datasource: SettingsLocalDatasource(box: settingsBox),
      ),
      debtRepository: DebtRepository(
        datasource: DebtLocalDatasource(box: debtBox),
      ),
      recurringRepository: RecurringRepository(
        datasource: RecurringLocalDatasource(box: recBox),
        transactionRepository: transactionRepository,
      ),
      accountRepository: accountRepository,
      goalRepository: GoalRepository(
        datasource: GoalLocalDatasource(box: goalBox),
      ),
      receiptStorage: _FakeReceiptStorage(),
    );
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('BackupService preserves existing data when restore fails validation',
      () async {
    await accountRepository.add(
      AccountModel(
        id: 'acc_keep',
        name: 'SBI',
        type: AccountType.bank,
        initialBalance: 2500,
        color: 0xFF00B2E7,
        iconIndex: 1,
        isDefault: true,
      ),
    );

    final badFile = File('${tempDir.path}/bad_backup.json');
    await badFile.writeAsString(jsonEncode({'version': 4, 'settings': {}}));

    await expectLater(
      backupService.restoreFromFile(badFile.path),
      throwsA(isA<BackupException>()),
    );

    expect(accountRepository.getAll().length, 1);
    expect(accountRepository.getAll().first.name, 'SBI');
  });

  test('BackupService restores valid v4 JSON backup accurately', () async {
    final validFile = File('${tempDir.path}/valid_v4.json');
    await validFile.writeAsString(
      jsonEncode({
        'version': 4,
        'settings': {
          'themeMode': 'dark',
          'userName': 'Jasir',
          'currencySymbol': '₹',
          'lockEnabled': false,
          'useBiometric': false,
          'onboardingCompleted': true,
          'autoLockTimeoutSeconds': 0,
        },
        'categories': [],
        'budgets': [],
        'transactions': [],
        'debts': [],
        'recurring': [],
        'accounts': [
          {
            'id': 'acc_restored',
            'name': 'Federal Bank',
            'type': 'bank',
            'initialBalance': 9000,
            'color': 0xFF00B2E7,
            'iconIndex': 1,
            'isDefault': true,
          },
        ],
        'goals': [],
      }),
    );

    await backupService.restoreFromFile(validFile.path);
    final accounts = accountRepository.getAll();
    expect(accounts.length, 1);
    expect(accounts.first.name, 'Federal Bank');
    expect(accounts.first.initialBalance, 9000);
  });
}
