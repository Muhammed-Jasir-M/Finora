import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/debt/debt_model.dart';
import 'package:finora/data/models/debt/debt_type.dart';
import 'package:finora/features/debts/view/debt_detail_screen.dart';
import 'package:finora/features/debts/widgets/record_settlement_sheet.dart';

class DebtCard extends StatelessWidget {
  const DebtCard({
    super.key,
    required this.debt,
  });

  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final isLent = debt.type == DebtType.lent;
    final accentColor = isLent ? Colors.green : Colors.redAccent;
    final isSettled = debt.isSettled || debt.remainingAmount <= 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: MSizes.sm + 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            MHelperFunctions.navigateToScreen(
              context,
              DebtDetailScreen(debtId: debt.id),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(MSizes.md),
            decoration: BoxDecoration(
              color: isDark ? MColors.cardDark : MColors.cardLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? MColors.outline.withValues(alpha: 0.18)
                    : MColors.outline.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar circle with initials
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: accentColor.withValues(alpha: 0.15),
                      child: Text(
                        debt.initials,
                        style: TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: MSizes.sm + 4),
                    // Person name & note
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  debt.capitalizedPersonName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              _TypeBadge(
                                isLent: isLent,
                                isDark: isDark,
                              ),
                            ],
                          ),
                          if (debt.note.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              debt.note,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color
                                        ?.withValues(alpha: 0.7),
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: MSizes.sm),
                    // Amount
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          MoneyFormat.amount(
                            isSettled ? debt.totalAmount : debt.remainingAmount,
                            symbol,
                            decimals: 0,
                          ),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isSettled
                                    ? (isDark ? Colors.white60 : Colors.black54)
                                    : accentColor,
                              ),
                        ),
                        if (!isSettled && debt.paidAmount > 0)
                          Text(
                            'of ${MoneyFormat.amount(debt.totalAmount, symbol, decimals: 0)}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.color
                                          ?.withValues(alpha: 0.6),
                                    ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: MSizes.sm + 2),
                // Progress bar (if partially settled)
                if (!isSettled) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: debt.progress,
                      minHeight: 5,
                      backgroundColor: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.06),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                  const SizedBox(height: MSizes.sm),
                ],
                // Bottom row: Due date badge / status and Quick Settle button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (isSettled)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.check_circle_outline,
                                    size: 13, color: Colors.green),
                                SizedBox(width: 4),
                                Text(
                                  'Settled',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (debt.dueDate != null) ...[
                          if (debt.isOverdue)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded,
                                      size: 13, color: Colors.red),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Overdue · ${MHelperFunctions.formatDate(debt.dueDate!)}',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              'Due ${MHelperFunctions.formatDate(debt.dueDate!)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 11,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color
                                        ?.withValues(alpha: 0.65),
                                  ),
                            ),
                        ] else
                          Text(
                            MHelperFunctions.formatDate(debt.date),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.color
                                          ?.withValues(alpha: 0.6),
                                    ),
                          ),
                      ],
                    ),
                    if (!isSettled)
                      TextButton.icon(
                        onPressed: () {
                          showRecordSettlementSheet(context, debt: debt);
                        },
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          backgroundColor: accentColor.withValues(alpha: 0.12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: Icon(
                          Icons.payments_outlined,
                          size: 14,
                          color: accentColor,
                        ),
                        label: Text(
                          'Settle',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: accentColor,
                          ),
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
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({
    required this.isLent,
    required this.isDark,
  });

  final bool isLent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = isLent ? Colors.green : Colors.redAccent;
    final label = isLent ? 'Lent' : 'Borrowed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
