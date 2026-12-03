import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/utils/helper_functions.dart';

class CalcModeToggleChip extends StatelessWidget {
  const CalcModeToggleChip({
    super.key,
    required this.isScientific,
    required this.isDark,
    required this.onToggle,
  });

  final bool isScientific;
  final bool isDark;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isScientific
          ? MColors.primary.withValues(alpha: 0.16)
          : (isDark ? MColors.darkSurfaceSubtle : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isScientific
              ? MColors.primary
              : (isDark ? MColors.darkBorder : MColors.lightBorder),
          width: 0.8,
        ),
      ),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isScientific
                    ? Icons.functions_rounded
                    : Icons.calculate_outlined,
                size: 15,
                color: isScientific
                    ? MColors.primary
                    : (isDark
                        ? MColors.darkInkSecondary
                        : MColors.lightInkSecondary),
              ),
              const SizedBox(width: 6),
              Text(
                isScientific ? 'Scientific (fx)' : 'Standard',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isScientific
                      ? MColors.primary
                      : (isDark
                          ? MColors.darkInkSecondary
                          : MColors.lightInkSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CalcSciChipKey extends StatelessWidget {
  const CalcSciChipKey({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final bg = isDark ? MColors.darkSurfaceSubtle : Colors.white;
    final border = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: border, width: 0.8),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 38,
              alignment: Alignment.center,
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum CalcKeyTier { number, function, operator, destructive, primary }

class CalcKey extends StatelessWidget {
  const CalcKey({
    super.key,
    this.label,
    this.icon,
    required this.onTap,
    this.tier = CalcKeyTier.number,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final CalcKeyTier tier;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    Color bg;
    Color fg;
    BorderSide? side;

    switch (tier) {
      case CalcKeyTier.primary:
        bg = MColors.primary;
        fg = Colors.white;
      case CalcKeyTier.operator:
        bg = MColors.primary.withValues(alpha: isDark ? 0.18 : 0.12);
        fg = MColors.primary;
      case CalcKeyTier.function:
        bg = isDark
            ? MColors.darkSurfaceSubtle
            : MColors.lightBorder.withValues(alpha: 0.55);
        fg = isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary;
      case CalcKeyTier.destructive:
        bg = MColors.expenseRed.withValues(alpha: isDark ? 0.18 : 0.12);
        fg = MColors.expenseRed;
      case CalcKeyTier.number:
        bg = isDark ? MColors.cardDark : Colors.white;
        fg = isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary;
        side = BorderSide(
          color: isDark ? MColors.darkBorder : MColors.lightBorder,
          width: 0.7,
        );
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: side ?? BorderSide.none,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Center(
              child: icon != null
                  ? Icon(icon, size: 22, color: fg)
                  : Text(
                      label!,
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: tier == CalcKeyTier.operator ||
                                tier == CalcKeyTier.primary
                            ? 26
                            : (tier == CalcKeyTier.destructive ||
                                    tier == CalcKeyTier.function
                                ? 20
                                : 24),
                        fontWeight: tier == CalcKeyTier.primary ||
                                tier == CalcKeyTier.operator
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: fg,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
