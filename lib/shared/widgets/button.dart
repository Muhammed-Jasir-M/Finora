import 'package:flutter/material.dart';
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
    final effectiveBtnColor = btnColor ?? MColors.primary;
    final effectiveTextColor = textColor ??
        (effectiveBtnColor == MColors.primary
            ? Colors.black
            : (isDark ? MColors.white : MColors.black));
    final radius = borderRadius ?? 10.0;
    final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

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
            border: showBorder
                ? Border.all(color: borderColor, width: 0.8)
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: MSizes.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null)
                Icon(
                  icon,
                  color: iconColor ?? effectiveTextColor,
                  size: 20,
                ),
              if (icon != null) const SizedBox(width: MSizes.sm),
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
