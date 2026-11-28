---
name: editorial-frontend-design
description: >-
  Enforces Finora's Hybrid Modern Editorial design system for Flutter UI to ensure
  the personal finance app feels crisp, tactile, and handcrafted rather than a generic template.
---

# Editorial Frontend Design Skill — Finora

This skill enforces strict UI/UX and visual design guidelines for all Flutter widgets, screens, and components in **Finora** (`Money-Tracker-App`).

## Anti-AI UI Rules (What to NEVER do)
- ❌ **No neon gradients or clashing glows:** Avoid vibrant magenta/purple halos or arbitrary multi-stop neon borders. Keep Finora's primary cyan focused on key primary CTAs (`MButton`, active nav, primary highlights).
- ❌ **No borderless white-on-white or dark-on-dark surfaces:** Never place a light or dark container directly on a matching background without a `1.0dp` hairline border or distinct `SurfaceSubtle` contrast.
- ❌ **No bubble-wrap UI:** Avoid wrapping every small label or stat in bloated `24dp` circular pill containers.
- ❌ **No glassmorphism abuse:** No arbitrary `BackdropFilter` blur overlays over lists or forms.
- ❌ **No raw hardcoded hex colors:** Always import `MColors` and `MSizes`.

## Editorial Design Principles (What to ALWAYS do)
- ✅ **Tactile Editorial Surfaces:** Warm archival paper (`#FBFBFA` light, `#131312` dark) with elevated cards (`#FFFFFF` light, `#1C1C1A` dark) and crisp `1.0dp` hairline borders (`#C5C2BC` light, `#383834` dark).
- ✅ **Restrained Radii:** Crisp corners (`4dp`–`8dp` for chips/tiles, `10dp` for cards/inputs, `12dp` for primary buttons).
- ✅ **Typographic Hierarchy & Tabular Figures:**
  - Use `MoneyFormat.tabularStyle` (`FontFeature.tabularFigures()`) on every monetary balance, transaction amount, budget counter, and chart metric.
  - Keep required `*` indicators matching the exact label title color (never red).
- ✅ **Semantic & Balanced Accent Palette:**
  - **Primary (`#00B2E7`):** Finora signature cyan for key actions and selected navigation.
  - **Secondary (`#D97706`):** Warm Amber opposing complement for edit actions, categories, and budgets.
  - **Forest Sage (`#264E36`):** Income, verified status, and backup/export tools.
  - **Terracotta (`#B3542B`):** Expenses, over-budget alerts, and destructive actions.
  - **Slate / Indigo:** Neutral informational and security settings tiles.
- ✅ **Information Density with Breathing Room:** Compact, well-aligned lists (`16dp` section gaps on Stats/Home, clear padding inside cards) with zero overlapping chart labels.
