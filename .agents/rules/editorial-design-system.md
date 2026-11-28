# Editorial Design System Rule — Finora

All Flutter UI code must adhere to Finora's **Hybrid Modern Editorial** design tokens defined in `lib/core/constants/` (`MColors`, `MSizes`) and `lib/core/theme/`:
- **Strict Design Token Usage**: Always use `MColors` and `MSizes` (or `Theme.of(context)`). Never hardcode raw hex color values (`Color(0xFF...)`), ad-hoc `Colors.*` swatches, or magic spacing numbers inside feature widgets.
- **Tactile Hairline Borders**: Interactive containers, chips, form inputs, settings tiles, and modal cells must carry crisp `1.0dp` hairline borders (`MColors.lightBorder` / `MColors.darkBorder`) paired with subtle surface contrast (`MColors.lightSurfaceSubtle` / `MColors.darkSurfaceSubtle`) so elements never wash out against card backgrounds.
- **Restrained Radii**: Keep border radii between `4.0` and `12.0` (`MSizes.borderRadiusMd` = 8dp, `10dp` for cards/inputs, `12dp` for action buttons). Never use oversized circular pill containers (`24dp+`) for large content blocks.
- **Tabular Financial Figures**: Wrap all currency amounts, balances, percentages, and tabular numbers with `MoneyFormat.tabularStyle(...)` or `FontFeature.tabularFigures()` so digits align vertically.
- **Harmonious Palette Separation**:
  - Primary Accent: `MColors.primary` (`#00B2E7` Cyan) — main actions, active states, and primary selections.
  - Secondary Accent: `MColors.secondary` (`#D97706` Warm Amber) — opposing warm complement for edit icons, categories/budgets, and light accents.
  - Semantic Tones: `MColors.incomeGreen` (`#264E36` Forest Sage) for income/backups, `MColors.expenseRed` (`#B3542B` Terracotta) for expenses/destructive actions.
- **Unified Card Surfaces**: All cards in Dark Mode must consistently use `MColors.cardDark` (`#1C1C1A`) on `MColors.bgDark` (`#131312`); in Light Mode, `MColors.cardLight` (`#FFFFFF`) on `MColors.bgLight` (`#FBFBFA`).
