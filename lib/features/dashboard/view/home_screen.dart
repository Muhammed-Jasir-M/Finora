import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/budgets/widgets/budget_progress_loader.dart';
import 'package:finora/features/dashboard/widgets/gradient_card.dart';
import 'package:finora/features/dashboard/widgets/home_appbar.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/recurring/view/manage_recurring_screen.dart';
import 'package:finora/features/recurring/widgets/upcoming_bills_card.dart';
import 'package:finora/features/debts/view/manage_debts_screen.dart';
import 'package:finora/features/debts/widgets/debts_dashboard_card.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/features/transactions/view/transaction_detail_screen.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/empty_state.dart';
import 'package:finora/shared/widgets/section_heading.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.onViewAllTransactions,
    this.onOpenCategories,
    this.onOpenBudgets,
  });

  final VoidCallback? onViewAllTransactions;
  final VoidCallback? onOpenCategories;
  final VoidCallback? onOpenBudgets;

  static const _recentLimit = 5;

  @override
  Widget build(BuildContext context) {
    final appBarActions = [
      IconButton(
        onPressed: () {
          MHelperFunctions.navigateToScreen(
            context,
            const ManageDebtsScreen(),
          );
        },
        tooltip: 'Debts & Borrowing',
        icon: const Icon(Icons.people_alt_outlined),
      ),
      IconButton(
        onPressed: () {
          MHelperFunctions.navigateToScreen(
            context,
            const ManageRecurringScreen(),
          );
        },
        tooltip: 'Subscriptions & bills',
        icon: const Icon(Icons.event_repeat_rounded),
      ),
      if (onOpenBudgets != null)
        IconButton(
          onPressed: onOpenBudgets,
          tooltip: 'Manage budgets',
          icon: const Icon(Icons.account_balance_wallet_outlined),
        ),
      if (onOpenCategories != null)
        IconButton(
          onPressed: onOpenCategories,
          tooltip: 'Manage categories',
          icon: const Icon(Icons.category_outlined),
        ),
    ];

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Home',
        actions: appBarActions.isEmpty ? null : appBarActions,
      ),
      body: BlocConsumer<TransactionBloc, TransactionState>(
        listener: (context, state) {
          if (state is TransactionError) {
            MHelperFunctions.showSnackBar(
              message: state.message,
              context: context,
              title: 'Error',
              bgColor: Colors.red,
              icon: Icons.error,
            );
          } else if (state is TransactionSuccess) {
            MHelperFunctions.showSnackBar(
              message: state.message,
              context: context,
              title: 'Success',
              bgColor: Colors.green,
              icon: Icons.check_circle,
            );
          }
        },
        builder: (context, state) {
          if (state is TransactionLoading || state is TransactionInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = switch (state) {
            TransactionLoaded(:final transactions) => transactions,
            TransactionSuccess(:final transactions) => transactions,
            _ => <TransactionModel>[],
          };

          final sorted = List<TransactionModel>.from(transactions)
            ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

          final now = DateTime.now();
          final todayTransactions = sorted
              .where((t) => MHelperFunctions.isSameDay(t.dateTime, now))
              .toList();

          // Show all today's transactions (even if > 5); if today has fewer than 5, fill up to 5 with past transactions
          final recent = todayTransactions.length >= _recentLimit
              ? todayTransactions
              : sorted.take(_recentLimit).toList();

          return RefreshIndicator(
            color: MColors.primary,
            onRefresh: () async {
              HapticFeedback.lightImpact();
              context.read<TransactionBloc>().add(LoadTransaction());
              context.read<BudgetBloc>().add(LoadBudgets());
              context.read<RecurringBloc>().add(LoadRecurring());
              context.read<RecurringBloc>().add(ProcessDueRecurring());
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  MSizes.defaultSpace,
                  MSizes.sm,
                  MSizes.defaultSpace,
                  MSizes.defaultSpace,
                ),
                child: Column(
                  children: [
                    const MHomeAppbar(),
                    const SizedBox(height: 20),

                    /// Balance Card
                    MGradientBalanceCard(transactions: transactions),
                    const SizedBox(height: 20),

                    const UpcomingBillsCard(),

                    const DebtsDashboardCard(),

                    const BudgetProgressLoader(compact: true),
                    const SizedBox(height: 20),

                    /// Recent Transactions Heading
                    MSectionHeading(
                      title: 'Recent Transactions',
                      showActionbutton: transactions.isNotEmpty,
                      onPressed: onViewAllTransactions,
                    ),
                    const SizedBox(height: MSizes.sm),

                    /// Recent Transactions List
                    if (recent.isEmpty)
                      const MEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'No transactions yet',
                        subtitle: 'Tap + to add your first income or expense',
                      )
                    else
                      Builder(
                        builder: (context) {
                          final isDark = MHelperFunctions.isDarkMode(context);
                          return Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color:
                                  isDark ? MColors.cardDark : MColors.cardLight,
                              borderRadius:
                                  BorderRadius.circular(MSizes.borderRadiusLg),
                              border: Border.all(
                                color: isDark
                                    ? MColors.darkBorder
                                    : MColors.lightBorder,
                                width: 1.0,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(MSizes.borderRadiusLg),
                              child: Column(
                                children: [
                                  for (var i = 0; i < recent.length; i++) ...[
                                    if (i > 0)
                                      Divider(
                                        height: 1,
                                        thickness: 0.8,
                                        color: isDark
                                            ? MColors.darkDivider
                                            : MColors.lightDivider,
                                      ),
                                    _RecentTransactionRow(
                                      transaction: recent[i],
                                      onTap: () {
                                        showTransactionDetailSheet(
                                          context,
                                          recent[i],
                                        );
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RecentTransactionRow extends StatelessWidget {
  const _RecentTransactionRow({
    required this.transaction,
    required this.onTap,
  });

  final TransactionModel transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final categoryColor = Color(transaction.category.color);
    final isIncome = transaction.type == TransactionType.income;
    final dateStr = MHelperFunctions.formatDateHeader(transaction.dateTime);
    final timeStr = MHelperFunctions.formatTime(transaction.dateTime);
    final subtitleText = transaction.note.trim().isNotEmpty
        ? '${transaction.note.trim()} • $dateStr'
        : '$dateStr, $timeStr';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MSizes.md,
            vertical: 12.0,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  getCategoryIcon(transaction.category.iconIndex),
                  color: categoryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      transaction.category.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? MColors.darkInkTertiary
                                : MColors.lightInkSecondary,
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                MoneyFormat.signed(
                  transaction.amount,
                  symbol,
                  isIncome: isIncome,
                ),
                style: MoneyFormat.tabularStyle(
                  TextStyle(
                    fontSize: 14,
                    color: isIncome ? MColors.incomeGreen : MColors.expenseRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
