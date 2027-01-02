# soco Design Direction

## Identity & Dials

- **Product:** soco ("The Social Coffee app"), a local-first precision home barista utility for managing equipment, beans, and recipes.
- **Visual Language:** Swiss / Industrial Minimal inspired by Braun and Fellow precision coffee hardware.
- **Dial:** `ENERGY 1 / RHYTHM 2 / MOTION 1`
  - **ENERGY 1 (Calm):** Utilitarian clarity at the espresso bar without visual noise.
  - **RHYTHM 2 (Balanced):** Consistent `4pt/8pt` grids with deliberate variation across 4-tile core metrics, 2-column wide lists, and structured form panels.
  - **MOTION 1 (Minimal):** Instant mechanical feedback (`NoSplash.splashFactory`), zero decorative entrance loops, and static loading icons under `prefers-reduced-motion`.
- **Identity Motif:** `1px` hairline structural panels (`elevation: 0`) paired with `FontFeature.tabularFigures()` numerical readouts and a single burnt-orange / crema-amber accent.

## Written Rationale for Major Decisions (R-31)

- **Color Palette (`lib/src/core/theme/app_colors.dart`):**
  - Warm Swiss paper light canvas (`#F7F6F3` / `#FFFFFF`) and low-glare anodized graphite dark canvas (`#111110` / `#1A1A18`) give high readability on bright counters and dim morning bars alike.
  - One restrained crema-amber accent (`#C2410C` light / `#F97316` dark) marks primary CTAs, active filters, and brew ratios (`>= 4.69:1` on `accentSubtle`).
  - Structural dividers and passive card frames stay quiet (`border`: `#D8D5CE` light / `#2E2E2A` dark), while interactive control outlines use `controlBorder` (`#85827B` light / `#76746C` dark, `>= 3.28:1` across all surfaces) to satisfy WCAG 1.4.11 non-text contrast.
  - Keyboard focus indicators render explicit `1.5px` high-contrast rings (`focusRing` on surface controls, `borderStrong` on solid accent buttons) in both themes.
- **Typography (`lib/src/core/theme/app_typography.dart`):**
  - Uses the platform Neo-Grotesk system sans-serif stack (`SF Pro`, `Cantarell`, `Roboto`, `Segoe UI`) with `FontFeature.tabularFigures()` on metrics and date numerals so columns align without shipping heavy offline webfont assets.
  - `bodyLarge` is set to `16px` so editable inputs remain comfortable and avoid mobile-web auto-zoom on focus.
  - Wide-tracked `11px` uppercase `microLabel` is restricted to short fixed instrument legends (`DOSE`, `YIELD`, `RATIO`, `TARGET TIME`, section headers); dynamic user-entered names (roasters, equipment titles) render in natural case.
- **Geometry & Radii (`lib/src/core/theme/app_radius.dart`):**
  - Rectangular industrial radius scale (`4dp` tags, `6dp` controls, `8dp` cards, `10dp` dialogs, `12dp` Linux GNOME window corners). Pill capsules (`999dp`) are avoided on badges and buttons to preserve crisp Swiss geometry.
- **Spacing & Responsive Reflow (`lib/src/core/theme/app_spacing.dart`):**
  - Strict `4pt/8pt` scale with `48x48dp` minimum touch targets and explicit spacing between adjacent actions.
  - Three responsive bands: compact single-column mobile (`< 680px` list / `< 440px` stacked form rows), 2-column tablet/desktop list grids (`>= 680px`), and `NavigationRail` desktop shell (`>= 720px`, centered up to `1040px`).
- **Icon Vocabulary (`app_shell_scaffold.dart`, `equipment_type_ui.dart`, `roast_level_widgets.dart`):**
  - Each domain category carries a distinct glyph: `Icons.coffee_maker_outlined` (Espresso Machine), `Icons.cyclone_outlined` (Grinder burrs, distinct from Beans), `Icons.precision_manufacturing_outlined` (All-in-One), `Icons.local_cafe_outlined` (Brewer), `Icons.grain_outlined` (Beans).
  - `Icons.star` / `Icons.star_outline` is reserved solely for the 1-tap recipe Favorites status indicator and filter toggle.
  - Bean roast level uses a custom geometric 5-bean pictogram (`RoastLevelIndicator` / `RoastLevelPicker`: flat rotated oval with S-crease, `inkPrimary` filled / `controlBorder` outlined) because Material Icons lacks a single coffee-bean glyph and `Icons.grain` represents the Beans category.
- **Settings Hub & Per-Page Display Settings (`settings_screen.dart`, `appearance_settings_screen.dart`, `data_settings_screen.dart`):**
  - The root `/settings` screen is strictly a navigation hub organized into `PREFERENCES`, `DATA & BACKUP`, and `ACCOUNT & PRIVACY`; trailing chevrons appear **only** on rows that open another page (action rows like export, import, and wipe inside `/settings/data` omit chevrons).
  - `/settings/appearance` separates global `THEME` controls from per-page groups (starting with `BEANS` -> `Compact cards`, persisted via `beans_card_detailed`), keeping list AppBars minimal and avoiding shared cross-page density toggles.
- **Copy & Tone:**
  - Direct, plain-spoken barista utility prose in sentence case, zero em dashes, zero buzzwords, and honest placeholders for unimplemented cloud features or pending legal copy.
