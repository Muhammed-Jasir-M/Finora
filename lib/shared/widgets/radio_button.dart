import 'package:flutter/material.dart';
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

    return Expanded(
      child: RadioListTile<TransactionType>(
        contentPadding: const EdgeInsets.all(0),
        value: value,
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        // ignore: deprecated_member_use
        groupValue: transactionType,
        title: Text(title),
        tileColor: isDark ? MColors.dark : MColors.light,
        // ignore: deprecated_member_use
        onChanged: onChanged,
      ),
    );
  }
}
