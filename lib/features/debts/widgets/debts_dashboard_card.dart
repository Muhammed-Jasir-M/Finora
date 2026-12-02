import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/debts/bloc/debt_bloc.dart';
import 'package:finora/features/debts/view/manage_debts_screen.dart';

class DebtsDashboardCard extends StatelessWidget {
  const DebtsDashboardCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);

    return BlocBuilder<DebtBloc, DebtState>(
      builder: (context, state) {
        if (state is! DebtLoaded && state is! DebtSuccess) {
          return const SizedBox.shrink();
        }

        final debts =
            state is DebtLoaded ? state.debts : (state as DebtSuccess).debts;
        final summary = state is DebtLoaded
            ? state.summary
            : (state as DebtSuccess).summary;

        // If there are zero debts recorded at all, don't clutter the dashboard
        if (debts.isEmpty) {
          return const SizedBox.shrink();
        }

        final hasActiveDebts = summary.totalLentRemaining > 0 ||
            summary.totalBorrowedRemaining > 0;

        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                MHelperFunctions.navigateToScreen(
                  context,
                  const ManageDebtsScreen(),
                );
              },
              borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(MSizes.md),
                decoration: BoxDecoration(
                  color: isDark ? MColors.cardDark : MColors.cardLight,
                  borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
                  border: Border.all(
                    color: isDark
                        ? MColors.outline.withValues(alpha: 0.20)
                        : MColors.outline.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: MColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.people_alt_outlined,
                                size: 18,
                                color: MColors.primary,
                              ),
                            ),
                            const SizedBox(width: MSizes.sm),
                            Text(
                              'Debts & Borrowing',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'View all',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: MColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.chevron_right,
                              size: 16,
                              color: MColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: MSizes.md),
                    if (!hasActiveDebts)
                      Text(
                        'All debts are fully settled! 🎉',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: _MiniDebtStat(
                              label: "You'll Get",
                              amount: MoneyFormat.amount(
                                summary.totalLentRemaining,
                                symbol,
                                decimals: 0,
                              ),
                              color: Colors.green,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: MSizes.sm),
                          Expanded(
                            child: _MiniDebtStat(
                              label: 'You Owe',
                              amount: MoneyFormat.amount(
                                summary.totalBorrowedRemaining,
                                symbol,
                                decimals: 0,
                              ),
                              color: Colors.redAccent,
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniDebtStat extends StatelessWidget {
  const _MiniDebtStat({
    required this.label,
    required this.amount,
    required this.color,
    required this.isDark,
  });

  final String label;
  final String amount;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MSizes.sm + 2,
        vertical: MSizes.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
