import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/security/lock_gate.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/core/theme/theme.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/seed/default_accounts.dart';
import 'package:finora/data/seed/default_categories.dart';
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';
import 'package:finora/features/onboarding/view/onboarding_screen.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';
import 'package:finora/features/shell/view/main_screen.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/view/add_transaction_screen.dart';
import 'package:flutter/foundation.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  static const _channel = MethodChannel('com.finora.app/shortcuts');

  @override
  void initState() {
    super.initState();
    _initShortcuts();
  }

  void _initShortcuts() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onShortcutReceived') {
        final action = call.arguments as String?;
        if (action != null) {
          _handleShortcut(action);
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final initialAction =
            await _channel.invokeMethod<String>('getInitialShortcut');
        if (initialAction != null) {
          _handleShortcut(initialAction);
        }
      } catch (_) {}
    });
  }

  void _handleShortcut(String action) {
    TransactionType? type;
    if (action == 'add_expense') {
      type = TransactionType.expense;
    } else if (action == 'add_income') {
      type = TransactionType.income;
    }

    if (type != null) {
      appNavigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => AddTransactionScreen(initialType: type),
        ),
      );
    }
  }

  Future<void> _resetAllAppData(BuildContext context) async {
    final transactionBloc = context.read<TransactionBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final budgetBloc = context.read<BudgetBloc>();
    final recurringBloc = context.read<RecurringBloc>();
    final debtBloc = context.read<DebtBloc>();
    final accountBloc = context.read<AccountBloc>();
    final goalBloc = context.read<GoalBloc>();
    final settingsBloc = context.read<SettingsBloc>();

    await ReceiptStorage().clearAll();
    await transactionBloc.repository.clearAll();
    await categoryBloc.repository.clearAll();
    await budgetBloc.repository.clearAll();
    await recurringBloc.repository.clearAll();
    await debtBloc.repository.clearAll();
    await accountBloc.repository.clearAll();
    await goalBloc.repository.clearAll();
    await settingsBloc.repository.resetToDefaults();
    await DefaultCategoriesSeeder.seedIfEmpty(
      categoryRepository: categoryBloc.repository,
    );
    await DefaultAccountsSeeder.seedIfEmpty(
      accountRepository: accountBloc.repository,
    );

    transactionBloc.add(LoadTransaction());
    categoryBloc.add(LoadCategories());
    budgetBloc.add(LoadBudgets());
    recurringBloc.add(LoadRecurring());
    debtBloc.add(LoadDebts());
    accountBloc.add(LoadAccounts());
    goalBloc.add(LoadGoals());
    settingsBloc.add(LoadSettings());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, txState) {
        if (txState is TransactionLoaded) {
          context.read<AccountBloc>().add(LoadAccounts());
        }
      },
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final settings = state is SettingsLoaded ? state.settings : null;
          final themeMode = settings?.themeMode ?? ThemeMode.system;
          final currencySymbol = settings?.currencySymbol ?? '₹';
          final showOnboarding =
              settings != null && !settings.onboardingCompleted;

          return MaterialApp(
            navigatorKey: appNavigatorKey,
            debugShowCheckedModeBanner: kDebugMode,
            title: AppBranding.displayName,
            themeMode: themeMode,
            theme: MAppTheme.lightTheme,
            darkTheme: MAppTheme.darkTheme,
            builder: (context, child) {
              return CurrencyScope(
                symbol: currencySymbol,
                child: LockGate(
                  onResetAllData: () => _resetAllAppData(context),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: showOnboarding ? const OnboardingScreen() : const MainScreen(),
          );
        },
      ),
    );
  }
}
