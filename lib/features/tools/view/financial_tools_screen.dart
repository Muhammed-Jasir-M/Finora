import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/tools/view/compound_interest_screen.dart';
import 'package:finora/features/tools/view/emi_calculator_screen.dart';
import 'package:finora/features/tools/view/general_calculator_screen.dart';
import 'package:finora/features/tools/view/savings_goal_screen.dart';
import 'package:finora/features/tools/view/sip_calculator_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';

class FinancialToolsScreen extends StatelessWidget {
  const FinancialToolsScreen({
    super.key,
    this.isRootTab = false,
  });

  final bool isRootTab;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final cardBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: isRootTab ? 'Tools' : 'Financial Planning Tools',
        showBackArrow: !isRootTab,
      ),
      body: ListView(
        padding: const EdgeInsets.all(MSizes.defaultSpace),
        children: [
          // Branded Editorial Header Card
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
                    Icons.calculate_outlined,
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
                        'Financial Planning Suite',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Accurate, offline calculators to plan your loans, investments, and savings goals.',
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

          // Tools Section Header
          Text(
            'CALCULATORS & PLANNERS',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color:
                  isDark ? MColors.darkInkTertiary : MColors.lightInkTertiary,
            ),
          ),
          const SizedBox(height: MSizes.sm),

          // 0. Standard & Scientific Calculator
          _ToolCard(
            title: 'Standard & Scientific Calculator',
            subtitle:
                'Full arithmetic keypad with expandable scientific functions, power, root, and copy.',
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

          // 1. EMI / Loan Calculator
          _ToolCard(
            title: 'EMI / Loan Calculator',
            subtitle:
                'Calculate monthly installments, total interest & loan amortization breakdown.',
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

          // 2. SIP Investment Calculator
          _ToolCard(
            title: 'SIP Investment Calculator',
            subtitle:
                'Forecast regular monthly mutual fund and equity investments and maturity corpus.',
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

          // 3. Compound Interest
          _ToolCard(
            title: 'Compound Interest',
            subtitle:
                'Project lump-sum investment growth with customizable compounding frequency.',
            icon: Icons.savings_outlined,
            accentColor: MColors.secondary,
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const CompoundInterestScreen(),
              );
            },
          ),
          const SizedBox(height: MSizes.spaceBtwItems),

          // 4. Savings Goal Planner
          _ToolCard(
            title: 'Savings Goal Planner',
            subtitle:
                'Determine required monthly and weekly savings to achieve your financial milestones.',
            icon: Icons.flag_outlined,
            accentColor: MColors.tertiary,
            isDark: isDark,
            onTap: () {
              HapticFeedback.lightImpact();
              MHelperFunctions.navigateToScreen(
                context,
                const SavingsGoalScreen(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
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
