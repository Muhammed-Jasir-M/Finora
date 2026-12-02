import 'package:material_ui/material_ui.dart';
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

    final tileBg = isDark ? MColors.cardDark : MColors.cardLight;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final subtitleColor = isDark ? const Color(0xFF9E9E9E) : MColors.darkerGrey;

    return Opacity(
      opacity: item.isActive ? 1.0 : 0.65,
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          onLongPress: () => _showQuickActionsSheet(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              color: tileBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: item.isActive
                    ? borderColor
                    : borderColor.withValues(alpha: 0.5),
                width: 0.8,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Category vertical accent line (matching MTransactionTile)
                    Container(
                      width: 3.5,
                      color: iconColor,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 12.0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Category Icon Container (matching MTransactionTile 42x42 r:8)
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: iconColor.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      getCategoryIcon(item.category.iconIndex),
                                      color: iconColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Center Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today_outlined,
                                              size: 11,
                                              color: isOverdue
                                                  ? MColors.expenseRed
                                                  : subtitleColor,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                '${item.frequency.label} · $dueText${item.autoLog ? ' · ⚡ Auto' : ''}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: isOverdue
                                                      ? FontWeight.w600
                                                      : FontWeight.w400,
                                                  color: isOverdue
                                                      ? MColors.expenseRed
                                                      : subtitleColor,
                                                  height: 1.3,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Trailing: Amount + Optional Quick Actions Menu
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  MoneyFormat.signed(
                                    item.amount,
                                    currencySymbol,
                                    isIncome:
                                        item.type == TransactionType.income,
                                  ),
                                  style: MoneyFormat.tabularStyle(
                                    TextStyle(
                                      fontSize: 14,
                                      color: isExpense
                                          ? MColors.expenseRed
                                          : MColors.incomeGreen,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (onEdit != null || onDelete != null) ...[
                                  const SizedBox(width: 2),
                                  PopupMenuButton<String>(
                                    icon: Icon(
                                      Icons.more_vert_rounded,
                                      size: 18,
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
                                                  ? Icons
                                                      .pause_circle_outline_rounded
                                                  : Icons
                                                      .play_circle_outline_rounded,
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
                                              Icon(Icons.edit_outlined,
                                                  size: 18),
                                              SizedBox(width: 10),
                                              Text(
                                                'Edit details',
                                                style:
                                                    TextStyle(fontSize: 13.5),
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
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
