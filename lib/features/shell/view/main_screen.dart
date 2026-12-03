import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:finora/core/update/app_update_service.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/dashboard/view/home_screen.dart';
import 'package:finora/features/budgets/view/manage_budgets_screen.dart';
import 'package:finora/features/hub/view/hub_screen.dart';
import 'package:finora/features/settings/view/manage_categories_screen.dart';
import 'package:finora/features/settings/widgets/app_update_dialog.dart';
import 'package:finora/features/shell/models/transactions_navigation_request.dart';
import 'package:finora/features/stats/view/stats_screen.dart';
import 'package:finora/features/transactions/view/add_transaction_screen.dart';
import 'package:finora/features/transactions/view/transactions_screen.dart';
import 'package:finora/shared/widgets/bottom_navbar.dart';
import 'package:finora/shared/widgets/floating_button.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const _dismissedVersionKey = 'last_dismissed_update_version';

  int _currentIndex = 0;
  int _transactionsScreenVersion = 0;
  TransactionsNavigationRequest? _transactionsRequest;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUpdateSilently();
    });
  }

  Future<void> _checkUpdateSilently() async {
    final service = AppUpdateService();
    try {
      final info = await service.checkForUpdate();
      if (!mounted || !info.hasUpdate) return;

      String? dismissedVersion;
      if (Hive.isBoxOpen('app_settings')) {
        dismissedVersion =
            Hive.box('app_settings').get(_dismissedVersionKey) as String?;
      }
      if (dismissedVersion == info.latestVersion) return;

      final downloaded = await AppUpdateDialog.show(
        context,
        info: info,
        onDownload: () => service.openDownload(info),
      );
      if (!downloaded && Hive.isBoxOpen('app_settings')) {
        await Hive.box('app_settings').put(
          _dismissedVersionKey,
          info.latestVersion,
        );
      }
    } catch (_) {
      // Silent background check: ignore offline/network errors.
    }
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _openTransactions(TransactionsNavigationRequest request) {
    setState(() {
      _transactionsRequest = request;
      _transactionsScreenVersion++;
      _currentIndex = 1;
    });
  }

  void _clearTransactionsRequest() {
    if (_transactionsRequest != null) {
      setState(() => _transactionsRequest = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onViewAllTransactions: () => _switchTab(1),
        onOpenBudgets: () {
          MHelperFunctions.navigateToScreen(
            context,
            const ManageBudgetsScreen(),
          );
        },
        onOpenCategories: () {
          MHelperFunctions.navigateToScreen(
            context,
            const ManageCategoriesScreen(),
          );
        },
      ),
      TransactionsScreen(
        key: ValueKey(_transactionsScreenVersion),
        navigationRequest: _transactionsRequest,
        onNavigationRequestHandled: _clearTransactionsRequest,
      ),
      StatsScreen(
        onOpenTransactions: (filters) => _openTransactions(
          TransactionsNavigationRequest(filters: filters),
        ),
      ),
      const HubScreen(),
    ];

    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      bottomNavigationBar: MBottomNavbar(
        currentIndex: _currentIndex,
        onIndexChange: _switchTab,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: keyboardVisible
          ? null
          : MFloatingActionButton(
              onPressed: () {
                MHelperFunctions.navigateToScreen(
                  context,
                  const AddTransactionScreen(),
                );
              },
            ),
      body: SafeArea(child: screens[_currentIndex]),
    );
  }
}
