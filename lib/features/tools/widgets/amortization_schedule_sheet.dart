import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/currency/currency_scope.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/core/utils/money_format.dart';
import 'package:finora/features/tools/utils/financial_formulas.dart';
import 'package:finora/shared/widgets/sheet_header.dart';

/// Displays a year-by-year breakdown table in a modal bottom sheet.
Future<void> showYearlyScheduleSheet({
  required BuildContext context,
  required String title,
  required String subtitle,
  required String primaryColumnLabel,
  required String secondaryColumnLabel,
  required String balanceColumnLabel,
  required Color primaryColor,
  required Color secondaryColor,
  required List<YearlyScheduleRow> rows,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetCtx) {
      return _YearlyScheduleSheetContent(
        title: title,
        subtitle: subtitle,
        primaryColumnLabel: primaryColumnLabel,
        secondaryColumnLabel: secondaryColumnLabel,
        balanceColumnLabel: balanceColumnLabel,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        rows: rows,
      );
    },
  );
}

class _YearlyScheduleSheetContent extends StatelessWidget {
  const _YearlyScheduleSheetContent({
    required this.title,
    required this.subtitle,
    required this.primaryColumnLabel,
    required this.secondaryColumnLabel,
    required this.balanceColumnLabel,
    required this.primaryColor,
    required this.secondaryColor,
    required this.rows,
  });

  final String title;
  final String subtitle;
  final String primaryColumnLabel;
  final String secondaryColumnLabel;
  final String balanceColumnLabel;
  final Color primaryColor;
  final Color secondaryColor;
  final List<YearlyScheduleRow> rows;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final currencySymbol = CurrencyScope.of(context);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final headerBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MSizes.md,
                MSizes.sm,
                MSizes.md,
                MSizes.sm,
              ),
              child: MSheetHeader(
                icon: Icons.table_chart_outlined,
                title: title,
                subtitle: subtitle,
                accentColor: primaryColor,
                showDivider: false,
              ),
            ),

            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: MSizes.md,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: headerBg,
                border: Border.symmetric(
                  horizontal: BorderSide(color: borderColor, width: 0.7),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      'YR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: isDark
                            ? MColors.darkInkTertiary
                            : MColors.lightInkTertiary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      primaryColumnLabel.toUpperCase(),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: primaryColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      secondaryColumnLabel.toUpperCase(),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: secondaryColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      balanceColumnLabel.toUpperCase(),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: isDark
                            ? MColors.darkInkTertiary
                            : MColors.lightInkTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Rows List
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Enter valid parameters to view schedule.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? MColors.darkInkSecondary
                        : MColors.lightInkSecondary,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    thickness: 0.5,
                    color: isDark ? MColors.darkDivider : MColors.lightDivider,
                  ),
                  itemBuilder: (_, index) {
                    final row = rows[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MSizes.md,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            child: Text(
                              'Y${row.year}',
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? MColors.darkInkSecondary
                                    : MColors.lightInkSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              MoneyFormat.compact(
                                row.primaryAmount,
                                currencySymbol,
                              ),
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              MoneyFormat.compact(
                                row.secondaryAmount,
                                currencySymbol,
                              ),
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: secondaryColor,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              MoneyFormat.compact(
                                row.endingBalance,
                                currencySymbol,
                              ),
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontFamily: 'Lato',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
