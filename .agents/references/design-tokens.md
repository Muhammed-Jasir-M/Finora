# Design Tokens

Source files: `lib/core/constants/colors.dart` (`MColors`), `sizes.dart` (`MSizes`), `lib/core/theme/text_theme.dart` (`MTextTheme`), `theme.dart` (`MAppTheme`), at GitHub `master` commit `d943e36a86f20d87a175f58fc9df0dcf72ef508f`. **CURRENT** values were read from source (V). **PROPOSED** values do not exist in code. Contrast ratios use the WCAG 2.x relative-luminance formula, computed outside the project.

## 1. Current colors

| Group          | Token                                                                                | Hex                                                                                    |
| -------------- | ------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------- |
| Brand          | `primary` / `secondary` / `tertiary`                                                 | `#00B2E7` / `#D97706` / `#FF8D6C`                                                      |
| Light          | `bgLight` (= `parchment`) / `cardLight` / `lightSurfaceSubtle`                       | `#FBFBFA` / `#FFFFFF` / `#F4F3EF`                                                      |
| Light          | `lightDivider` / `lightBorder` (= `outline`)                                         | `#E8E7E3` / `#C5C2BC`                                                                  |
| Light ink      | `lightInkPrimary` / `Secondary` / `Tertiary`                                         | `#191918` / `#686862` / `#9E9D97`                                                      |
| Dark           | `bgDark` / `cardDark` / `darkSurfaceSubtle`                                          | `#131312` / `#1C1C1A` / `#262624`                                                      |
| Dark           | `darkDivider` / `darkBorder`                                                         | `#2C2C29` / `#383834`                                                                  |
| Dark ink       | `darkInkPrimary` / `Secondary` / `Tertiary`                                          | `#EBEBE8` / `#9C9C94` / `#6B6B65`                                                      |
| Income         | `forestSage` (= `incomeGreen`), `sageLight`, `sageDark`                              | `#264E36`, `#EBF2ED`, `#1A3324`                                                        |
| Expense        | `terracotta` (= `expenseRed`), `terracottaLight`, `terracottaDark`                   | `#B3542B`, `#FAECE6`, `#3D1E10`                                                        |
| Other          | `deepNavy`, `amberMuted` (= `warningAmber`)                                          | `#2A3D54`, `#9E7118`                                                                   |
| Button (light) | `buttonBgLight` / `buttonTextLight` / `buttonBorderLight`                            | `#E0F2FE` / `#0369A1` / `#BAE6FD`                                                      |
| Button (dark)  | `buttonBgDark` / `buttonTextDark` / `buttonBorderDark`                               | `#0C2D3A` / `#38BDF8` / `#164E63`                                                      |
| Neutrals       | `dark`, `light`, `black`, `white`, `darkerGrey`, `darkGrey`, `lightGrey`, `softGrey` | `#191918`, `#FFFFFF`, `#000000`, `#FFFFFF`, `#4F4F4F`, `#2E2E2E`, `#F0EDED`, `#F4F4F4` |
| Gradients      | `floatingButtonGradient` = `boxGradient`; `barChartGradient`                         | `#0096C7→#00B2E7`; `#00B2E7→#48CAE4`                                                   |

The button tokens are new in `d943e36` and are the default of `MButton`. Category palette: `category_colors.dart`, 12 colors (A).

## 2. Contrast of current colors

| Pair                                               |              Ratio |   AA text 4.5   | Non-text 3.0 |
| -------------------------------------------------- | -----------------: | :-------------: | :----------: |
| Light: `lightInkPrimary` on bg / card              |      16.99 / 17.59 |      pass       |     pass     |
| Light: `lightInkSecondary` on bg / card / subtle   | 5.42 / 5.61 / 5.05 |      pass       |     pass     |
| Light: `lightInkTertiary` on bg / card             |        2.63 / 2.72 |    **fail**     |     fail     |
| Light: `primary` as text on card                   |               2.46 |    **fail**     |     fail     |
| Light: white on `primary` fill                     |               2.46 |    **fail**     |     fail     |
| Light: `dark` ink on `primary` fill                |               7.14 |      pass       |     pass     |
| Light: `buttonTextLight` on `buttonBgLight`        |               5.17 |      pass       |     pass     |
| Light: income `#264E36` on card / sageLight        |        9.44 / 8.29 |      pass       |     pass     |
| Light: expense `#B3542B` on card / terracottaLight |        4.98 / 4.31 | pass / **fail** |     pass     |
| Light: warning `#9E7118` on card                   |               4.35 |    **fail**     |     pass     |
| Light: `secondary` `#D97706` on card               |               3.19 |    **fail**     |     pass     |
| Light: `lightBorder` on bg / card                  |        1.72 / 1.78 |       n/a       |   **fail**   |
| Dark: `darkInkPrimary` on bg / card                |      15.56 / 14.29 |      pass       |     pass     |
| Dark: `darkInkSecondary` on card / subtle          |        6.17 / 5.48 |      pass       |     pass     |
| Dark: `darkInkTertiary` on card                    |               3.18 |    **fail**     |     pass     |
| Dark: `primary` on card                            |               6.93 |      pass       |     pass     |
| Dark: `buttonTextDark` on `buttonBgDark`           |               6.75 |      pass       |     pass     |
| Dark: income `#264E36` on card / sageDark          |        1.81 / 1.44 |    **fail**     |   **fail**   |
| Dark: expense `#B3542B` on card / terracottaDark   |        3.43 / 3.03 |    **fail**     |     pass     |
| Dark: warning `#9E7118` on card                    |               3.92 |    **fail**     |     pass     |
| Dark: `secondary` on card                          |               5.36 |      pass       |     pass     |
| Dark: `darkBorder` on bg / card                    |        1.58 / 1.45 |       n/a       |   **fail**   |

