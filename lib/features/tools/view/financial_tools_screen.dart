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
import 'package:finora/shared/widgets/launcher_tile.dart';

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
          const MSectionLabel(title: 'CALCULATORS & PLANNERS'),
          const SizedBox(height: MSizes.sm),

          // 0. Standard & Scientific Calculator
          MLauncherTile(
            title: 'Standard & Scientific Calculator',
            subtitle:
                'Full arithmetic keypad with expandable scientific functions, power, root, and copy.',
            icon: Icons.calculate_outlined,
            accentColor: const Color(0xFF6366F1),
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
          MLauncherTile(
            title: 'EMI / Loan Calculator',
            subtitle:
                'Calculate monthly installments, total interest & loan amortization breakdown.',
            icon: Icons.account_balance_outlined,
            accentColor: MColors.primary,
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
          MLauncherTile(
            title: 'SIP Investment Calculator',
            subtitle:
                'Forecast regular monthly mutual fund and equity investments and maturity corpus.',
            icon: Icons.trending_up_rounded,
            accentColor: MColors.incomeGreen,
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
          MLauncherTile(
            title: 'Compound Interest',
            subtitle:
                'Project lump-sum investment growth with customizable compounding frequency.',
            icon: Icons.savings_outlined,
            accentColor: MColors.secondary,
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
          MLauncherTile(
            title: 'Savings Goal Planner',
            subtitle:
                'Determine required monthly and weekly savings to achieve your financial milestones.',
            icon: Icons.flag_outlined,
            accentColor: MColors.tertiary,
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
