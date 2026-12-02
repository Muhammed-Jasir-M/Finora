import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';

class MAppbarTheme {
  MAppbarTheme._();

  static const lightAppbarTheme = AppBarTheme(
    scrolledUnderElevation: 0,
    elevation: 0,
    backgroundColor: Colors.transparent,
    foregroundColor: MColors.black,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(color: MColors.darkGrey, size: MSizes.iconMd),
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  static const darkAppbarTheme = AppBarTheme(
    scrolledUnderElevation: 0,
    elevation: 0,
    backgroundColor: Colors.transparent,
    foregroundColor: MColors.white,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(color: MColors.white, size: MSizes.iconMd),
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
}
