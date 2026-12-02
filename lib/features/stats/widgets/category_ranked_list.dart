import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/stats/utils/stats_helpers.dart';

class CategoryRankedList extends StatelessWidget {
  const CategoryRankedList({
    super.key,
    required this.items,
    this.onItemTap,
  });

  final List<CategoryBreakdownItem> items;
  final ValueChanged<CategoryBreakdownItem>? onItemTap;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);

    return Column(
      children: items.map((item) {
        final rowContent = Padding(
          padding: const EdgeInsets.symmetric(
            vertical: MSizes.xs + 2,
            horizontal: MSizes.xs,
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Color(item.color),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: MSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: onItemTap != null
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.comparisonTrend != null) ...[
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: (item.isPositiveTrend == true
                                  ? MColors.incomeGreen
                                  : item.isPositiveTrend == false
                                      ? MColors.expenseRed
                                      : (isDark
                                          ? MColors.darkBorder
                                          : MColors.lightBorder))
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.comparisonTrend!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: item.isPositiveTrend == true
                                ? (isDark
                                    ? const Color(0xFF81C784)
                                    : MColors.incomeGreen)
                                : item.isPositiveTrend == false
                                    ? (isDark
                                        ? const Color(0xFFFF8A80)
                                        : MColors.expenseRed)
                                    : (isDark
                                        ? MColors.darkInkSecondary
                                        : MColors.lightInkSecondary),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: MSizes.sm),
              Text(
                MoneyFormat.amount(item.amount, symbol, decimals: 0),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(width: MSizes.sm),
              SizedBox(
                width: 42,
                child: Text(
                  '${item.percentage.toStringAsFixed(0)}%',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withValues(alpha: 0.7),
                      ),
                ),
              ),
              if (onItemTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.color
                      ?.withValues(alpha: 0.4),
                ),
              ],
            ],
          ),
        );

        if (onItemTap == null) return rowContent;

        return InkWell(
          onTap: () => onItemTap!(item),
          borderRadius: BorderRadius.circular(8),
          child: rowContent,
        );
      }).toList(),
    );
  }
}
