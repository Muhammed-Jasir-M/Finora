import 'package:material_ui/material_ui.dart';

/// Finora Design System Tokens — Hybrid Modern Editorial.
/// Combines Finora's signature brand primary (#00B2E7) with tactile archival
/// paper surfaces, deep sumi inks, hairline borders, and purposeful semantic tones.
class MColors {
  MColors._();

  // Brand Accents
  static const primary = Color(0xFF00B2E7);
  static const secondary = Color(
      0xFFD97706); // Warm Amber - harmonious opposing complement to primary Cyan
  static const tertiary = Color(0xFFFF8D6C);

  // Light Palette — Warm Archival Paper & Ink
  static const bgLight = Color(0xFFFBFBFA);
  static const parchment = bgLight;
  static const cardLight = Color(0xFFFFFFFF);
  static const lightSurfaceSubtle = Color(0xFFF4F3EF);
  static const lightDivider = Color(0xFFE8E7E3);
  static const lightBorder = Color(0xFFC5C2BC); // Crisp visible outline

  static const lightInkPrimary = Color(0xFF191918); // Archival Sumi Ink
  static const lightInkSecondary =
      Color(0xFF686862); // Slate Ink for section titles
  static const lightInkTertiary = Color(0xFF9E9D97);

  // Dark Palette — Deep Slate Charcoal & Soft Milk Ink
  static const bgDark = Color(0xFF131312);
  static const cardDark = Color(0xFF1C1C1A);
  static const darkSurfaceSubtle = Color(0xFF262624);
  static const darkDivider = Color(0xFF2C2C29);
  static const darkBorder = Color(0xFF383834);

  static const darkInkPrimary = Color(0xFFEBEBE8);
  static const darkInkSecondary = Color(0xFF9C9C94);
  static const darkInkTertiary = Color(0xFF6B6B65);

  // Purposeful Editorial Semantics
  static const forestSage = Color(0xFF264E36); // Savings, Income, Verified
  static const incomeGreen = forestSage;
  static const sageLight = Color(0xFFEBF2ED);
  static const sageDark = Color(0xFF1A3324);

  static const terracotta = Color(0xFFB3542B); // Expense, Deadlines, Danger
  static const expenseRed = terracotta;
  static const terracottaLight = Color(0xFFFAECE6);
  static const terracottaDark = Color(0xFF3D1E10);

  static const deepNavy = Color(0xFF2A3D54);
  static const amberMuted = Color(0xFF9E7118);
  static const warningAmber = amberMuted;

  // Inks & Neutrals
  static const dark = Color(0xFF191918);
  static const light = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);

  static const Color darkerGrey = Color(0xFF4F4F4F);
  static const Color darkGrey = Color(0xFF2E2E2E);
  static const Color lightGrey = Color(0xFFF0EDED);
  static const Color softGrey = Color(0xFFF4F4F4);
  static const outline = Color(0xFFC5C2BC);

  // Soft Tinted Editorial Button Colors
  static const buttonBgLight = Color(0xFFE0F2FE); // Soft ice-cyan fill
  static const buttonTextLight =
      Color(0xFF0369A1); // Deep ocean cyan text & icon
  static const buttonBorderLight = Color(0xFFBAE6FD); // Subtle hairline border

  static const buttonBgDark = Color(0xFF0C2D3A); // Deep slate-cyan fill
  static const buttonTextDark = Color(0xFF38BDF8); // Bright cyan text & icon
  static const buttonBorderDark =
      Color(0xFF164E63); // Muted ocean hairline border

  // Refined Brand Gradients (Soft single-hue / subtle depth)
  static const Gradient floatingButtonGradient = LinearGradient(
    colors: [
      Color(0xFF0096C7),
      MColors.primary,
    ],
  );

  static const Gradient boxGradient = LinearGradient(
    colors: [
      Color(0xFF0096C7),
      MColors.primary,
    ],
  );

  static const Gradient barChartGradient = LinearGradient(
    colors: [
      MColors.primary,
      Color(0xFF48CAE4),
    ],
  );
}
