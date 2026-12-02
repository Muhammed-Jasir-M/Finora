import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/stats/utils/stats_helpers.dart';
import 'package:finora/features/stats/widgets/category_donut_chart.dart';
import 'package:finora/features/stats/widgets/category_ranked_list.dart';

class CategoryBreakdownSection extends StatelessWidget {
  const CategoryBreakdownSection({
    super.key,
    required this.title,
    required this.transactions,
    required this.accentColor,
    required this.emptyMessage,
    this.previousTransactions,
    this.previousPeriodLabel,
    this.onCategoryTap,
  });

  final String title;
  final List<TransactionModel> transactions;
  final Color accentColor;
  final String emptyMessage;
  final List<TransactionModel>? previousTransactions;
  final String? previousPeriodLabel;
  final ValueChanged<CategoryBreakdownItem>? onCategoryTap;

  static const _minCardHeight = 280.0;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final items = StatsHelpers.groupByCategory(
      transactions,
      previousTransactions: previousTransactions,
      previousPeriodLabel: previousPeriodLabel ?? 'last month',
    );
    final total = StatsHelpers.sumAmount(transactions);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(MSizes.md),
      decoration: BoxDecoration(
        color: isDark ? MColors.cardDark : MColors.cardLight,
        borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
        border: Border.all(
          color: isDark ? MColors.darkBorder : MColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 20,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: MSizes.sm),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: MSizes.md),
          if (items.isEmpty)
            SizedBox(
              height: _minCardHeight - 56,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.pie_chart_outline,
                      size: 48,
                      color: accentColor.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: MSizes.sm),
                    Text(
                      emptyMessage,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withValues(alpha: 0.7),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else ...[
            CategoryDonutChart(
              items: items,
              total: total,
              accentColor: accentColor,
            ),
            const SizedBox(height: MSizes.md),
            CategoryRankedList(
              items: items,
              onItemTap: onCategoryTap,
            ),
          ],
        ],
      ),
    );
  }
}
