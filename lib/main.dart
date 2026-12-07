import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/app.dart';
import 'package:finora/core/bloc/simple_bloc_observer.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/storage/hive_box_helper.dart';
import 'package:finora/core/theme/theme.dart';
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
import 'package:finora/data/seed/default_accounts.dart';
import 'package:finora/data/seed/default_categories.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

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

  await _bootstrapApp();
}

Future<void> _bootstrapApp() async {
  try {
    final transactionBox = await openBoxSafely<TransactionModel>('transactions');
    final categoryBox = await openBoxSafely<CategoryModel>('categories');
    final budgetBox = await openBoxSafely<BudgetModel>('budgets');
    final recurringBox =
        await openBoxSafely<RecurringTransactionModel>('recurring');
    final debtBox = await openBoxSafely<DebtModel>('debts');
    final accountBox = await openBoxSafely<AccountModel>('accounts');
    final goalBox = await openBoxSafely<SavingsGoalModel>('goals');
    final settingsBox = await openUntypedBoxSafely('app_settings');

    final transactionRepository = TransactionRepository(
      datasource: TransactionLocalDatasource(box: transactionBox),
    );
    final categoryRepository = CategoryRepository(
      datasource: CategoryLocalDatasource(box: categoryBox),
    );
    final budgetRepository = BudgetRepository(
      datasource: BudgetLocalDatasource(box: budgetBox),
    );
    final recurringRepository = RecurringRepository(
      datasource: RecurringLocalDatasource(box: recurringBox),
      transactionRepository: transactionRepository,
    );
    final debtRepository = DebtRepository(
      datasource: DebtLocalDatasource(box: debtBox),
    );
    final accountRepository = AccountRepository(
      datasource: AccountLocalDatasource(box: accountBox),
    );
    final goalRepository = GoalRepository(
      datasource: GoalLocalDatasource(box: goalBox),
    );
    final settingsRepository = SettingsRepository(
      datasource: SettingsLocalDatasource(box: settingsBox),
    );
    final initialSettings = settingsRepository.getSettingsSync();

    unawaited(
      GoogleFonts.pendingFonts([
        GoogleFonts.poppins(),
        GoogleFonts.lato(),
      ]).catchError((Object e) {
        debugPrint('Failed to pre-cache Google Fonts: $e');
        return <void>[];
      }),
    );

    await DefaultCategoriesSeeder.seedIfEmpty(
      categoryRepository: categoryRepository,
    );
    await DefaultAccountsSeeder.seedIfEmpty(
      accountRepository: accountRepository,
    );

    Bloc.observer = SimpleBlocObserver();

    runApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                TransactionBloc(repository: transactionRepository),
          ),
          BlocProvider(
            create: (context) => CategoryBloc(
              repository: categoryRepository,
              transactionRepository: transactionRepository,
              budgetRepository: budgetRepository,
            ),
          ),
          BlocProvider(
            create: (context) => BudgetBloc(repository: budgetRepository),
          ),
          BlocProvider(
            create: (context) =>
                RecurringBloc(repository: recurringRepository)
                  ..add(LoadRecurring())
                  ..add(ProcessDueRecurring()),
          ),
          BlocProvider(
            create: (context) => DebtBloc(
              repository: debtRepository,
              transactionRepository: transactionRepository,
              categoryRepository: categoryRepository,
            ),
          ),
          BlocProvider(
            create: (context) => AccountBloc(
              repository: accountRepository,
              transactionRepository: transactionRepository,
            ),
          ),
          BlocProvider(
            create: (context) => GoalBloc(repository: goalRepository),
          ),
          BlocProvider(
            create: (context) => SettingsBloc(
              repository: settingsRepository,
              initialSettings: initialSettings,
            ),
          ),
        ],
        child: const MyApp(),
      ),
    );
  } on HiveBoxOpenException catch (error) {
    runApp(_StorageRecoveryApp(error: error, onRetry: _bootstrapApp));
  }
}

class _StorageRecoveryApp extends StatelessWidget {
  const _StorageRecoveryApp({
    required this.error,
    required this.onRetry,
  });

  final HiveBoxOpenException error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: MAppTheme.lightTheme,
      darkTheme: MAppTheme.darkTheme,
      home: _StorageRecoveryScreen(error: error, onRetry: onRetry),
    );
  }
}

class _StorageRecoveryScreen extends StatefulWidget {
  const _StorageRecoveryScreen({
    required this.error,
    required this.onRetry,
  });

  final HiveBoxOpenException error;
  final Future<void> Function() onRetry;

  @override
  State<_StorageRecoveryScreen> createState() => _StorageRecoveryScreenState();
}

class _StorageRecoveryScreenState extends State<_StorageRecoveryScreen> {
  bool _busy = false;

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset corrupted storage?'),
        content: Text(
          'Your original "${widget.error.boxName}" file was copied to quarantine, '
          'but resetting will clear its active data so the app can open.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: MColors.expenseRed),
            child: const Text('Reset Box'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await deleteBoxAfterUserConfirmation(widget.error.boxName);
      await widget.onRetry();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MSizes.lg),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storage_rounded,
                  size: MSizes.iconLg,
                  color: MColors.warningAmber,
                ),
                const SizedBox(height: MSizes.md),
                Text(
                  'Storage Recovery Needed',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: MSizes.sm),
                Text(
                  'Finora could not open "${widget.error.boxName}". '
                  'No data was deleted and a copy was saved to quarantine.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: MSizes.lg),
                ElevatedButton(
                  onPressed: _busy ? null : widget.onRetry,
                  child: const Text('Retry Opening'),
                ),
                const SizedBox(height: MSizes.sm),
                TextButton(
                  onPressed: _busy ? null : _confirmReset,
                  style: TextButton.styleFrom(
                    foregroundColor: MColors.expenseRed,
                  ),
                  child: const Text('Reset This Box'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
