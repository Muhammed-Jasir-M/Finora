import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/budgets/view/manage_budgets_screen.dart';
import 'package:finora/features/debts/view/manage_debts_screen.dart';
import 'package:finora/features/recurring/view/manage_recurring_screen.dart';
import 'package:finora/features/settings/view/manage_categories_screen.dart';
import 'package:finora/features/settings/view/settings_screen.dart';
import 'package:finora/features/tools/view/compound_interest_screen.dart';
import 'package:finora/features/tools/view/emi_calculator_screen.dart';
import 'package:finora/features/tools/view/general_calculator_screen.dart';
import 'package:finora/features/tools/view/savings_goal_screen.dart';
import 'package:finora/features/tools/view/sip_calculator_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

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
                        'Manage your financial workflows, calculators, and system preferences.',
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
          const SizedBox(height: MSizes.spaceBtwSections),

          // 2. Financial Management Section
          _SectionHeader(
            title: 'FINANCIAL MANAGEMENT',
            isDark: isDark,
          ),
          const SizedBox(height: MSizes.sm),

          _HubCard(
            title: 'Debts & Borrowing',
            subtitle:
                'Track who owes you and whom you owe with partial settlement logs.',
            icon: Icons.people_alt_outlined,
            accentColor: const Color(0xFF0284C7),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const ManageDebtsScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          _HubCard(
            title: 'Subscriptions & Bills',
            subtitle:
                'Manage recurring bills, frequencies, and automated transaction logs.',
            icon: Icons.event_repeat_rounded,
            accentColor: const Color(0xFF8B5CF6),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const ManageRecurringScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          _HubCard(
            title: 'Budgets',
            subtitle:
                'Set monthly spending limits by category to keep expenses on target.',
            icon: Icons.account_balance_wallet_outlined,
            accentColor: MColors.secondary,
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const ManageBudgetsScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          _HubCard(
            title: 'Categories',
            subtitle:
                'Customize expense and income categories, icons, and color badges.',
            icon: Icons.category_outlined,
            accentColor: const Color(0xFF10B981),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const ManageCategoriesScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwSections),

          // 3. Calculators & Planning Tools Section
          _SectionHeader(
            title: 'CALCULATORS & PLANNERS',
            isDark: isDark,
          ),
          const SizedBox(height: MSizes.sm),

          _HubCard(
            title: 'Standard & Scientific Calculator',
            subtitle:
                'Arithmetic keypad with expandable scientific functions, power, and root.',
            icon: Icons.calculate_outlined,
            accentColor: const Color(0xFF6366F1),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const GeneralCalculatorScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          _HubCard(
            title: 'EMI / Loan Calculator',
            subtitle:
                'Calculate monthly installments, total interest, and amortization.',
            icon: Icons.account_balance_outlined,
            accentColor: MColors.primary,
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const EmiCalculatorScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          _HubCard(
            title: 'SIP Investment Calculator',
            subtitle:
                'Project wealth growth from regular monthly mutual fund investments.',
            icon: Icons.trending_up_rounded,
            accentColor: MColors.incomeGreen,
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const SipCalculatorScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          _HubCard(
            title: 'Savings Goal Planner',
            subtitle:
                'Target savings amount, timeline, and required monthly contributions.',
            icon: Icons.flag_outlined,
            accentColor: MColors.secondary,
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const SavingsGoalScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          _HubCard(
            title: 'Compound Interest Calculator',
            subtitle:
                'Model compound interest across annual, semi-annual, or monthly rates.',
            icon: Icons.auto_graph_rounded,
            accentColor: const Color(0xFF3B82F6),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const CompoundInterestScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwSections),

          // 4. Preferences & Data Section
          _SectionHeader(
            title: 'PREFERENCES & DATA',
            isDark: isDark,
          ),
          const SizedBox(height: MSizes.sm),

          _HubCard(
            title: 'Settings & Security',
            subtitle:
                'Biometrics, PIN lock, currency symbol, theme, and data management.',
            icon: Icons.settings_outlined,
            accentColor: const Color(0xFF64748B),
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const SettingsScreen(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.isDark,
  });

  final String title;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: isDark ? MColors.darkInkTertiary : MColors.lightInkTertiary,
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cardBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 0.8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? MColors.darkInkSecondary
                            : MColors.lightInkSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color:
                    isDark ? MColors.darkInkTertiary : MColors.lightInkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
