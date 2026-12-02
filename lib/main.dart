import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/app.dart';
import 'package:finora/core/bloc/simple_bloc_observer.dart';
import 'package:finora/core/storage/hive_box_helper.dart';
import 'package:finora/data/datasources/budget_local_datasource.dart';
import 'package:finora/data/datasources/category_local_datasource.dart';
import 'package:finora/data/datasources/debt_local_datasource.dart';
import 'package:finora/data/datasources/recurring_local_datasource.dart';
import 'package:finora/data/datasources/settings_local_datasource.dart';
import 'package:finora/data/datasources/transaction_local_datasource.dart';
import 'package:finora/data/models/budget/budget_model.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_settlement_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/recurring/recurrence_frequency.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/data/repositories/budget_repository.dart';
import 'package:finora/data/repositories/category_repository.dart';
import 'package:finora/data/repositories/debt_repository.dart';
import 'package:finora/data/repositories/recurring_repository.dart';
import 'package:finora/data/repositories/settings_repository.dart';
import 'package:finora/data/repositories/transaction_repository.dart';
import 'package:finora/data/seed/default_categories.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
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

  final transactionBox = await openBoxSafely<TransactionModel>('transactions');
  final categoryBox = await openBoxSafely<CategoryModel>('categories');
  final budgetBox = await openBoxSafely<BudgetModel>('budgets');
  final recurringBox =
      await openBoxSafely<RecurringTransactionModel>('recurring');
  final debtBox = await openBoxSafely<DebtModel>('debts');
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
  final settingsRepository = SettingsRepository(
    datasource: SettingsLocalDatasource(box: settingsBox),
  );
  final initialSettings = settingsRepository.getSettingsSync();

  try {
    await GoogleFonts.pendingFonts([
      GoogleFonts.poppins(),
      GoogleFonts.lato(),
    ]);
  } catch (e) {
    debugPrint('Failed to pre-cache Google Fonts: $e');
  }

  await DefaultCategoriesSeeder.seedIfEmpty(
    categoryRepository: categoryRepository,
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
          create: (context) => RecurringBloc(repository: recurringRepository)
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
          create: (context) => SettingsBloc(
            repository: settingsRepository,
            initialSettings: initialSettings,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
