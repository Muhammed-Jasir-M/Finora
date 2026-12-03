import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/data/models/transaction/transaction_model.dart';
import 'package:finora/core/utils/transaction_filters.dart';

class CategoryBreakdownItem {
  const CategoryBreakdownItem({
    required this.category,
    required this.title,
    required this.color,
    required this.amount,
    required this.percentage,
    this.comparisonTrend,
    this.isPositiveTrend,
  });

  final CategoryModel category;
  final String title;
  final int color;
  final double amount;
  final double percentage;
  final String? comparisonTrend;
  final bool? isPositiveTrend;
}

class TrendPoint {
  const TrendPoint({
    required this.label,
    required this.income,
    required this.expense,
  });

  final String label;
  final double income;
  final double expense;
}

class StatsHelpers {
  StatsHelpers._();

  static List<TransactionModel> filterByPeriod(
    List<TransactionModel> transactions,
    TransactionFilters periodFilters,
  ) {
    return periodFilters.periodOnly().applyDateOnly(transactions);
  }

  static double sumAmount(List<TransactionModel> transactions) {
    return transactions.fold(0.0, (sum, item) => sum + item.amount);
  }

  static List<CategoryBreakdownItem> groupByCategory(
    List<TransactionModel> transactions, {
    List<TransactionModel>? previousTransactions,
    String? previousPeriodLabel = 'last month',
  }) {
    if (transactions.isEmpty) {
      return [];
    }

    final categoryMap = <String, ({double amount, CategoryModel category})>{};
    for (final transaction in transactions) {
      final title = transaction.category.title;
      final existing = categoryMap[title];
      if (existing == null) {
        categoryMap[title] = (
          amount: transaction.amount,
          category: transaction.category,
        );
      } else {
        categoryMap[title] = (
          amount: existing.amount + transaction.amount,
          category: existing.category,
        );
      }
    }

    final prevCategoryMap = <String, double>{};
    if (previousTransactions != null && previousTransactions.isNotEmpty) {
      for (final t in previousTransactions) {
        final title = t.category.title;
        prevCategoryMap[title] = (prevCategoryMap[title] ?? 0.0) + t.amount;
      }
    }

    final total = sumAmount(transactions);
    final items = categoryMap.entries.map((entry) {
      final amount = entry.value.amount;
      final percentage = total > 0 ? (amount / total) * 100 : 0.0;
      final category = entry.value.category;

      String? comparisonTrend;
      bool? isPositiveTrend;

      if (previousTransactions != null) {
        final prevAmount = prevCategoryMap[entry.key];
        if (prevAmount != null && prevAmount > 0) {
          final diff = amount - prevAmount;
          final percent = ((diff / prevAmount) * 100).round().abs();
          if (diff < 0) {
            comparisonTrend = '$percent% less than $previousPeriodLabel';
            isPositiveTrend = true;
          } else if (diff > 0) {
            comparisonTrend = '+$percent% vs $previousPeriodLabel';
            isPositiveTrend = false;
          } else {
            comparisonTrend = 'Same as $previousPeriodLabel';
            isPositiveTrend = null;
          }
        } else if (amount > 0) {
          comparisonTrend = 'New this period';
          isPositiveTrend = null;
        }
      }

      return CategoryBreakdownItem(
        category: category,
        title: entry.key,
        color: category.color,
        amount: amount,
        percentage: percentage,
        comparisonTrend: comparisonTrend,
        isPositiveTrend: isPositiveTrend,
      );
    }).toList();

    items.sort((a, b) => b.amount.compareTo(a.amount));
    return items;
  }

  static List<TrendPoint> groupTrend(
    List<TransactionModel> transactions,
    TransactionFilters periodFilters,
  ) {
    return switch (periodFilters.dateFilter) {
      TransactionDateFilter.all => _groupByMonth(transactions),
      TransactionDateFilter.thisWeek => _groupByDay(transactions),
      TransactionDateFilter.customMonth => _groupByDay(transactions),
      TransactionDateFilter.customRange =>
        _groupByDayOrMonth(transactions, periodFilters),
    };
  }

  static List<TrendPoint> _groupByDayOrMonth(
    List<TransactionModel> transactions,
    TransactionFilters periodFilters,
  ) {
    final start = periodFilters.rangeStart;
    final end = periodFilters.rangeEnd;
    if (start == null || end == null) {
      return _groupByDay(transactions);
    }

    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final daySpan = endDay.difference(startDay).inDays;
    if (daySpan > 60) {
      return _groupByMonth(transactions);
    }
    return _groupByDay(transactions);
  }

  static List<TrendPoint> groupByMonth(List<TransactionModel> transactions) {
    return _groupByMonth(transactions);
  }

  static List<TrendPoint> _groupByMonth(
    List<TransactionModel> transactions,
  ) {
    final incomeByMonth = <String, double>{};
    final expenseByMonth = <String, double>{};

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.transfer) continue;
      final key =
          '${transaction.dateTime.year}-${transaction.dateTime.month.toString().padLeft(2, '0')}';
      final map = switch (transaction.type) {
        TransactionType.income => incomeByMonth,
        TransactionType.expense => expenseByMonth,
        TransactionType.transfer => null,
      };
      if (map == null) continue;
      map.update(
        key,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    final months = <String>{
      ...incomeByMonth.keys,
      ...expenseByMonth.keys,
    }.toList()
      ..sort();

    return months.map((month) {
      final parts = month.split('-');
      final year = int.parse(parts[0]);
      final monthNumber = int.parse(parts[1]);
      return TrendPoint(
        label: '$monthNumber/$year',
        income: incomeByMonth[month] ?? 0,
        expense: expenseByMonth[month] ?? 0,
      );
    }).toList();
  }

  static List<TrendPoint> _groupByDay(List<TransactionModel> transactions) {
    final incomeByDay = <DateTime, double>{};
    final expenseByDay = <DateTime, double>{};

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.transfer) continue;
      final day = DateTime(
        transaction.dateTime.year,
        transaction.dateTime.month,
        transaction.dateTime.day,
      );
      final map = switch (transaction.type) {
        TransactionType.income => incomeByDay,
        TransactionType.expense => expenseByDay,
        TransactionType.transfer => null,
      };
      if (map == null) continue;
      map.update(
        day,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    final days = <DateTime>{
      ...incomeByDay.keys,
      ...expenseByDay.keys,
    }.toList()
      ..sort();

    return days.map((day) {
      return TrendPoint(
        label: '${day.day}/${day.month}',
        income: incomeByDay[day] ?? 0,
        expense: expenseByDay[day] ?? 0,
      );
    }).toList();
  }
}
