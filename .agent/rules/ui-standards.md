# UI & Reusable Widget Standards

This document establishes UI standards, design token usage, and component reusability guidelines for Finora.

---

## 1. Design Tokens First

### Colors (`lib/core/constants/colors.dart`)
- **Rule**: NEVER hardcode hex colors (e.g. `Color(0xFF00B2E7)`) in widgets or screens.
- **Palette**:
  - Primary: `MColors.primary` (`#00B2E7`)
  - Secondary: `MColors.secondary` (`#E064F7`)
  - Tertiary: `MColors.tertiary` (`#FF8D6C`)
  - Backgrounds: `MColors.bgLight`, `MColors.bgDark`
  - Cards: `MColors.cardLight`, `MColors.cardDark`
  - Greys: `MColors.darkerGrey`, `MColors.darkGrey`, `MColors.lightGrey`, `MColors.softGrey`
  - Gradients: `MColors.floatingButtonGradient`, `MColors.boxGradient`, `MColors.barChartGradient`

### Sizes & Spacing (`lib/core/constants/sizes.dart`)
- **Rule**: NEVER use arbitrary integers or magic numbers for padding, margin, or radii.
- **Padding & Margin**:
  - `MSizes.xs` (4.0), `MSizes.sm` (8.0), `MSizes.md` (16.0), `MSizes.lg` (24.0), `MSizes.xl` (32.0)
- **Standard Spacing**:
  - `MSizes.spaceBtwItems` (16.0), `MSizes.spaceBtwSections` (32.0), `MSizes.defaultSpace` (16.0)
- **Border Radii**:
  - `MSizes.borderRadiusSm` (4.0), `MSizes.borderRadiusMd` (8.0), `MSizes.borderRadiusLg` (12.0), `MSizes.buttonRadius` (12.0), `MSizes.inputFieldRadius` (8.0)

---

## 2. Canonical Reusable Widgets (`lib/shared/widgets/`)

Before writing any new UI component, check and reuse these canonical shared widgets:

| Widget | Purpose | Key Parameters |
| :--- | :--- | :--- |
| `MButton` | Primary action button with gradient | `onTap`, `btnTitle`, `width`, `height`, `showBorder`, `icon` |
| `MTextFormField` | Standardized input field | `controller`, `hintText`, `prefixIcon`, `validator`, `readOnly`, `onTap` |
| `MAppBar` | Custom styled AppBar | `title`, `showBackArrow`, `leadingIcon`, `actions` |
| `MFloatingButton` | Branded floating action button | `onPressed`, `icon` |
| `MEmptyState` | Empty placeholder with icon & action | `title`, `subtitle`, `icon`, `buttonText`, `onButtonPressed` |
| `MConfirmDialog` | Bottom sheet confirmation dialog | `title`, `message`, `confirmText`, `cancelText`, `onConfirm` |
| `MTransactionTile` | Transaction row item | `transaction`, `onTap`, `currencySymbol` |
| `MPriceInfoTile` | Balance/Income/Expense card | `title`, `amount`, `icon`, `gradient` |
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
