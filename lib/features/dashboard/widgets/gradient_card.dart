import 'package:material_ui/material_ui.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/features/stats/utils/stats_helpers.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/features/dashboard/widgets/balance_card_widgets.dart';

class MGradientBalanceCard extends StatefulWidget {
  const MGradientBalanceCard({
    super.key,
    required this.transactions,
    this.initialBalanceTotal = 0.0,
  });

  final List<TransactionModel> transactions;
  final double initialBalanceTotal;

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
      } else if (transaction.type == TransactionType.expense) {
        expense += transaction.amount;
      }
    }

    final net = income - expense;
    final balance = _period == BalanceCardPeriod.allTime
        ? widget.initialBalanceTotal + net
        : net;

    return (income: income, expense: expense, balance: balance);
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
          BalancePeriodToggle(
            period: _period,
            isDark: isDark,
            onChanged: (period) => setState(() => _period = period),
          ),
          const SizedBox(height: MSizes.md),
          Text(
            _period == BalanceCardPeriod.allTime
                ? 'Total Balance'
                : 'Monthly Net',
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
                SummaryMetric(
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
                SummaryMetric(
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

