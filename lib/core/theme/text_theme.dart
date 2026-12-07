import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';

class MTextTheme {
  MTextTheme._();

  // Light Theme For Text
  static const TextTheme lightTextTheme = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: MColors.dark,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 24.0,
      fontWeight: FontWeight.w600,
      color: MColors.dark,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      color: MColors.dark,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: MColors.dark,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: MColors.dark,
    ),
    titleSmall: TextStyle(
      fontFamily: 'Lato',
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: MColors.dark,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'Lato',
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: MColors.dark,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Lato',
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: MColors.dark,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Lato',
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: MColors.dark,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Lato',
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: MColors.dark,
    ),
    labelMedium: TextStyle(
      fontFamily: 'Lato',
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      color: MColors.dark,
    ),
    labelSmall: TextStyle(
      fontFamily: 'Lato',
      fontSize: 10.0,
      fontWeight: FontWeight.normal,
      color: MColors.dark,
    ),
  );

  // Dark Theme For Text
  static const TextTheme darkTextTheme = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: MColors.light,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 24.0,
      fontWeight: FontWeight.w600,
      color: MColors.light,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      color: MColors.light,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: MColors.light,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: MColors.light,
    ),
    titleSmall: TextStyle(
      fontFamily: 'Lato',
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: MColors.light,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'Lato',
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: MColors.light,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Lato',
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: MColors.light,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Lato',
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: MColors.light,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Lato',
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: MColors.light,
    ),
    labelMedium: TextStyle(
      fontFamily: 'Lato',
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      color: MColors.light,
    ),
    labelSmall: TextStyle(
      fontFamily: 'Lato',
      fontSize: 10.0,
      fontWeight: FontWeight.normal,
      color: MColors.light,
    ),
  );
}
