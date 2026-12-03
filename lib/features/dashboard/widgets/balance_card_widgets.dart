import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/utils/money_format.dart';

enum BalanceCardPeriod { allTime, thisMonth }

class SummaryMetric extends StatelessWidget {
  const SummaryMetric({
    super.key,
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

class BalancePeriodToggle extends StatelessWidget {
  const BalancePeriodToggle({
    super.key,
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
