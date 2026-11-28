import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/recurring/recurring_transaction_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/recurring/view/manage_recurring_screen.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';

class UpcomingBillsCard extends StatelessWidget {
  const UpcomingBillsCard({super.key});

  String _formatDueBanner(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final difference = due.difference(today).inDays;

    if (difference <= 0) {
      return 'Due today';
    } else if (difference == 1) {
      return 'Due tomorrow';
    }
    return 'Due in $difference days';
  }

  Future<void> _quickLogBill(
    BuildContext context,
    RecurringTransactionModel item,
  ) async {
    HapticFeedback.lightImpact();

    final transaction = TransactionModel(
      tId: 'rec_${item.rId}_${DateTime.now().millisecondsSinceEpoch}',
      amount: item.amount,
      category: item.category,
      dateTime: DateTime.now(),
      type: item.type,
      note: item.note.isNotEmpty ? '${item.title} (${item.note})' : item.title,
    );

    context.read<TransactionBloc>().add(AddTransaction(transaction));

    final recurringBloc = context.read<RecurringBloc>();
    final nextDate = recurringBloc.repository
        .calculateNextDueDate(item.nextDueDate, item.frequency);

    final updated = item.copyWith(
      lastLoggedDate: DateTime.now(),
      nextDueDate: nextDate,
    );
    recurringBloc.add(UpdateRecurring(updated));

    MHelperFunctions.showSuccessSnackBar(
      context,
      title: 'Bill Logged',
      message: '${item.title} recorded as transaction',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecurringBloc, RecurringState>(
      builder: (context, state) {
        if (state is! RecurringLoaded) {
          return const SizedBox.shrink();
        }

        final dueItems = state.upcomingDueItems;
        if (dueItems.isEmpty) {
          return const SizedBox.shrink();
        }

        final isDark = MHelperFunctions.isDarkMode(context);
        final currencySymbol = CurrencyScope.of(context);
        final firstDue = dueItems.first;
        final dueText = _formatDueBanner(firstDue.nextDueDate);
        final isDueToday =
            firstDue.nextDueDate.difference(DateTime.now()).inDays <= 0;

        return Padding(
          padding: const EdgeInsets.only(bottom: MSizes.spaceBtwItems),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(MSizes.md),
            decoration: BoxDecoration(
              color: isDueToday
                  ? MColors.terracotta.withValues(alpha: isDark ? 0.12 : 0.08)
                  : (isDark
                      ? MColors.darkSurfaceSubtle
                      : MColors.lightSurfaceSubtle),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDueToday
                    ? MColors.terracotta.withValues(alpha: 0.4)
                    : (isDark ? MColors.darkBorder : MColors.lightBorder),
                width: 1.0,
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
                            color: isDueToday
                                ? MColors.terracotta.withValues(alpha: 0.2)
                                : MColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: isDueToday
                                ? MColors.terracotta
                                : MColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Upcoming Bill · $dueText',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isDueToday
                                ? MColors.terracotta
                                : (isDark
                                    ? MColors.darkInkPrimary
                                    : MColors.lightInkPrimary),
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        MHelperFunctions.navigateToScreen(
                          context,
                          const ManageRecurringScreen(),
                        );
                      },
                      child: Text(
                        'View All (${state.activeItems.length})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: MColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(firstDue.category.color)
                            .withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        getCategoryIcon(firstDue.category.iconIndex),
                        size: 18,
                        color: Color(firstDue.category.color),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            firstDue.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Due ${DateFormat.MMMd().format(firstDue.nextDueDate)} · ${firstDue.frequency.label}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? MColors.darkInkSecondary
                                  : MColors.lightInkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      MoneyFormat.amount(firstDue.amount, currencySymbol),
                      style: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Quick-log button
                    OutlinedButton(
                      onPressed: () => _quickLogBill(context, firstDue),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        side: BorderSide(
                          color:
                              isDark ? MColors.darkBorder : MColors.lightBorder,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Log',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
