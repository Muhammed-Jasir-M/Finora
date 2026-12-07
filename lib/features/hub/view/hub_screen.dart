import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/accounts/view/manage_accounts_screen.dart';
import 'package:finora/features/budgets/view/manage_budgets_screen.dart';
import 'package:finora/features/debts/view/manage_debts_screen.dart';
import 'package:finora/features/goals/view/manage_goals_screen.dart';
import 'package:finora/features/recurring/view/manage_recurring_screen.dart';
import 'package:finora/features/settings/view/manage_categories_screen.dart';
import 'package:finora/features/settings/view/settings_screen.dart';
import 'package:finora/features/tools/view/compound_interest_screen.dart';
import 'package:finora/features/tools/view/emi_calculator_screen.dart';
import 'package:finora/features/tools/view/general_calculator_screen.dart';
import 'package:finora/features/tools/view/savings_goal_screen.dart';
import 'package:finora/features/tools/view/sip_calculator_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/launcher_tile.dart';

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    HapticFeedback.lightImpact();
    MHelperFunctions.navigateToScreen(context, screen);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final cardBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Hub',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          MSizes.defaultSpace,
          MSizes.sm,
          MSizes.defaultSpace,
          MSizes.spaceBtwSections,
        ),
        children: [
          // 1. Hub Header Card
          Container(
            padding: const EdgeInsets.all(MSizes.md),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 0.8),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: MColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.grid_view_rounded,
                    color: MColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Finora Command Hub',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Quick access to all tools, trackers, and settings.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? MColors.darkInkSecondary
                              : MColors.lightInkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: MSizes.md + 4),

          // 2. Financial Management Grid
          const MSectionLabel(title: 'FINANCIAL MANAGEMENT'),
          const SizedBox(height: MSizes.sm),
          _LauncherGrid(
            items: [
              MLauncherAppItem(
                title: 'Accounts',
                icon: Icons.account_balance_rounded,
                accentColor: MColors.primary,
                onTap: () => _open(context, const ManageAccountsScreen()),
              ),
              MLauncherAppItem(
                title: 'Goals',
                icon: Icons.savings_outlined,
                accentColor: MColors.incomeGreen,
                onTap: () => _open(context, const ManageGoalsScreen()),
              ),
              MLauncherAppItem(
                title: 'Debts',
                icon: Icons.people_alt_outlined,
                accentColor: const Color(0xFF0284C7),
                onTap: () => _open(context, const ManageDebtsScreen()),
              ),
              MLauncherAppItem(
                title: 'Bills & Subs',
                icon: Icons.event_repeat_rounded,
                accentColor: const Color(0xFF8B5CF6),
                onTap: () => _open(context, const ManageRecurringScreen()),
              ),
              MLauncherAppItem(
                title: 'Budgets',
                icon: Icons.account_balance_wallet_outlined,
                accentColor: MColors.secondary,
                onTap: () => _open(context, const ManageBudgetsScreen()),
              ),
              MLauncherAppItem(
                title: 'Categories',
                icon: Icons.category_outlined,
                accentColor: const Color(0xFF10B981),
                onTap: () => _open(context, const ManageCategoriesScreen()),
              ),
            ],
          ),
          const SizedBox(height: MSizes.sm),

          // 3. Calculators & Planners Grid
          const MSectionLabel(title: 'CALCULATORS & PLANNERS'),
          const SizedBox(height: MSizes.sm),
          _LauncherGrid(
            items: [
              MLauncherAppItem(
                title: 'Calculator',
                icon: Icons.calculate_outlined,
                accentColor: const Color(0xFF6366F1),
                onTap: () => _open(context, const GeneralCalculatorScreen()),
              ),
              MLauncherAppItem(
                title: 'EMI / Loan',
                icon: Icons.account_balance_outlined,
                accentColor: MColors.primary,
                onTap: () => _open(context, const EmiCalculatorScreen()),
              ),
              MLauncherAppItem(
                title: 'SIP Planner',
                icon: Icons.trending_up_rounded,
                accentColor: MColors.incomeGreen,
                onTap: () => _open(context, const SipCalculatorScreen()),
              ),
              MLauncherAppItem(
                title: 'Savings Goal',
                icon: Icons.flag_outlined,
                accentColor: MColors.secondary,
                onTap: () => _open(context, const SavingsGoalScreen()),
              ),
              MLauncherAppItem(
                title: 'Compound',
                icon: Icons.auto_graph_rounded,
                accentColor: const Color(0xFF3B82F6),
                onTap: () => _open(context, const CompoundInterestScreen()),
              ),
            ],
          ),
          const SizedBox(height: MSizes.sm),

          // 4. Preferences Grid
          const MSectionLabel(title: 'PREFERENCES & DATA'),
          const SizedBox(height: MSizes.sm),
          _LauncherGrid(
            items: [
              MLauncherAppItem(
                title: 'Settings',
                icon: Icons.settings_outlined,
                accentColor: const Color(0xFF64748B),
                onTap: () => _open(context, const SettingsScreen()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LauncherGrid extends StatelessWidget {
  const _LauncherGrid({required this.items});

  final List<MLauncherAppItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 560 ? 6 : (width < 290 ? 3 : 4);

        return GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: MSizes.sm,
            mainAxisSpacing: MSizes.xs,
            mainAxisExtent: 92,
          ),
          itemBuilder: (context, index) => items[index],
        );
      },
    );
  }
}
