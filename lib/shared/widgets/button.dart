import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';

class MButton extends StatelessWidget {
  const MButton({
    super.key,
    required this.onTap,
    required this.btnTitle,
    required this.width,
    this.height = 48,
    this.btnColor,
    this.textColor,
    this.showBorder = false,
    this.icon,
    this.borderRadius,
    this.iconColor,
  });

  final VoidCallback? onTap;
  final String btnTitle;
  final double width, height;
  final double? borderRadius;
  final Color? btnColor, textColor, iconColor;
  final bool showBorder;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);

    // Soft Tinted Editorial Style
    final defaultBgColor =
        isDark ? MColors.buttonBgDark : MColors.buttonBgLight;
    final defaultTextColor =
        isDark ? MColors.buttonTextDark : MColors.buttonTextLight;
    final defaultBorderColor =
        isDark ? MColors.buttonBorderDark : MColors.buttonBorderLight;

    final effectiveBtnColor = btnColor ?? defaultBgColor;
    final effectiveTextColor = textColor ??
        (btnColor == null
            ? defaultTextColor
            : (effectiveBtnColor == MColors.primary
                ? Colors.black
                : (isDark ? MColors.white : MColors.black)));
    final effectiveIconColor =
        iconColor ?? (btnColor == null ? defaultTextColor : effectiveTextColor);

    final radius = borderRadius ?? 12.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: effectiveBtnColor,
            borderRadius: BorderRadius.circular(radius),
            border: showBorder || btnColor == null
                ? Border.all(
                    color: btnColor == null
                        ? defaultBorderColor
                        : (isDark
                            ? MColors.outline.withValues(alpha: 0.25)
                            : MColors.outline.withValues(alpha: 0.35)),
                    width: 1.0,
                  )
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: MSizes.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: effectiveIconColor,
                  size: 18,
                ),
                const SizedBox(width: MSizes.sm),
              ],
              Text(
                btnTitle,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: effectiveTextColor,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
