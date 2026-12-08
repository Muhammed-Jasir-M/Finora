import 'package:material_ui/material_ui.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/sheet_header.dart';

Future<void> showCustomColorPickerSheet({
  required BuildContext context,
  required Color initialColor,
  required ValueChanged<Color> onColorChanged,
}) {
  final isDark = MHelperFunctions.isDarkMode(context);
  final sheetBg = isDark ? MColors.cardDark : MColors.cardLight;
  final borderColor = isDark ? MColors.darkBorder : MColors.lightBorder;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      Color tempColor = initialColor;
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Material(
              color: sheetBg,
              shape: RoundedRectangleBorder(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                side: BorderSide(color: borderColor, width: 0.8),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + MSizes.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MSheetHeader(
                      icon: Icons.palette_outlined,
                      title: 'Custom Color',
                      subtitle: 'Pick a custom accent color',
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        MSizes.md,
                        MSizes.md,
                        MSizes.md,
                        MSizes.sm,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ColorPicker(
                            pickerColor: tempColor,
                            onColorChanged: (value) {
                              setSheetState(() => tempColor = value);
                              onColorChanged(value);
                            },
                            enableAlpha: false,
                            displayThumbColor: true,
                            labelTypes: const [],
                            paletteType: PaletteType.hsvWithHue,
                          ),
                          const SizedBox(height: MSizes.md),
                          MButton(
                            icon: Icons.check_circle_outline,
                            btnTitle: 'Select Color',
                            width: double.infinity,
                            onTap: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
