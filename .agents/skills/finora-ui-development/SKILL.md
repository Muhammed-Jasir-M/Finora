---
name: finora-ui-development
description: Workflow for building or changing any Finora screen or widget using centralized design tokens, shared components, contrast and responsive checks. Use for all UI work.
---

# Finora UI Development

Follow `AGENTS.md` and `rules/ui-and-design-system.md`. Keep the existing editorial identity: warm paper surfaces, hairline borders, restrained radii, tabular figures. Preserve existing layouts unless the task asks for a redesign.

## Steps

1. **Inspect the current screen** and the data and interactions it needs.
2. **Inspect tokens** in `references/design-tokens.md` (and the real `colors.dart`, `sizes.dart`, `text_theme.dart`). Note which tokens are PROPOSED (not usable yet).
3. **Inspect reusable widgets** in `references/component-catalog.md`. Reuse, then extend, then create (rules §6).
4. **Build with tokens only.** No raw colors, `Colors.*`, numeric spacing, radii, border widths, font sizes or `GoogleFonts.*` in the screen. Missing token → add it to the token file, with a semantic name.
5. **Typography:** use the role table. Money through `MoneyFormat.tabularStyle`. Symbols via `CurrencyScope.of(context)`.
6. **Theme:** check light and dark. No assumed white. Cards: elevation 0 and a border.
7. **Contrast and meaning:** verify text pairs against the contrast table. Do not use failing pairs for essential text. Income and expense carry a sign or icon, not just color.
8. **Responsive:** check ~320dp, ~360–412dp, a large phone and a tablet width; check font scale 1.5×. No overflow, clipped content or unreadable charts. Sheets handle keyboard insets.
9. **States:** loading, empty, error, using shared patterns.
10. **Do not break behavior.** UI changes must not alter logic, events or data flow.
11. **Verify** by running the app or analyzer only if authorized. Otherwise say it was not verified.
12. **Report** with the `AGENTS.md` format. List any token added or proposed.

## Reject your own output if

It adds a new accent or gradient · hides meaning behind color alone · uses 10-sized text for essentials · duplicates an existing shared widget · hardcodes a reusable value.
