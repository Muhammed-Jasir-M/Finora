import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/transaction_filters.dart';
import 'package:finora/shared/widgets/month_picker_sheet.dart';

class DateFilterPickers {
  DateFilterPickers._();

  static String monthLabel(DateTime month) {
    return DateFormat('MMM yyyy').format(month);
  }

  static String rangeLabel(DateTime? start, DateTime? end) {
    if (start == null || end == null) {
      return 'Pick range';
    }
    final startText = DateFormat('d MMM yyyy').format(start);
    final endText = DateFormat('d MMM yyyy').format(end);
    return '$startText – $endText';
  }

  static String periodChipLabel(TransactionFilters filters) {
    return switch (filters.dateFilter) {
      TransactionDateFilter.all => 'All time',
      TransactionDateFilter.thisWeek => 'This week',
      TransactionDateFilter.customMonth => filters.customMonth == null
          ? 'Custom month'
          : monthLabel(filters.customMonth!),
      TransactionDateFilter.customRange => rangeLabel(
          filters.rangeStart,
          filters.rangeEnd,
        ),
    };
  }

  static Future<TransactionFilters?> pickCustomMonth(
    BuildContext context,
    TransactionFilters current,
  ) async {
    final picked = await showMonthPickerSheet(
      context: context,
      initialMonth: current.customMonth ?? DateTime.now(),
    );
    if (picked == null) return null;

    return current.copyWith(
      dateFilter: TransactionDateFilter.customMonth,
      customMonth: DateTime(picked.year, picked.month),
      clearRange: true,
    );
  }

  static Future<TransactionFilters?> pickCustomRange(
    BuildContext context,
    TransactionFilters current,
  ) async {
    final initialRange =
        current.rangeStart != null && current.rangeEnd != null
            ? DateTimeRange(start: current.rangeStart!, end: current.rangeEnd!)
            : null;

    final isDark = MHelperFunctions.isDarkMode(context);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: initialRange,
      helpText: 'Select date range',
      builder: (ctx, child) {
        final baseTheme = Theme.of(ctx);
        return Theme(
          data: baseTheme.copyWith(
            colorScheme: baseTheme.colorScheme.copyWith(
              primary: MColors.primary,
              onPrimary: Colors.white,
              surface: isDark ? MColors.cardDark : MColors.cardLight,
              primaryContainer: MColors.primary.withValues(alpha: 0.16),
              onPrimaryContainer:
                  isDark ? MColors.white : MColors.lightInkPrimary,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null) return null;

    return current.copyWith(
      dateFilter: TransactionDateFilter.customRange,
      rangeStart: picked.start,
      rangeEnd: picked.end,
      clearCustomMonth: true,
    );
  }
}
