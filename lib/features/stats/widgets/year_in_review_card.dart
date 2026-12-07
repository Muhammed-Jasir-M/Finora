import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/goal/savings_goal_model.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/goals/bloc/goal_bloc.dart';

class YearInReviewSummary {
  const YearInReviewSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.totalSaved,
    required this.highestSpendMonthLabel,
    required this.highestSpendAmount,
    required this.completedGoalsCount,
  });

  final double totalIncome;
  final double totalExpense;
  final double totalSaved;
  final String? highestSpendMonthLabel;
  final double highestSpendAmount;
  final int completedGoalsCount;

  static YearInReviewSummary compute({
    required List<TransactionModel> transactions,
    required List<SavingsGoalModel> goals,
    required int year,
    DateTime? rangeStart,
    DateTime? rangeEnd,
  }) {
    final filtered = transactions.where((t) {
      if (rangeStart != null && rangeEnd != null) {
        final d = DateTime(t.dateTime.year, t.dateTime.month, t.dateTime.day);
        final s = DateTime(rangeStart.year, rangeStart.month, rangeStart.day);
        final e = DateTime(rangeEnd.year, rangeEnd.month, rangeEnd.day);
        return !d.isBefore(s) && !d.isAfter(e);
      }
      return t.dateTime.year == year;
    });

    double income = 0;
    double expense = 0;
    final monthlyExpense = <int, double>{};

    for (final tx in filtered) {
      if (tx.type == TransactionType.income) {
        income += tx.amount;
      } else if (tx.type == TransactionType.expense) {
        expense += tx.amount;
        monthlyExpense.update(
          tx.dateTime.month,
          (v) => v + tx.amount,
          ifAbsent: () => tx.amount,
        );
      }
    }

    String? topMonthLabel;
    double topMonthAmount = 0;
    for (final entry in monthlyExpense.entries) {
      if (entry.value > topMonthAmount) {
        topMonthAmount = entry.value;
        topMonthLabel = DateFormat('MMM').format(DateTime(year, entry.key));
      }
    }

    final completedGoals = goals
        .where((g) => g.isCompleted || g.savedAmount >= g.targetAmount)
        .length;

    return YearInReviewSummary(
      totalIncome: income,
      totalExpense: expense,
      totalSaved: income - expense,
      highestSpendMonthLabel: topMonthLabel,
      highestSpendAmount: topMonthAmount,
      completedGoalsCount: completedGoals,
    );
  }
}

class YearInReviewCard extends StatefulWidget {
  const YearInReviewCard({
    super.key,
    required this.transactions,
    required this.periodFilters,
  });

  final List<TransactionModel> transactions;
  final TransactionFilters periodFilters;

  @override
  State<YearInReviewCard> createState() => _YearInReviewCardState();
}

class _YearInReviewCardState extends State<YearInReviewCard> {
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    _selectedYear =
        widget.periodFilters.customMonth?.year ?? DateTime.now().year;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;

    final isCustomRange =
        widget.periodFilters.dateFilter == TransactionDateFilter.customRange &&
            widget.periodFilters.rangeStart != null &&
            widget.periodFilters.rangeEnd != null;

    final goalState = context.watch<GoalBloc>().state;
    final goals =
        goalState is GoalLoaded ? goalState.goals : const <SavingsGoalModel>[];

    final summary = YearInReviewSummary.compute(
      transactions: widget.transactions,
      goals: goals,
      year: _selectedYear,
      rangeStart: isCustomRange ? widget.periodFilters.rangeStart : null,
      rangeEnd: isCustomRange ? widget.periodFilters.rangeEnd : null,
    );

    final savedColor =
        summary.totalSaved >= 0 ? MColors.incomeGreen : MColors.expenseRed;
    final savedText = summary.totalSaved < 0
        ? '-${MoneyFormat.amount(summary.totalSaved.abs(), symbol)}'
        : MoneyFormat.amount(summary.totalSaved, symbol);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(MSizes.md),
      decoration: BoxDecoration(
        color: isDark ? MColors.cardDark : MColors.cardLight,
        borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
        border: Border.all(
          color: isDark
              ? MColors.outline.withValues(alpha: 0.20)
              : MColors.outline.withValues(alpha: 0.35),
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
                      color: MColors.secondary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: MColors.secondary,
                    ),
                  ),
                  const SizedBox(width: MSizes.sm),
                  Text(
                    isCustomRange ? 'Range Summary' : 'Year in Review',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (!isCustomRange)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      onPressed: () => setState(() => _selectedYear--),
                    ),
                    Text(
                      '$_selectedYear',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                      onPressed: _selectedYear >= DateTime.now().year
                          ? null
                          : () => setState(() => _selectedYear++),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: MSizes.sm + 2),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = MSizes.sm;
              final itemWidth = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  _MetricTile(
                    width: itemWidth,
                    isDark: isDark,
                    label: 'Total Saved',
                    value: savedText,
                    valueColor: savedColor,
                    inkSecondary: inkSecondary,
                  ),
                  _MetricTile(
                    width: itemWidth,
                    isDark: isDark,
                    label: 'Highest-Spend Month',
                    value: summary.highestSpendMonthLabel != null
                        ? '${summary.highestSpendMonthLabel} (${MoneyFormat.amount(summary.highestSpendAmount, symbol, decimals: 0)})'
                        : 'No expenses',
                    inkSecondary: inkSecondary,
                  ),
                  _MetricTile(
                    width: itemWidth,
                    isDark: isDark,
                    label: 'Net Worth Growth',
                    value: summary.totalSaved >= 0
                        ? '+${MoneyFormat.amount(summary.totalSaved, symbol)}'
                        : savedText,
                    valueColor: savedColor,
                    inkSecondary: inkSecondary,
                  ),
                  _MetricTile(
                    width: itemWidth,
                    isDark: isDark,
                    label: 'Goals Completed',
                    value: '${summary.completedGoalsCount}',
                    valueColor: MColors.primary,
                    inkSecondary: inkSecondary,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.width,
    required this.isDark,
    required this.label,
    required this.value,
    this.valueColor,
    required this.inkSecondary,
  });

  final double width;
  final bool isDark;
  final String label;
  final String value;
  final Color? valueColor;
  final Color inkSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle,
        borderRadius: BorderRadius.circular(MSizes.borderRadiusLg),
        border: Border.all(
          color: isDark ? MColors.darkBorder : MColors.lightDivider,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: inkSecondary,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: MoneyFormat.tabularStyle(
              Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
