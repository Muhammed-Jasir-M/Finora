import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/repositories/debt_repository.dart';

class DebtSummaryHeader extends StatelessWidget {
  const DebtSummaryHeader({
    super.key,
    required this.summary,
  });

  final DebtSummary summary;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final net = summary.netBalance;

    return Container(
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
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryBox(
                  title: "You'll Get",
                  amount: summary.totalLentRemaining,
                  symbol: symbol,
                  subtitle: '${summary.activeLentCount} people owe you',
                  color: Colors.green,
                  icon: Icons.arrow_downward_rounded,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: MSizes.md),
              Expanded(
                child: _SummaryBox(
                  title: 'You Owe',
                  amount: summary.totalBorrowedRemaining,
                  symbol: symbol,
                  subtitle: '${summary.activeBorrowedCount} people you owe',
                  color: Colors.redAccent,
                  icon: Icons.arrow_upward_rounded,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: MSizes.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: MSizes.md,
              vertical: MSizes.xs + 2,
            ),
            decoration: BoxDecoration(
              color: (net >= 0 ? Colors.green : Colors.redAccent)
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Net Position: ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                Text(
                  '${net >= 0 ? '+' : ''}${MoneyFormat.amount(net, symbol, decimals: 0)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: net >= 0 ? Colors.green : Colors.redAccent,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.title,
    required this.amount,
    required this.symbol,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  final String title;
  final double amount;
  final String symbol;
  final String subtitle;
  final Color color;
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(MSizes.sm + 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            MoneyFormat.amount(amount, symbol, decimals: 0),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.color
                      ?.withValues(alpha: 0.65),
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
