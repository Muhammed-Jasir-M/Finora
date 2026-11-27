import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/app_branding.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/security/lock_gate.dart';
import 'package:finora/core/theme/theme.dart';
import 'package:finora/features/onboarding/view/onboarding_screen.dart';
import 'package:finora/features/settings/bloc/settings_bloc.dart';
import 'package:finora/features/shell/view/main_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
          debugShowCheckedModeBanner: false,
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
