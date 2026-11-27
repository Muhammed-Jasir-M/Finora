# UI & Reusable Widget Standards — Hybrid Modern Editorial

This document establishes UI standards, design token usage, and component reusability guidelines for Finora, following a **Hybrid Modern Editorial** design system.

---

## 1. Editorial Design Tokens First

### Principles
- **Tactile & Refined Surfaces**: Avoid artificial multi-stop neon gradients and oversized bubbly containers. Use warm archival paper surfaces in Light mode (`#FBFBFA`) and deep slate charcoal in Dark mode (`#131312`).
- **Hairline Precision**: Container borders should use subtle 0.8dp hairlines (`MColors.lightBorder` / `MColors.darkBorder`), with clean 8–10dp border radii.
- **Tabular Figures**: Every numeric and currency display MUST use `FontFeature.tabularFigures()` so digits and decimal points align vertically in lists and tables.
- **Purposeful Semantics**:
  - `MColors.incomeGreen` / `MColors.forestSage` (`0xFF264E36`) for verified income, positive balances, and savings.
  - `MColors.expenseRed` / `MColors.terracotta` (`0xFFB3542B`) for expenses and urgent deadlines.
  - `MColors.warningAmber` (`0xFF9E7118`) for budgets reaching limits.

### Colors (`lib/core/constants/colors.dart`)
- **Brand Primary**: `MColors.primary` (`#00B2E7`)
- **Surfaces**:
  - Light: `MColors.bgLight` (`#FBFBFA`), `MColors.cardLight` (`#FFFFFF`), `MColors.lightSurfaceSubtle` (`#F4F3EF`), `MColors.lightBorder` (`#E8E7E3`).
  - Dark: `MColors.bgDark` (`#131312`), `MColors.cardDark` (`#1C1C1A`), `MColors.darkSurfaceSubtle` (`#262624`), `MColors.darkBorder` (`#2C2C29`).
- **Colors**: Never use raw hex codes in widgets (`#00B2E7` or `Color(0xFF...)`), ad-hoc color variables, or single-file color definitions. Always use centralized tokens from `MColors` (`lib/core/constants/colors.dart`).
- **Sizes & Spacing**: Never use arbitrary integer constants for margins, padding, or borders. Always use centralized tokens from `MSizes` (`lib/core/constants/sizes.dart`).
- **Rule**: NEVER use raw hex codes (e.g. `Color(0xFF00B2E7)`) directly in widgets. Always use `MColors.*`.

### Sizes & Spacing (`lib/core/constants/sizes.dart`)
- **Padding & Margins**: `MSizes.xs` (4), `MSizes.sm` (8), `MSizes.md` (16), `MSizes.lg` (24), `MSizes.xl` (32).
- **Gaps**: `MSizes.spaceBtwItems` (16), `MSizes.spaceBtwSections` (32).
- **Border Radii**: `MSizes.borderRadiusMd` (8.0), `MSizes.buttonRadius` (10.0), `MSizes.cardRadius` (10.0).

---

## 2. Canonical Reusable Widgets (`lib/shared/widgets/`)

Before writing any new UI component, check and reuse these canonical shared widgets:

| Widget | Purpose | Key Parameters |
| :--- | :--- | :--- |
| `MButton` | Tactile primary / tonal button | `onTap`, `btnTitle`, `width`, `height`, `showBorder`, `icon` |
| `MTextFormField` | Standardized input field | `controller`, `hintText`, `prefixIcon`, `validator`, `readOnly`, `onTap` |
| `MAppBar` | Custom styled AppBar | `title`, `showBackArrow`, `leadingIcon`, `actions` |
| `MFloatingButton` | Branded floating action button | `onPressed`, `icon` |
| `MEmptyState` | Empty placeholder with icon & action | `title`, `subtitle`, `icon`, `buttonText`, `onButtonPressed` |
| `MConfirmDialog` | Bottom sheet confirmation dialog | `title`, `message`, `confirmText`, `cancelText`, `onConfirm` |
| `MTransactionTile` | Hairline transaction row item with tabular figures | `transaction`, `onTap`, `currencySymbol` |
| `MPriceInfoTile` | Balance/Income/Expense card with hairline borders | `title`, `amount`, `icon`, `gradient` |
| `MonthPickerSheet` | Month selection bottom sheet | `initialDate`, `onMonthSelected` |
| `PeriodFilterSection`| Date range filter pills | `selectedPeriod`, `onPeriodChanged` |
| `MRadioButton` | Branded radio selection button | `value`, `groupValue`, `onChanged`, `title` |
| `ReceiptAttachmentField` | Receipt photo picker | `receiptPath`, `onReceiptSelected`, `onReceiptRemoved` |
| `MSectionHeading` | Heading row with action link | `title`, `buttonTitle`, `onPressed` |

---

## 3. Currency & Formatting

- **Never** hardcode currency symbols (`$`, `₹`, `€`) in string literals.
- Access the active currency symbol via:
  ```dart
  final currencySymbol = CurrencyScope.of(context);
  ```
- Format monetary amounts using `MoneyFormat`:
  ```dart
  MoneyFormat.format(amount, symbol: currencySymbol);
  ```
- Use `MoneyFormat.tabularStyle(...)` or `FontFeature.tabularFigures()` on all monetary text.

---

## 4. Light & Dark Theme Support

- The application must support both **Light** and **Dark** themes seamlessly.
- Never assume a white background. Always query:
  ```dart
  final isDark = MHelperFunctions.isDarkMode(context);
  // or
  final theme = Theme.of(context);
  ```
- Use `MColors.cardDark` / `MColors.cardLight` and `MColors.bgDark` / `MColors.bgLight` based on brightness.

---

## 5. UI Performance Best Practices

1. **Const Subtrees**: Add `const` to all static widgets.
2. **ListView.builder**: Always use `.builder` with item counts for scrollable lists to ensure off-screen widgets are lazily created and destroyed.
3. **Repaint Boundaries**: Wrap complex paint operations (such as `fl_chart` charts in `stats/`) with `RepaintBoundary`.
4. **Avoid Intrinsic Calculations**: Avoid nesting unbounded `IntrinsicHeight` or `IntrinsicWidth` widgets which cause $O(N^2)$ layout passes.
