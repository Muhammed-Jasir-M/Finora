import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';

class MSectionHeading extends StatelessWidget {
  const MSectionHeading({
    super.key,
    this.onPressed,
    this.textColor,
    this.buttontitle = 'View all',
    required this.title,
    this.showActionbutton = true,
  });

  final Color? textColor;
  final bool showActionbutton;
  final String title, buttontitle;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Heading Text
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Button
        if (showActionbutton)
          TextButton.icon(
            onPressed: onPressed,
            iconAlignment: IconAlignment.end,
            style: TextButton.styleFrom(
              foregroundColor: MColors.primary,
              textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            icon: const Icon(Icons.chevron_right_rounded, size: 18),
            label: Text(buttontitle),
          ),
      ],
    );
  }
}
