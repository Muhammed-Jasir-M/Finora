import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/features/transactions/view/add_transaction_screen.dart';

class MFloatingActionButton extends StatelessWidget {
  const MFloatingActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      // Unique tag: pushed routes with their own FAB must not collide during hero transitions.
      heroTag: 'finoraPrimaryFab',
      backgroundColor: MColors.primary,
      elevation: 2,
      onPressed: () {
        HapticFeedback.lightImpact();
        MHelperFunctions.navigateToScreen(
          context,
          const AddTransactionScreen(),
        );
      },
      shape: const CircleBorder(),
      child: const Icon(
        CupertinoIcons.add,
        color: Colors.black,
        size: 26,
      ),
    );
  }
}
