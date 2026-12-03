import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/stats/utils/stats_helpers.dart';

class StatsInsightSummary {
  const StatsInsightSummary({
    this.categoryComparisonText,
    this.isCategoryPositive,
    this.overallComparisonText,
    this.isOverallPositive,
    required this.topCategories,
  });

  final String? categoryComparisonText;
  final bool? isCategoryPositive;
  final String? overallComparisonText;
  final bool? isOverallPositive;
  final List<CategoryBreakdownItem> topCategories;
}

class StatsInsightsCard extends StatelessWidget {
  const StatsInsightsCard({
    super.key,
    required this.expenseTransactions,
    this.previousExpenseTransactions,
    this.previousPeriodLabel = 'last month',
    this.onCategoryTap,
  });

  final List<TransactionModel> expenseTransactions;
  final List<TransactionModel>? previousExpenseTransactions;
  final String? previousPeriodLabel;
  final ValueChanged<CategoryBreakdownItem>? onCategoryTap;

  static StatsInsightSummary computeInsights({
    required List<TransactionModel> expenseTransactions,
    List<TransactionModel>? previousExpenseTransactions,
    String previousPeriodLabel = 'last month',
  }) {
    final currentBreakdown = StatsHelpers.groupByCategory(expenseTransactions);
    final top3 = currentBreakdown.take(3).toList();

    final prevList = previousExpenseTransactions ?? const <TransactionModel>[];
    final currentTotal = StatsHelpers.sumAmount(expenseTransactions);
    final prevTotal = StatsHelpers.sumAmount(prevList);

    String? overallText;
    bool? overallPositive;
    if (prevTotal > 0 && currentTotal > 0) {
      final diff = currentTotal - prevTotal;
      final pct = ((diff / prevTotal) * 100).round().abs();
      if (pct > 0) {
        if (diff < 0) {
          overallText =
              'Total spending is $pct% lower than $previousPeriodLabel.';
          overallPositive = true;
        } else {
          overallText =
              'Total spending is $pct% higher than $previousPeriodLabel.';
          overallPositive = false;
        }
      }
    }

    String? categoryText;
    bool? categoryPositive;
    if (prevList.isNotEmpty && currentBreakdown.isNotEmpty) {
      final prevMap = <String, double>{};
      for (final tx in prevList) {
        prevMap[tx.category.title] =
            (prevMap[tx.category.title] ?? 0.0) + tx.amount;
      }

      int bestAbsPct = 0;
      for (final item in currentBreakdown) {
        final prevAmt = prevMap[item.title];
        if (prevAmt == null || prevAmt <= 0) continue;
        final diff = item.amount - prevAmt;
        final pct = ((diff / prevAmt) * 100).round().abs();
        if (pct > bestAbsPct) {
          bestAbsPct = pct;
          if (diff < 0) {
            categoryText =
                'You spent $pct% less on ${item.title} than $previousPeriodLabel.';
            categoryPositive = true;
          } else {
            categoryText =
                'You spent $pct% more on ${item.title} than $previousPeriodLabel.';
            categoryPositive = false;
          }
        }
      }
    }

    return StatsInsightSummary(
      categoryComparisonText: categoryText,
      isCategoryPositive: categoryPositive,
      overallComparisonText: overallText,
      isOverallPositive: overallPositive,
      topCategories: top3,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (expenseTransactions.isEmpty) return const SizedBox.shrink();

    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;
    final insights = computeInsights(
      expenseTransactions: expenseTransactions,
      previousExpenseTransactions: previousExpenseTransactions,
      previousPeriodLabel: previousPeriodLabel ?? 'last month',
    );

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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  Icons.insights_rounded,
                  size: 18,
                  color: MColors.primary,
                ),
              ),
              const SizedBox(width: MSizes.sm),
              Text(
                'Spending Insights',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (insights.categoryComparisonText != null) ...[
            const SizedBox(height: MSizes.sm + 2),
            _InsightRow(
              icon: insights.isCategoryPositive == true
                  ? Icons.trending_down_rounded
                  : Icons.trending_up_rounded,
              color: insights.isCategoryPositive == true
                  ? MColors.incomeGreen
                  : MColors.expenseRed,
              text: insights.categoryComparisonText!,
            ),
          ],
          if (insights.overallComparisonText != null) ...[
            const SizedBox(height: MSizes.xs + 2),
            _InsightRow(
              icon: insights.isOverallPositive == true
                  ? Icons.check_circle_outline_rounded
                  : Icons.info_outline_rounded,
              color: insights.isOverallPositive == true
                  ? MColors.incomeGreen
                  : MColors.secondary,
              text: insights.overallComparisonText!,
            ),
          ],
          if (insights.topCategories.isNotEmpty) ...[
            const SizedBox(height: MSizes.sm + 4),
            Text(
              'Top spending categories',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: inkSecondary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: MSizes.xs + 2),
            ...List.generate(insights.topCategories.length, (i) {
              final item = insights.topCategories[i];
              return InkWell(
                onTap: onCategoryTap == null
                    ? null
                    : () => onCategoryTap!(item),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        child: Text(
                          '${i + 1}.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: inkSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Color(item.color),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        MoneyFormat.amount(item.amount, symbol),
                        style: MoneyFormat.tabularStyle(
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
