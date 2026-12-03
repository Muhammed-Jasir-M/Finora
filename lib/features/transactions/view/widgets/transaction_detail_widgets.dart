import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';

class TransactionDetailMetadataRow extends StatelessWidget {
  const TransactionDetailMetadataRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.isDark,
    this.valueStyle,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isDark;
  final TextStyle? valueStyle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final subtitleColor = isDark ? const Color(0xFF9E9E9E) : MColors.darkerGrey;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2836) : const Color(0xFFEDF4FB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? const Color(0xFF2B3A4F) : const Color(0xFFD4E5F7),
              width: 0.8,
            ),
          ),
          child: Icon(
            icon,
            size: 19,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  color: subtitleColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: valueStyle ??
                    TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? MColors.white : MColors.black,
                    ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class TransactionDetailActionButton extends StatelessWidget {
  const TransactionDetailActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final bg = isDark
        ? (isDestructive ? const Color(0xFF261917) : const Color(0xFF242422))
        : (isDestructive ? const Color(0xFFFDF0ED) : const Color(0xFFF4F3EF));

    final borderColor = isDark
        ? (isDestructive ? const Color(0xFF4A251E) : MColors.darkBorder)
        : (isDestructive ? const Color(0xFFF3C8BE) : MColors.lightBorder);

    final textColor = isDestructive
        ? const Color(0xFFE56942)
        : (isDark ? MColors.white : MColors.black);

    final iconColor = isDestructive
        ? const Color(0xFFE56942)
        : (isDark ? MColors.white : MColors.black);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor, width: 0.8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: iconColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
