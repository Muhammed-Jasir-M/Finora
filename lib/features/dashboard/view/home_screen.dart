import 'package:material_ui/material_ui.dart';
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
import 'package:finora/features/accounts/bloc/account_bloc.dart';
import 'package:finora/features/accounts/view/manage_accounts_screen.dart';
import 'package:finora/features/accounts/view/widgets/account_balance_strip.dart';
import 'package:finora/features/budgets/bloc/budget_bloc.dart';
import 'package:finora/features/budgets/widgets/budget_progress_loader.dart';
import 'package:finora/features/dashboard/widgets/gradient_card.dart';
import 'package:finora/features/dashboard/widgets/home_appbar.dart';
import 'package:finora/features/goals/view/widgets/goals_dashboard_card.dart';
import 'package:finora/features/recurring/bloc/recurring_bloc.dart';
import 'package:finora/features/recurring/widgets/upcoming_bills_card.dart';
import 'package:finora/features/debts/widgets/debts_dashboard_card.dart';
import 'package:finora/features/settings/view/manage_categories_screen.dart';
import 'package:finora/features/settings/view/settings_screen.dart';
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
            const ManageAccountsScreen(),
          );
        },
        tooltip: 'Accounts',
        icon: const Icon(Icons.account_balance_wallet_outlined),
      ),
      IconButton(
        onPressed: onOpenCategories ??
            () {
              MHelperFunctions.navigateToScreen(
                context,
                const ManageCategoriesScreen(),
              );
            },
        tooltip: 'Categories',
        icon: const Icon(Icons.category_outlined),
      ),
      IconButton(
        onPressed: () {
          MHelperFunctions.navigateToScreen(
            context,
            const SettingsScreen(),
          );
        },
        tooltip: 'Settings',
        icon: const Icon(Icons.settings_outlined),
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
                    BlocBuilder<AccountBloc, AccountState>(
                      builder: (context, accountState) {
                        final initialBalanceTotal = accountState is AccountLoaded
                            ? accountState.accounts.fold<double>(
                                0.0,
                                (sum, a) => sum + a.initialBalance,
                              )
                            : 0.0;
                        return MGradientBalanceCard(
                          transactions: transactions,
                          initialBalanceTotal: initialBalanceTotal,
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    const AccountBalanceStrip(),
                    const SizedBox(height: 20),

                    const UpcomingBillsCard(),

                    const DebtsDashboardCard(),

                    const GoalsDashboardCard(),
                    const SizedBox(height: 20),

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
    final isTransfer = transaction.type == TransactionType.transfer;
    final isIncome = transaction.type == TransactionType.income;
    final dateStr = MHelperFunctions.formatDateHeader(transaction.dateTime);
    final timeStr = MHelperFunctions.formatTime(transaction.dateTime);

    String titleText = transaction.category.title;
    if (isTransfer) {
      final accountState = context.watch<AccountBloc>().state;
      if (accountState is AccountLoaded) {
        final fromName = accountState.accounts
            .where((a) =>
                a.id ==
                (transaction.accountId ?? accountState.defaultAccountId))
            .firstOrNull
            ?.name;
        final toName = accountState.accounts
            .where((a) => a.id == transaction.toAccountId)
            .firstOrNull
            ?.name;
        if (fromName != null && toName != null) {
          titleText = '$fromName → $toName';
        } else {
          titleText = 'Transfer';
        }
      } else {
        titleText = 'Transfer';
      }
    }

    final subtitleText = transaction.note.trim().isNotEmpty
        ? '${transaction.note.trim()} • $dateStr'
        : '$dateStr, $timeStr';

    final iconBg = isTransfer
        ? MColors.primary.withValues(alpha: 0.16)
        : categoryColor.withValues(alpha: 0.16);
    final amountColor = isTransfer
        ? MColors.primary
        : (isIncome ? MColors.incomeGreen : MColors.expenseRed);
    final amountText = isTransfer
        ? MoneyFormat.amount(transaction.amount, symbol)
        : MoneyFormat.signed(transaction.amount, symbol, isIncome: isIncome);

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
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isTransfer
                      ? Icons.swap_horiz_rounded
                      : getCategoryIcon(transaction.category.iconIndex),
                  color: isTransfer ? MColors.primary : categoryColor,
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
                      titleText,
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
                amountText,
                style: MoneyFormat.tabularStyle(
                  TextStyle(
                    fontSize: 14,
                    color: amountColor,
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
