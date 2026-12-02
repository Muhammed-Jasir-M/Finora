import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/security/lock_gate.dart';
import 'package:finora/core/theme/theme.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/features/onboarding/view/onboarding_screen.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';
import 'package:finora/features/shell/view/main_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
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
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: showOnboarding ? const OnboardingScreen() : const MainScreen(),
        );
      },
    );
  }
}
