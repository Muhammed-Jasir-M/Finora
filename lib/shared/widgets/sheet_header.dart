import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';

/// Unified top header for modal bottom sheets:
/// centered drag handle + optional tinted icon badge + title + optional subtitle + horizontal divider.
class MSheetHeader extends StatelessWidget {
  const MSheetHeader({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.accentColor,
    this.trailing,
    this.showDivider = true,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final Color? accentColor;
  final Widget? trailing;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;
    final dividerColor = isDark ? MColors.darkDivider : MColors.lightDivider;
    final inkSecondary =
        isDark ? MColors.darkInkSecondary : MColors.lightInkSecondary;
    final accent = accentColor ?? MColors.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        Container(
          width: 38,
          height: 4,
          decoration: BoxDecoration(
            color: borderColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            MSizes.md,
            MSizes.md,
            MSizes.md,
            MSizes.sm + 4,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
                const SizedBox(width: MSizes.sm + 4),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: inkSecondary,
                              fontSize: 12.5,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 0.8,
            color: dividerColor,
          ),
      ],
    );
  }
}
