import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';

class TransactionTypeChip extends StatelessWidget {
  const TransactionTypeChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final baseColor =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final unselectedBorder = isDark ? MColors.darkBorder : MColors.lightBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : baseColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : unselectedBorder,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isSelected
                        ? color
                        : (isDark
                            ? MColors.darkInkPrimary
                            : MColors.lightInkPrimary),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class SpendingGuardBanner extends StatelessWidget {
  const SpendingGuardBanner({
    super.key,
    required this.isOverLimit,
    required this.isDark,
    required this.message,
  });

  final bool isOverLimit;
  final bool isDark;
  final String message;

  @override
  Widget build(BuildContext context) {
    final borderColor = isOverLimit ? MColors.expenseRed : MColors.secondary;
    final bgColor = borderColor.withValues(alpha: isDark ? 0.12 : 0.08);
    final icon =
        isOverLimit ? Icons.warning_amber_rounded : Icons.info_outline_rounded;
    final textColor = isOverLimit
        ? (isDark ? const Color(0xFFFF8A80) : MColors.expenseRed)
        : (isDark ? const Color(0xFFFFD54F) : MColors.secondary);

    return Container(
      margin: const EdgeInsets.only(top: MSizes.sm),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.5),
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 16, color: borderColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: textColor,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
