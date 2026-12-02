import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/enum/enum.dart';

class MRadioButton extends StatelessWidget {
  const MRadioButton({
    super.key,
    required this.title,
    required this.value,
    required this.transactionType,
    required this.onChanged,
  });

  final String title;
  final TransactionType value;
  final TransactionType? transactionType;
  final Function(TransactionType?)? onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final isSelected = transactionType == value;
    final borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : (isDark ? MColors.darkBorder : MColors.lightBorder);
    final tileBg = isDark
        ? (isSelected
            ? MColors.primary.withValues(alpha: 0.15)
            : MColors.darkSurfaceSubtle)
        : (isSelected
            ? MColors.primary.withValues(alpha: 0.12)
            : MColors.lightSurfaceSubtle);

    return Expanded(
      child: RadioListTile<TransactionType>(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        value: value,
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: borderColor,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        // ignore: deprecated_member_use
        groupValue: transactionType,
        title: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : (isDark ? MColors.darkInkPrimary : MColors.lightInkPrimary),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        tileColor: tileBg,
        // ignore: deprecated_member_use
        onChanged: onChanged,
      ),
    );
  }
}
