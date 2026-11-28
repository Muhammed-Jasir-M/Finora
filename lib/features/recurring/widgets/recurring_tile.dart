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
    this.onEdit,
    this.onDelete,
  });

  final RecurringTransactionModel item;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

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

  void _showQuickActionsSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    final isDark = MHelperFunctions.isDarkMode(context);
    final isExpense = item.type == TransactionType.expense;
    final currencySymbol = CurrencyScope.of(context);

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MSizes.md,
              vertical: MSizes.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top handle
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Title & Amount summary
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MSizes.sm,
                    vertical: MSizes.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${isExpense ? '-' : '+'}${MoneyFormat.amount(item.amount, currencySymbol)}',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isExpense
                              ? MColors.expenseRed
                              : MColors.incomeGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 16),
                // Toggle Active/Paused Option
                ListTile(
                  leading: Icon(
                    item.isActive
                        ? Icons.pause_circle_outline_rounded
                        : Icons.play_circle_outline_rounded,
                    color: item.isActive ? Colors.orange : MColors.incomeGreen,
                  ),
                  title: Text(
                    item.isActive
                        ? 'Pause subscription'
                        : 'Resume subscription',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    item.isActive
                        ? 'Finora will pause tracking and reminders'
                        : 'Resume tracking upcoming payment cycles',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? MColors.darkInkSecondary
                          : MColors.lightInkSecondary,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    HapticFeedback.lightImpact();
                    onToggleActive(!item.isActive);
                  },
                ),
                // Edit Option
                if (onEdit != null)
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Edit details'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onEdit?.call();
                    },
                  ),
                // Delete Option
                if (onDelete != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: MColors.expenseRed,
                    ),
                    title: const Text(
                      'Delete subscription',
                      style: TextStyle(color: MColors.expenseRed),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onDelete?.call();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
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
      opacity: item.isActive ? 1.0 : 0.65,
      child: Material(
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: item.isActive
                ? borderColor
                : borderColor.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          onLongPress: () => _showQuickActionsSheet(context),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MSizes.md,
              vertical: 14.0,
            ),
            child: Row(
              children: [
                // Category Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    getCategoryIcon(item.category.iconIndex),
                    color: iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),

                // Center Details: Title + Single-Line Clean Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.0,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 11.5,
                            color: isOverdue
                                ? MColors.expenseRed
                                : (isDark
                                    ? MColors.darkInkSecondary
                                    : MColors.lightInkSecondary),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${item.frequency.label} · $dueText${item.autoLog ? ' · ⚡ Auto' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isOverdue
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isOverdue
                                    ? MColors.expenseRed
                                    : (isDark
                                        ? MColors.darkInkSecondary
                                        : MColors.lightInkSecondary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Trailing: Prominent Amount
                Text(
                  '${isExpense ? '-' : '+'}${MoneyFormat.amount(item.amount, currencySymbol)}',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: isExpense ? MColors.expenseRed : MColors.incomeGreen,
                  ),
                ),

                // Context Menu (Options: Pause/Resume, Edit, Delete)
                if (onEdit != null || onDelete != null) ...[
                  const SizedBox(width: 2),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: isDark
                          ? MColors.darkInkTertiary
                          : MColors.lightInkTertiary,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (val) {
                      HapticFeedback.lightImpact();
                      if (val == 'edit') {
                        onEdit?.call();
                      } else if (val == 'toggle') {
                        onToggleActive(!item.isActive);
                      } else if (val == 'delete') {
                        onDelete?.call();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Row(
                          children: [
                            Icon(
                              item.isActive
                                  ? Icons.pause_circle_outline_rounded
                                  : Icons.play_circle_outline_rounded,
                              size: 18,
                              color: item.isActive
                                  ? Colors.orange
                                  : MColors.incomeGreen,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              item.isActive
                                  ? 'Pause subscription'
                                  : 'Resume subscription',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(height: 1),
                      if (onEdit != null)
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 10),
                              Text(
                                'Edit details',
                                style: TextStyle(fontSize: 13.5),
                              ),
                            ],
                          ),
                        ),
                      if (onDelete != null)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: MColors.expenseRed,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Delete',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: MColors.expenseRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
