import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';

class RecurringTile extends StatelessWidget {
  const RecurringTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onToggleActive,
  });

  final RecurringTransactionModel item;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggleActive;

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final difference = due.difference(today).inDays;

    if (difference == 0) {
      return 'Due today';
    } else if (difference == 1) {
      return 'Due tomorrow';
    } else if (difference > 1 && difference <= 7) {
      return 'Due in $difference days';
    } else if (difference < 0) {
      return 'Overdue (${DateFormat.MMMd().format(dueDate)})';
    }
    return 'Next: ${DateFormat.MMMd().format(dueDate)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final currencySymbol = CurrencyScope.of(context);
    final isExpense = item.type == TransactionType.expense;
    final iconColor = Color(item.category.color);
    final dueText = _formatDueDate(item.nextDueDate);
    final isOverdue = item.nextDueDate.isBefore(DateTime.now()) &&
        !MHelperFunctions.isSameDay(item.nextDueDate, DateTime.now());

    final cardBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Opacity(
      opacity: item.isActive ? 1.0 : 0.6,
      child: Material(
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: item.isActive
                ? borderColor
                : borderColor.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MSizes.md,
              vertical: MSizes.sm + 2,
            ),
            child: Row(
              children: [
                // Category Icon
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    getCategoryIcon(item.category.iconIndex),
                    color: iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: MSizes.md),

                // Title, Frequency & Due Date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.5,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.frequency.label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? MColors.darkInkSecondary
                                    : MColors.lightInkSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 11,
                            color: isOverdue
                                ? MColors.expenseRed
                                : (isDark
                                    ? MColors.darkInkSecondary
                                    : MColors.lightInkSecondary),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            dueText,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  isOverdue ? FontWeight.w600 : FontWeight.w400,
                              color: isOverdue
                                  ? MColors.expenseRed
                                  : (isDark
                                      ? MColors.darkInkSecondary
                                      : MColors.lightInkSecondary),
                            ),
                          ),
                          if (!item.autoLog) ...[
                            const SizedBox(width: 6),
                            Text(
                              '· Manual',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isDark
                                    ? MColors.darkInkTertiary
                                    : MColors.lightInkSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Amount & Active Toggle
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isExpense ? '-' : '+'}${MoneyFormat.amount(item.amount, currencySymbol)}',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: isExpense
                            ? MColors.expenseRed
                            : MColors.incomeGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Switch.adaptive(
                      value: item.isActive,
                      onChanged: (val) {
                        HapticFeedback.lightImpact();
                        onToggleActive(val);
                      },
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
