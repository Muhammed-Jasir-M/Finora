# UI & Design System Rules

Values and names live in `references/design-tokens.md` and `references/component-catalog.md`. The established API stays: `MColors`, `MSizes`, `MAppTheme`, `MTextTheme`. Extend these, do not rename or replace them.

## 1. Centralized tokens (mandatory)

Never put reusable design values in a screen or widget. This covers colors, spacing and padding, radii, border widths, icon sizes, component dimensions, font sizes and weights, shadows and animation durations.

- Colors from `MColors` or `Theme.of(context)`. Spacing and sizes from `MSizes`. Text from `Theme.of(context).textTheme`, which `MTextTheme` defines.
- Forbidden outside the token files: `Color(0x...)`, `Colors.*` (except `Colors.transparent`), numeric `EdgeInsets`, `BorderRadius`, `BorderSide(width:)`, `SizedBox` sizes, `fontSize:` and `GoogleFonts.*`.
- Need a value that has no token? Add it to the token file in the same change (or a dedicated token task) with a semantic name. Never leave a local constant.
- A genuine one-off with no reuse (for example a chart label offset) may stay local with a `// one-off: <reason>` comment.
- Tokens marked **PROPOSED** in `design-tokens.md` do not exist yet. Do not use a proposed name until it has been added to the code. Until then, use the current token and keep the contrast rules below.
- Existing files full of raw colors (KI-09, for example `settings_screen`, `hub_screen`, `debt_detail_screen`) are not a precedent. In a file you edit, do not add new raw values. Migrate only what the task touches.

## 2. Contrast and accessibility

- Normal text ≥ 4.5:1. Large text (≥ 18pt, or ≥ 14pt bold), icons and UI-component boundaries ≥ 3:1.
- Use the contrast table in `design-tokens.md`. Failing current combinations are listed there. Do not use them for essential text.
- Do not use color as the only carrier of meaning. Income and expense also use a sign (`MoneyFormat.signed`) or an icon and label.
- Text on a `MColors.primary` fill is dark (`MColors.dark` or black), never white (white is 2.46:1).
- Interactive targets ≥ 48×48dp. Provide `Semantics` or tooltips for icon-only controls.

## 3. Color usage

- Restrained: one brand cyan (`primary`), one warm accent (`secondary`), semantic income, expense and warning. No new accent colors, no new gradients (existing three only), no pure black or pure white page backgrounds.
- Page background `bg*`, cards `card*`, nested areas `*SurfaceSubtle`. Cards are elevation 0 with a 1.0dp border.
- The default button style is the soft-tinted `MColors.button*` set (`MButton` with no `btnColor`). Pass `btnColor` only for a deliberate emphasis variant.
- Dark theme is its own palette, not an inversion. Never assume a white background. Use `MHelperFunctions.isDarkMode(context)` or `Theme.of(context)`.

## 4. Typography

Use theme text styles only. Money always passes through `MoneyFormat.tabularStyle(...)`.

| Role                            | Style                                                   |
| ------------------------------- | ------------------------------------------------------- |
| Large balance                   | `headlineLarge` + tabular                               |
| Screen title                    | `tabScreenAppBar` (`titleLarge`, bold; do not override) |
| Section heading                 | `titleMedium` (use `MSectionHeading`)                   |
| Card heading                    | `titleMedium` / `titleSmall`                            |
| Transaction title               | `bodyLarge`                                             |
| Body                            | `bodyMedium`                                            |
| Supporting text                 | `bodySmall`, secondary ink                              |
| Label                           | `labelLarge`                                            |
| Caption                         | `labelMedium`                                           |
| Financial figure / numeric data | any of the above + `tabularStyle`                       |

`labelSmall` (10) only for non-essential text. No new font families.

## 5. Spacing and layout

| Context                       | Token                                                  |
| ----------------------------- | ------------------------------------------------------ |
| Screen horizontal padding     | `MSizes.md`                                            |
| Between sections              | `MSizes.spaceBtwSections` (or `md` inside dense lists) |
| Between items and form fields | `MSizes.spaceBtwItems`                                 |
| Inside cards                  | `MSizes.md`                                            |
| Between list rows             | `MSizes.sm`                                            |
| Dialogs and sheets            | `MSizes.md`–`lg` padding                               |

- Wrap screen bodies in `SafeArea` where system bars overlap. Sheets respect keyboard insets (`viewInsets`).
- Lists use `ListView.builder` or slivers. Avoid unbounded `IntrinsicHeight`.
- Do not use fixed heights for text containers.

## 6. Components

1. **Reuse** an existing shared widget when one fits (`component-catalog.md`).
2. **Extend** it with an optional parameter whose default preserves current behavior (as `MTextFormField.textCapitalization` was added).
3. **Create** a shared widget only when two or more features need it. It goes in `lib/shared/widgets`, must not import any feature, and supports light and dark.
4. **Keep feature-local** when only one feature uses it. A widget one feature needs from another (for example `DebtsDashboardCard` on the Dashboard) is promoted to `shared/widgets`, not imported across features (KI-03).

Keep APIs small and predictable. Variants are named optional parameters, not copies of the widget.

### File-size & extraction policy

- Keep screen and widget files under **~350 lines**.
- When a screen accumulates multiple private widget classes (`_MyTile`, `_MySection`, `_MyChip`) or grows past ~350 lines, extract cohesive subwidgets into the feature's `widgets/` (or `view/widgets/`) folder—never keep large private widget dumps inline in `view/`.
- Before creating a new card, tile, header, or chip inside a feature, check `lib/shared/widgets/` (`MLauncherTile`, `MSectionLabel`, `MTransactionTile`, etc.); promote any widget needed by 2+ features to `lib/shared/widgets/` with zero `features/` imports.

Dialog vs sheet: `MConfirmDialog` is a **centered dialog**. Pickers, filters and forms use modal bottom sheets.

## 7. Screens

All screens share the same page background, header, card, spacing and typography system. Do not invent per-feature visual styles. Main navigation tabs: Home, Transactions, Stats, Hub. Settings, budgets, categories, recurring, debts and tools are reached from the Hub.

| Area                                  | Guidance                                                                         |
| ------------------------------------- | -------------------------------------------------------------------------------- |
| Dashboard                             | Balance first, then income vs expense summary, then recent items                 |
| Transactions                          | Grouped list with `MTransactionTile`, filter and sort sheets                     |
| Categories, Budgets, Recurring, Debts | Cards in lists, `MEmptyState` when empty, consistent edit and delete affordances |
| Hub                                   | Launcher tiles into other areas; no business logic or data access                |
| Statistics                            | Charts inside `RepaintBoundary`, no overlapping labels, legend text from theme   |
| Settings, Backup, Export              | Grouped tiles; destructive actions use a destructive `MConfirmDialog`            |
| Calculators                           | Same input fields and result cards as the rest of the app                        |

Always provide loading, empty and error states using shared patterns.

## 8. Responsive (Android)

Check ~320–360dp small phones, ~360–412dp standard, ~412–600dp large, ≥ 600dp tablets. Support system font scale up to at least 1.5× without overflow. Use `Flexible`, `Expanded` and `Wrap` instead of fixed widths. On wide screens, constrain content width. Charts keep a minimum readable size. No breakpoint helper exists today (U); do not create one without a task that needs it.

## 9. Do not

- Redesign layouts the task did not ask about.
- Replace the editorial identity: warm paper surfaces, hairline borders, restrained radii, tabular figures.
- Add heavy gradients, glassmorphism or oversized pill containers.
