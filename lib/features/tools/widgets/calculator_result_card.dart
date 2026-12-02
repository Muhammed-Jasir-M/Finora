import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';

class CalculatorBreakdownItem {
  const CalculatorBreakdownItem({
    required this.label,
    required this.formattedAmount,
    required this.color,
    required this.percentage,
    required this.value,
  });

  final String label;
  final String formattedAmount;
  final Color color;
  final double percentage;
  final double value;
}

/// An editorial summary card presenting calculation results, key metrics,
/// side-by-side stat chips, and an interactive fl_chart donut breakdown.
class CalculatorResultCard extends StatelessWidget {
  const CalculatorResultCard({
    super.key,
    required this.primaryLabel,
    required this.primaryValue,
    this.primarySubtext,
    required this.breakdownItems,
    this.centerChartLabel,
    this.onViewSchedule,
    this.scheduleButtonLabel = 'View Yearly Schedule',
  });

  final String primaryLabel;
  final String primaryValue;
  final String? primarySubtext;
  final List<CalculatorBreakdownItem> breakdownItems;
  final String? centerChartLabel;
  final VoidCallback? onViewSchedule;
  final String scheduleButtonLabel;

  void _copySummary(BuildContext context) {
    HapticFeedback.mediumImpact();
    final buffer = StringBuffer();
    buffer.writeln('$primaryLabel: $primaryValue');
    if (primarySubtext != null) {
      buffer.writeln('($primarySubtext)');
    }
    buffer.writeln('\nBreakdown:');
    for (final item in breakdownItems) {
      buffer.writeln(
          '• ${item.label}: ${item.formattedAmount} (${item.percentage.toStringAsFixed(1)}%)');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Calculation summary copied to clipboard'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final cardBg = isDark ? MColors.cardDark : MColors.cardLight;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final subtleBg =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;

    final totalValue =
        breakdownItems.fold(0.0, (acc, item) => acc + item.value);

    final sections = breakdownItems.map((item) {
      final val = totalValue > 0 ? item.value : 1.0;
      return PieChartSectionData(
        value: val,
        color: item.color,
        radius: 16,
        showTitle: false,
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(MSizes.md),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Primary Metric Header with Copy button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                primaryLabel.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: isDark
                      ? MColors.darkInkTertiary
                      : MColors.lightInkTertiary,
                ),
              ),
              InkWell(
                onTap: () => _copySummary(context),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: subtleBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor, width: 0.6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.copy_rounded,
                        size: 12,
                        color: isDark
                            ? MColors.darkInkSecondary
                            : MColors.lightInkSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? MColors.darkInkSecondary
                              : MColors.lightInkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Hero Value + Subtext Pill
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  primaryValue,
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.4,
                    color: isDark
                        ? MColors.darkInkPrimary
                        : MColors.lightInkPrimary,
                  ),
                ),
                if (primarySubtext != null) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: MColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      primarySubtext!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: MColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Donut Chart + Side-by-Side Stat Chips
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Donut Chart
              SizedBox(
                width: 102,
                height: 102,
                child: RepaintBoundary(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sections: sections,
                          centerSpaceRadius: 33,
                          sectionsSpace: 2.5,
                          startDegreeOffset: -90,
                        ),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                      ),
                      if (centerChartLabel != null)
                        Text(
                          centerChartLabel!,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? MColors.darkInkSecondary
                                : MColors.lightInkSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Stat Chips Column
              Expanded(
                child: Column(
                  children: breakdownItems.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: subtleBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: borderColor, width: 0.6),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: isDark
                                              ? MColors.darkInkSecondary
                                              : MColors.lightInkSecondary,
                                        ),
                                      ),
                                      Text(
                                        '${item.percentage.toStringAsFixed(1)}%',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: item.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.formattedAmount,
                                    style: const TextStyle(
                                      fontFamily: 'Lato',
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),

          // Optional Yearly Schedule Button
          if (onViewSchedule != null) ...[
            const SizedBox(height: 8),
            Divider(
              height: 1,
              thickness: 0.6,
              color: isDark ? MColors.darkDivider : MColors.lightDivider,
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                onViewSchedule!();
              },
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.table_rows_rounded,
                      size: 16,
                      color: MColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      scheduleButtonLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: MColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: MColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
