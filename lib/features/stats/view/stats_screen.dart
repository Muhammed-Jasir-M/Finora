import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/stats/utils/stats_helpers.dart';
import 'package:finora/features/stats/widgets/category_breakdown_section.dart';
import 'package:finora/features/stats/widgets/stats_insights_card.dart';
import 'package:finora/features/stats/widgets/stats_summary_row.dart';
import 'package:finora/features/stats/widgets/stats_trend_chart.dart';
import 'package:finora/features/stats/widgets/year_in_review_card.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/empty_state.dart';
import 'package:finora/shared/widgets/period_filter_section.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({
    super.key,
    this.onOpenTransactions,
  });

  final void Function(TransactionFilters filters)? onOpenTransactions;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late TransactionFilters _periodFilters;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _periodFilters = TransactionFilters(
      dateFilter: TransactionDateFilter.customMonth,
      customMonth: DateTime(now.year, now.month),
    );
  }

  void _openCategoryTransactions(
    CategoryBreakdownItem item,
    TransactionType type,
  ) {
    widget.onOpenTransactions?.call(
      _periodFilters.copyWith(
        type: type,
        category: item.category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(context, title: 'Stats'),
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

          final periodTransactions =
              StatsHelpers.filterByPeriod(transactions, _periodFilters);
          final incomeTransactions = periodTransactions
              .where((t) => t.type == TransactionType.income)
              .toList();
          final expenseTransactions = periodTransactions
              .where((t) => t.type == TransactionType.expense)
              .toList();

          final totalIncome = StatsHelpers.sumAmount(incomeTransactions);
          final totalExpense = StatsHelpers.sumAmount(expenseTransactions);
          final hasTransactions = transactions.isNotEmpty;

          if (!hasTransactions) {
            return RefreshIndicator(
              color: MColors.primary,
              onRefresh: () async {
                HapticFeedback.lightImpact();
                context.read<TransactionBloc>().add(LoadTransaction());
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.all(MSizes.defaultSpace),
                        child: MEmptyState(
                          icon: Icons.bar_chart_outlined,
                          title: 'No stats to show',
                          subtitle:
                              'Add transactions to see charts and category breakdowns',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Calculate previous period for comparison
          List<TransactionModel>? prevExpenseTransactions;
          List<TransactionModel>? prevIncomeTransactions;
          String? prevPeriodLabel;

          final now = DateTime.now();
          final currentMonth =
              _periodFilters.customMonth ?? DateTime(now.year, now.month);
          final prevMonth = DateTime(currentMonth.year, currentMonth.month - 1);
          final prevFilters = TransactionFilters(
            dateFilter: TransactionDateFilter.customMonth,
            customMonth: prevMonth,
          );
          final prevAll =
              StatsHelpers.filterByPeriod(transactions, prevFilters);
          prevExpenseTransactions =
              prevAll.where((t) => t.type == TransactionType.expense).toList();
          prevIncomeTransactions =
              prevAll.where((t) => t.type == TransactionType.income).toList();
          prevPeriodLabel = DateFormat('MMM').format(prevMonth);

          return RefreshIndicator(
            color: MColors.primary,
            onRefresh: () async {
              HapticFeedback.lightImpact();
              context.read<TransactionBloc>().add(LoadTransaction());
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                MSizes.defaultSpace,
                MSizes.sm,
                MSizes.defaultSpace,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PeriodFilterSection(
                    filters: _periodFilters,
                    compact: true,
                    onChanged: (filters) =>
                        setState(() => _periodFilters = filters.periodOnly()),
                  ),
                  const SizedBox(height: MSizes.md),
                  StatsSummaryRow(
                    totalIncome: totalIncome,
                    totalExpense: totalExpense,
                    net: totalIncome - totalExpense,
                  ),
                  if (expenseTransactions.isNotEmpty) ...[
                    const SizedBox(height: MSizes.md),
                    StatsInsightsCard(
                      expenseTransactions: expenseTransactions,
                      previousExpenseTransactions: prevExpenseTransactions,
                      previousPeriodLabel: prevPeriodLabel,
                      onCategoryTap: widget.onOpenTransactions == null
                          ? null
                          : (item) => _openCategoryTransactions(
                                item,
                                TransactionType.expense,
                              ),
                    ),
                  ],
                  const SizedBox(height: MSizes.md),
                  YearInReviewCard(
                    transactions: transactions,
                    periodFilters: _periodFilters,
                  ),
                  const SizedBox(height: MSizes.md),
                  CategoryBreakdownSection(
                    title: 'Expense by category',
                    transactions: expenseTransactions,
                    previousTransactions: prevExpenseTransactions,
                    previousPeriodLabel: prevPeriodLabel,
                    accentColor: Colors.red,
                    emptyMessage: 'Add an expense to see breakdown',
                    onCategoryTap: widget.onOpenTransactions == null
                        ? null
                        : (item) => _openCategoryTransactions(
                              item,
                              TransactionType.expense,
                            ),
                  ),
                  const SizedBox(height: MSizes.md),
                  CategoryBreakdownSection(
                    title: 'Income by category',
                    transactions: incomeTransactions,
                    previousTransactions: prevIncomeTransactions,
                    previousPeriodLabel: prevPeriodLabel,
                    accentColor: Colors.green,
                    emptyMessage: 'Add income to see breakdown',
                    onCategoryTap: widget.onOpenTransactions == null
                        ? null
                        : (item) => _openCategoryTransactions(
                              item,
                              TransactionType.income,
                            ),
                  ),
                  const SizedBox(height: MSizes.md),
                  StatsTrendChart(
                    transactions: periodTransactions,
                    periodFilters: _periodFilters,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