Dividers and decorative card outlines are not interactive boundaries and are not held to 3:1; borders of inputs, chips and other controls are. Not evaluated: `tertiary` text, black text on `primary`, white text on the brand gradient, button border colors, category palette colors against surfaces.

## 3. Proposed color changes

Keep all brand fills, page backgrounds, card colors, button tokens and decorative hairlines. Change only what fails when used as text or as a control boundary.

| Token                             | Current   | Proposed  | Why                                              | Ratio                            |
| --------------------------------- | --------- | --------- | ------------------------------------------------ | -------------------------------- |
| `lightInkTertiary` (value change) | `#9E9D97` | `#72716B` | Readable tertiary text                           | 4.73 bg · 4.41 on subtle         |
| `darkInkTertiary` (value change)  | `#6B6B65` | `#92928B` | Readable tertiary text                           | 5.45 card · 4.84 subtle          |
| `primaryTextLight` (new)          | n/a       | `#00789F` | Cyan text or links on light; dark uses `primary` | 5.02 card · 4.52 subtle          |
| `secondaryTextLight` (new)        | n/a       | `#B45309` | Amber text on light                              | 5.02 card · 4.52 subtle          |
| `expenseTextLight` (new)          | n/a       | `#9A4623` | Expense text on light                            | 6.41 card · 5.56 terracottaLight |
| `expenseTextDark` (new)           | n/a       | `#E0845C` | Expense text on dark                             | 6.20 card · 5.48 terracottaDark  |
| `incomeTextDark` (new)            | n/a       | `#6FBF8E` | Income text on dark                              | 7.74 card · 6.17 sageDark        |
| `warningTextLight` (new)          | n/a       | `#8A6212` | Warning text on light                            | 5.47 card                        |
| `warningTextDark` (new)           | n/a       | `#D4A63E` | Warning text on dark                             | 7.58 card                        |
| `lightBorderStrong` (new)         | n/a       | `#8A877F` | Input, chip and control boundaries               | 3.59 card · 3.23 subtle          |
| `darkBorderStrong` (new)          | n/a       | `#74736C` | Input, chip and control boundaries               | 3.59 card · 3.18 subtle          |

Unchanged on purpose: `primary`, `secondary` and `tertiary` fills, `terracotta` and `forestSage` as icon, chart and fill colors, `lightBorder` and `darkBorder` as card hairlines, all surfaces, all `button*` tokens. Light-mode income text (9.44) already passes.

Once migrated, text uses the `*Text*` token for the active brightness; icons, bars and fills use the base token. Income and expense always also carry a sign or icon.

## 4. Sizes (`MSizes`, CURRENT, unchanged)

| Group   | Tokens                                                                                                       |
| ------- | ------------------------------------------------------------------------------------------------------------ |
| Spacing | `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32; `defaultSpace` 16, `spaceBtwItems` 16, `spaceBtwSections` 32      |
| Icons   | `iconXs` 12, `iconSm` 16, `iconMd` 24, `iconLg` 32                                                           |
| Radii   | `borderRadiusSm` 4, `Md` 8, `Lg` 12, `Xl` 16; `buttonRadius` 12; `inputFieldRadius` 8                        |
| Buttons | `buttonHeight` **18.0** (anomalous, usage unread, U), `buttonWidth` 120, `buttonElevation` 4                 |
| Other   | `appBarHeight` 60, `imageThumbSize` 80, `dividerHeight` 1.0, `formLabelSize` 15, `fontSizeSm/Md/Lg` 14/16/18 |

`MSizes.cardRadius` and `MSizes.borderWidth` do **not** exist. Literals in code today: `theme.dart` card and input radius `10`, border `1.0`, focused border `1.5`, input padding 16×14; `MButton` radius `12.0`, border `1.0`, icon size `18`.

**PROPOSED additions to `MSizes`:** `borderWidth` = 1.0 (approved standard), `borderWidthFocus` = 1.5, `cardRadius` = 10 (documents the theme literal), `sheetRadius` = 20 (audit saw 20–24), `cardPadding` = 16, `screenPadding` = 16, `minTapTarget` = 48, `maxContentWidth` (value to be decided), `animationFast` and `animationNormal` (values to be decided).

## 5. Typography (`MTextTheme`, CURRENT, unchanged)

| Style            | Font    | Size | Weight |
| ---------------- | ------- | ---: | ------ |
| `headlineLarge`  | Poppins |   32 | bold   |
| `headlineMedium` | Poppins |   24 | w600   |
| `headlineSmall`  | Poppins |   20 | w600   |
| `titleLarge`     | Poppins |   18 | w600   |
| `titleMedium`    | Poppins |   16 | w600   |
| `titleSmall`     | Lato    |   16 | w500   |
| `bodyLarge`      | Lato    |   14 | w600   |
| `bodyMedium`     | Lato    |   14 | w500   |
| `bodySmall`      | Lato    |   14 | w400   |
| `labelLarge`     | Lato    |   12 | w600   |
| `labelMedium`    | Lato    |   12 | w400   |
| `labelSmall`     | Lato    |   10 | w400   |

No `height` is set. `MAppTheme.lightTheme` applies `MColors.lightInkPrimary` (`#191918`) and `MAppTheme.darkTheme` applies `MColors.darkInkPrimary` (`#EBEBE8`) to `textTheme` (V, `theme.dart`). `tabScreenAppBar` renders screen titles in `titleLarge` + bold (V). Money: `MoneyFormat.tabularStyle([base])`.

**PROPOSED:** set line heights (about 1.2 headings, 1.4 body); avoid size 10 for essential text.
