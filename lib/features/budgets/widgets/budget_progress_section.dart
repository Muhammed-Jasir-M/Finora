import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/budgets/utils/budget_helpers.dart';
import 'package:finora/features/budgets/view/manage_budgets_screen.dart';
import 'package:finora/shared/widgets/section_heading.dart';

class BudgetProgressSection extends StatefulWidget {
  const BudgetProgressSection({
    super.key,
    required this.progress,
    this.compact = false,
    this.showManageAction = true,
  });

  final List<BudgetProgress> progress;
  final bool compact;
  final bool showManageAction;

  @override
  State<BudgetProgressSection> createState() => _BudgetProgressSectionState();
}

class _BudgetProgressSectionState extends State<BudgetProgressSection> {
  bool _isExpanded = false;
  static const int _collapsedLimit = 3;

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress;
    if (progress.isEmpty) return const SizedBox.shrink();

    final compact = widget.compact;
    final showManageAction = widget.showManageAction;
    final alerts = BudgetHelpers.alertsFrom(progress);
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);

    // Prioritize budgets over limit or near limit in collapsed mode so important alerts are always visible
    final sortedProgress = List<BudgetProgress>.from(progress)..sort((a, b) {
      if (a.isOverBudget && !b.isOverBudget) return -1;
      if (!a.isOverBudget && b.isOverBudget) return 1;
      if (a.isNearLimit && !b.isNearLimit) return -1;
      if (!a.isNearLimit && b.isNearLimit) return 1;
      return b.percent.compareTo(a.percent);
    });

    final hasMore = compact && sortedProgress.length > _collapsedLimit;
    final displayItems = (hasMore && !_isExpanded)
        ? sortedProgress.take(_collapsedLimit).toList()
        : sortedProgress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MSectionHeading(
          title: 'Monthly budgets',
          showActionbutton: showManageAction,
          buttontitle: 'Manage',
          onPressed: showManageAction
              ? () {
                  MHelperFunctions.navigateToScreen(
                    context,
                    const ManageBudgetsScreen(),
                  );
                }
              : null,
        ),
        const SizedBox(height: MSizes.sm),
        if (alerts.isNotEmpty) ...[
          Builder(
            builder: (context) {
              final isOver = alerts.any((a) => a.isOverBudget);
              final badgeColor = isOver ? MColors.expenseRed : MColors.secondary;
              final bgColor = badgeColor.withValues(alpha: isDark ? 0.12 : 0.08);
              final overCount = alerts.where((a) => a.isOverBudget).length;
              final alertTitle = isOver
                  ? '$overCount ${overCount == 1 ? 'budget' : 'budgets'} exceeded limit'
                  : '${alerts.length} ${alerts.length == 1 ? 'budget' : 'budgets'} near limit (≥ 80%)';

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: MSizes.md,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: badgeColor.withValues(alpha: isDark ? 0.35 : 0.25),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isOver
                            ? Icons.error_outline_rounded
                            : Icons.warning_amber_rounded,
                        size: 15,
                        color: badgeColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        alertTitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: badgeColor,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: MSizes.sm),
        ],
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(compact ? MSizes.md : MSizes.defaultSpace),
          decoration: BoxDecoration(
            color: isDark ? MColors.cardDark : MColors.cardLight,
            borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
            border: Border.all(
              color: isDark ? MColors.darkBorder : MColors.lightBorder,
              width: 1.0,
            ),
          ),
          child: Column(
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    for (var i = 0; i < displayItems.length; i++) ...[
                      if (i > 0) SizedBox(height: compact ? MSizes.md : MSizes.lg),
                      _BudgetProgressTile(
                        item: displayItems[i],
                        symbol: symbol,
                        compact: compact,
                      ),
                    ],
                  ],
                ),
              ),
              if (hasMore) ...[
                const SizedBox(height: MSizes.sm),
                Divider(
                  height: 1,
                  thickness: 0.8,
                  color: isDark ? MColors.darkDivider : MColors.lightDivider,
                ),
                const SizedBox(height: 4),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _isExpanded = !_isExpanded);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isExpanded
                                ? 'Show less'
                                : 'Show all ${sortedProgress.length} budgets (${sortedProgress.length - _collapsedLimit} more)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: MColors.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: MColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BudgetProgressTile extends StatelessWidget {
  const _BudgetProgressTile({
    required this.item,
    required this.symbol,
    required this.compact,
  });

  final BudgetProgress item;
  final String symbol;
  final bool compact;

  Color _progressColor(BuildContext context) {
    if (item.isOverBudget) return MColors.expenseRed;
    if (item.isNearLimit) return MColors.secondary;
    return MColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final progressValue = (item.percent / 100).clamp(0.0, 1.0).toDouble();
    final barColor = _progressColor(context);
    final statusText = item.statusLabel(symbol);

    final iconColor = item.color != null && item.color != 0
        ? Color(item.color!)
        : barColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Row with Category Icon and Status Pill
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: isDark ? 0.20 : 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                item.iconIndex != null
                    ? getCategoryIcon(item.iconIndex)
                    : Icons.pie_chart_outline_rounded,
                size: 16,
                color: iconColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            // Editorial Micro-Pill Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: barColor.withValues(alpha: isDark ? 0.16 : 0.10),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: barColor.withValues(alpha: isDark ? 0.35 : 0.25),
                  width: 0.8,
                ),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: barColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  fontFamily: 'Lato',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Amounts Row: Spent vs Total
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: MoneyFormat.amount(item.spent, symbol, decimals: 0),
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary,
                    ),
                  ),
                  TextSpan(
                    text: ' of ${MoneyFormat.amount(item.limit, symbol, decimals: 0)}',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color: isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${item.percent.toStringAsFixed(0)}%',
              style: TextStyle(
                fontFamily: 'Lato',
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
                color: isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Linear Progress Bar with Rounded Caps & Tactile Track
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progressValue,
            minHeight: compact ? 6 : 8,
            backgroundColor: isDark
                ? MColors.darkSurfaceSubtle
                : MColors.lightSurfaceSubtle,
            color: barColor,
          ),
        ),
      ],
    );
  }
}
