import 'package:material_ui/material_ui.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/stats/utils/stats_helpers.dart';
import 'package:finora/features/transactions/utils/transaction_filters.dart';

enum BalanceCardPeriod { allTime, thisMonth }

class MGradientBalanceCard extends StatefulWidget {
  const MGradientBalanceCard({
    super.key,
    required this.transactions,
  });

  final List<TransactionModel> transactions;

  @override
  State<MGradientBalanceCard> createState() => _MGradientBalanceCardState();
}

class _MGradientBalanceCardState extends State<MGradientBalanceCard> {
  BalanceCardPeriod _period = BalanceCardPeriod.allTime;

  TransactionFilters get _thisMonthFilters {
    final now = DateTime.now();
    return TransactionFilters(
      dateFilter: TransactionDateFilter.customMonth,
      customMonth: DateTime(now.year, now.month),
    );
  }

  List<TransactionModel> get _filteredTransactions {
    if (_period == BalanceCardPeriod.allTime) {
      return widget.transactions;
    }
    return StatsHelpers.filterByPeriod(
      widget.transactions,
      _thisMonthFilters,
    );
  }

  ({double income, double expense, double balance}) get _totals {
    double income = 0;
    double expense = 0;

    for (final transaction in _filteredTransactions) {
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
      }
    }

    return (income: income, expense: expense, balance: income - expense);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final symbol = CurrencyScope.of(context);
    final totals = _totals;

    final cardBg = isDark ? MColors.cardDark : MColors.cardLight;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final titleColor = isDark
        ? Colors.white.withValues(alpha: 0.78)
        : MColors.lightInkSecondary;
    final balanceColor = isDark ? Colors.white : MColors.lightInkPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      width: MHelperFunctions.screenWidth(context),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _BalancePeriodToggle(
            period: _period,
            isDark: isDark,
            onChanged: (period) => setState(() => _period = period),
          ),
          const SizedBox(height: MSizes.md),
          Text(
            'Total Balance',
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0.2,
              color: titleColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            MoneyFormat.amount(totals.balance, symbol, withSpace: true),
            style: MoneyFormat.tabularStyle(
              TextStyle(
                fontSize: 34,
                color: balanceColor,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.25)
                  : MColors.lightSurfaceSubtle,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : MColors.lightBorder,
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryMetric(
                  title: 'Income',
                  amount: MoneyFormat.amount(
                    totals.income,
                    symbol,
                    withSpace: true,
                  ),
                  color: isDark ? const Color(0xFF5DB37E) : MColors.incomeGreen,
                  isDark: isDark,
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : MColors.lightDivider,
                ),
                _SummaryMetric(
                  title: 'Expenses',
                  amount: MoneyFormat.amount(
                    totals.expense,
                    symbol,
                    withSpace: true,
                  ),
                  color: isDark ? const Color(0xFFE27B58) : MColors.expenseRed,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.title,
    required this.amount,
    required this.color,
    required this.isDark,
  });

  final String title;
  final String amount;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: isDark
                ? Colors.white.withValues(alpha: 0.65)
                : MColors.lightInkSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: MoneyFormat.tabularStyle(
            TextStyle(
              fontSize: 15,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _BalancePeriodToggle extends StatelessWidget {
  const _BalancePeriodToggle({
    required this.period,
    required this.isDark,
    required this.onChanged,
  });

  final BalanceCardPeriod period;
  final bool isDark;
  final ValueChanged<BalanceCardPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.25)
            : MColors.lightSurfaceSubtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : MColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleChip(
            label: 'All time',
            selected: period == BalanceCardPeriod.allTime,
            isDark: isDark,
            onTap: () => onChanged(BalanceCardPeriod.allTime),
          ),
          _ToggleChip(
            label: 'This month',
            selected: period == BalanceCardPeriod.thisMonth,
            isDark: isDark,
            onTap: () => onChanged(BalanceCardPeriod.thisMonth),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color selectedBg;
    Color selectedText;
    Color unselectedText;

    if (isDark) {
      selectedBg = Colors.white.withValues(alpha: 0.92);
      selectedText = Colors.black;
      unselectedText = Colors.white.withValues(alpha: 0.75);
    } else {
      selectedBg = MColors.cardLight;
      selectedText = MColors.lightInkPrimary;
      unselectedText = MColors.lightInkSecondary;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: selected ? selectedBg : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected && !isDark
                  ? MColors.lightBorder
                  : Colors.transparent,
              width: 0.8,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? selectedText : unselectedText,
            ),
          ),
        ),
      ),
    );
  }
}
