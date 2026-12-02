import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/theme/appbar_theme.dart';
import 'package:finora/core/theme/text_theme.dart';

class MAppTheme {
  MAppTheme._();

  static ButtonStyle _segmentedStyle({
    required Color accent,
    required Color base,
    required Color labelColor,
  }) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accent.withValues(alpha: 0.14);
        }
        return base;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return labelColor;
        }
        return labelColor.withValues(alpha: 0.65);
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BorderSide(color: accent, width: 1.0);
        }
        return BorderSide.none;
      }),
    );
  }

  // Light Theme
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: MColors.primary,
    scaffoldBackgroundColor: MColors.bgLight,
    disabledColor: MColors.lightGrey,
    dividerColor: MColors.lightDivider,
    dividerTheme: const DividerThemeData(
      color: MColors.lightDivider,
      thickness: 1.0,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: MColors.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: MColors.lightBorder, width: 1.0),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MColors.cardLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.lightBorder, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.lightBorder, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.expenseRed, width: 1.0),
      ),
    ),
    appBarTheme: MAppbarTheme.lightAppbarTheme,
    textTheme: MTextTheme.lightTextTheme.apply(
      bodyColor: MColors.lightInkPrimary,
      displayColor: MColors.lightInkPrimary,
    ),
    iconTheme:
        const IconThemeData(color: MColors.darkGrey, size: MSizes.iconMd),
    colorScheme: const ColorScheme.light(
      surface: MColors.bgLight,
      onSurface: MColors.lightInkPrimary,
      primary: MColors.primary,
      secondary: MColors.secondary,
      tertiary: MColors.tertiary,
      surfaceContainerHighest: MColors.cardLight,
      outline: MColors.lightBorder,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: _segmentedStyle(
        accent: MColors.primary,
        base: MColors.cardLight,
        labelColor: MColors.black,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: MColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  );

  // Dark Theme
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: MColors.primary,
    scaffoldBackgroundColor: MColors.bgDark,
    disabledColor: MColors.darkGrey,
    dividerColor: MColors.darkDivider,
    dividerTheme: const DividerThemeData(
      color: MColors.darkDivider,
      thickness: 1.0,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: MColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: MColors.darkBorder, width: 1.0),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MColors.cardDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.darkBorder, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.darkBorder, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: MColors.expenseRed, width: 1.0),
      ),
    ),
    appBarTheme: MAppbarTheme.darkAppbarTheme,
    textTheme: MTextTheme.darkTextTheme.apply(
      bodyColor: MColors.darkInkPrimary,
      displayColor: MColors.darkInkPrimary,
    ),
    iconTheme: const IconThemeData(color: MColors.white, size: MSizes.iconMd),
    colorScheme: const ColorScheme.dark(
      surface: MColors.bgDark,
      onSurface: MColors.darkInkPrimary,
      primary: MColors.primary,
      secondary: MColors.secondary,
      tertiary: MColors.tertiary,
      surfaceContainerHighest: MColors.cardDark,
      outline: MColors.darkBorder,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: _segmentedStyle(
        accent: MColors.primary,
        base: MColors.cardDark,
        labelColor: MColors.white,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: MColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  );
}
