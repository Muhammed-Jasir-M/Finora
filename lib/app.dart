import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/notifications/notification_service.dart';
import 'package:finora/core/security/lock_gate.dart';
import 'package:finora/core/storage/receipt_storage.dart';
import 'package:finora/core/theme/theme.dart';
import 'package:finora/core/widget/home_widget_bridge.dart';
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
    } else if (action == 'add_transfer') {
      type = TransactionType.transfer;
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

  void _syncWidgetAndReminders(BuildContext context) {
    final txState = context.read<TransactionBloc>().state;
    final accState = context.read<AccountBloc>().state;
    final settingsState = context.read<SettingsBloc>().state;
    if (txState is TransactionLoaded &&
        accState is AccountLoaded &&
        settingsState is SettingsLoaded) {
      HomeWidgetBridge.sync(
        transactions: txState.transactions,
        accounts: accState.accounts,
        balances: accState.balances,
        currencySymbol: settingsState.settings.currencySymbol,
      );
    }

    final recState = context.read<RecurringBloc>().state;
    final debtState = context.read<DebtBloc>().state;
    if (recState is RecurringLoaded && debtState is DebtLoaded) {
      NotificationService.instance.rescheduleAll(
        recurring: recState.items,
        debts: debtState.debts,
        settings: ReminderSettingsStorage.read(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<TransactionBloc, TransactionState>(
          listener: (context, txState) {
            if (txState is TransactionLoaded) {
              context.read<AccountBloc>().add(LoadAccounts());
              _syncWidgetAndReminders(context);
            }
          },
        ),
        BlocListener<AccountBloc, AccountState>(
          listener: (context, accState) {
            if (accState is AccountLoaded) {
              _syncWidgetAndReminders(context);
            }
          },
        ),
        BlocListener<RecurringBloc, RecurringState>(
          listener: (context, recState) {
            if (recState is RecurringLoaded) {
              _syncWidgetAndReminders(context);
            }
          },
        ),
        BlocListener<DebtBloc, DebtState>(
          listener: (context, debtState) {
            if (debtState is DebtLoaded) {
              _syncWidgetAndReminders(context);
            }
          },
        ),
      ],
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
