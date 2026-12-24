# Design Guidelines

Visual identity reference for FlatPlan's UI. All new screens and components **must** follow these guidelines to keep the app cohesive.

## Theme Architecture

The centralized theme lives in `lib/src/app_theme.dart` and exposes `AppTheme.darkTheme` (primary) and `AppTheme.lightTheme`. Dark mode is the default (`ThemeMode.dark` in `main.dart`). **Outfit** is the app-wide typeface; **Google Sans** draws the Cyrillic and Georgian text Outfit has no letters for (see Typography).

## Color Palette

| Token | Hex | Usage |
|---|---|---|
| Scaffold | `#121218` | Page / window background |
| Surface | `#1A1A24` | Sidebar, modal overlays |
| Surface Container | `#1E1E2E` | Cards, panels, input fills |
| Surface Container High | `#252532` | Hover states, secondary fills |
| **Primary (gold)** | `#D4A84B` | CTA buttons, selected nav, progress bars, accent icons |
| Primary light | `#E5BF6A` | On-primary-container text |
| **Secondary (teal)** | `#5A8F7B` | Spent-amount indicators, secondary badges |
| **Error (coral)** | `#E07A5F` | Over-budget states, destructive actions |
| On-surface | `#E8E6F0` | Primary text |
| On-surface-variant | `#9D9BAA` | Labels, muted text, secondary icons |
| Outline | `#3A3A4A` | Visible borders, focused input stroke |
| Outline variant | `#2A2A38` | Subtle borders, dividers |

### Card Tint Backgrounds

Used on `SummaryCard` for visual differentiation:

| Name | Hex | Applied to |
|---|---|---|
| `cardGold` | `#3D351F` | Total Budget card |
| `cardTeal` | `#1D3129` | Total Spent card |
| `cardGreen` | `#1F3325` | Remaining card |
| `cardCoral` | `#3D2420` | Error / over-budget card |

## Typography

- **Family**: Outfit, bundled as a variable font (`assets/fonts/Outfit-VariableFont_wght.ttf`), not fetched at runtime
- **Companion**: Google Sans, listed after Outfit in the theme's `fontFamilyFallback` (`lib/src/app_fonts.dart`). Outfit draws Latin letters and every digit, so amounts and Latin text look the same in every language; Google Sans draws only what Outfit lacks: Cyrillic (Russian, Ukrainian, and what Google Sans has of the other Cyrillic letters, such as Serbian, Kazakh or Belarusian), Georgian, the combining accents (a stressed а́), and ₽ ₴ ₾ ₺ №. It was picked for its round, geometric letters, the closest to Outfit's: its Cyrillic x-height is 7 % above Outfit's, its Georgian 2–5 %. Flutter cannot scale a fallback font, so that step is visible in a mixed line ("Хранилище GitHub 2026") and accepted.
  - Never put Google Sans first or use it on its own: Latin text stays Outfit.
  - The fallback is set on every style of the theme's text theme, not only on `ThemeData`: Material's Linux typography gives each style its own fallback list (Ubuntu, DejaVu Sans, …), which would otherwise win. A text style built outside the theme inherits it; a component style copied from the text theme carries it.
  - The bundled file is built by `tool/fonts/build_companion.sh` from a pinned google/fonts commit: cut down to those characters, keeping the whole weight axis (400–700) with its other axes fixed, and given Outfit's line metrics, so a Cyrillic or Georgian line is as tall as a Latin one. Two runs give the same bytes. A language in a script neither font covers: add its Unicode range to `UNICODES` in that script, rebuild, and add its letters to the coverage test in `test/app_fonts_test.dart`.
  - Both fonts are under the SIL Open Font License; their texts ship as assets and show on the licence page (Settings → About → Open-source licenses).
- **Hero numbers** (amounts): `headlineMedium`, bold
- **Section titles**: `titleLarge`, bold, with a leading accent icon
- **Body text / labels**: `bodyMedium`, regular weight, `onSurfaceVariant` color
- **Small captions**: `bodySmall`, muted

## Component Standards

### Cards / Containers
- Border radius: **16 px**
- Background: `surfaceContainerLow` (or a tint from the card palette)
- Border: 0.5 px `outlineVariant` at 30-40 % opacity
- Shadow: multi-layer (`black @30 % / 12 blur / 4 offset` + `black @15 % / 4 blur / 1 offset`)

### Buttons (Elevated)
- Background: gold `#D4A84B`, text: dark `#1A1400`
- Border radius: **12 px**
- Padding: 24 h × 14 v
- Elevation: 0 (flat)

### Inputs
- Filled, `surfaceContainerHigh` fill
- Border radius: **12 px**
- Focused border: gold 1.5 px
- Error border: coral 1 px, 1.5 px while focused; the error text stands under the field

### Sidebar Navigation (`AppShell`)
- Width: **220 px**, full-height dark surface panel
- Top: FlatPlan branding (wallet icon in rounded badge + bold title)
- Items: icon + label in a `Row`, 12 px rounded `Material` highlight (gold @ 12 % opacity when selected)
- Order: Today, Stats, then "+ Next period" and the period list; Settings sits at the bottom, under the vault switcher
- Hover: gold @ 6 % opacity
- "+ Next period": a full-width outlined button (gold text, gold @ 50 % border, 12 px radius, 14 × 10 px padding, 12 px side inset) between Stats and the period list. It sits above the list because periods sort newest first, and stays outlined so it does not compete with the selected nav item.

### Category Tiles
- Animated hover background transition (180 ms ease-out)
- Heat progress bar: 6 px height, 6 px border radius
- Colors: gold (normal) → amber (> 85 %) → coral (over-budget)

### Budget Scale (`CategoryBudgetScale`)
- Headline figures: first 26 px bold, second 20 px bold, each over a 12.5 px label and an optional 12 px line; a column at least 168 px wide with a 28 px gap to the card, or a `Wrap` above the card (28 × 12 px spacing) when stacked
- Card: `surfaceContainer`, 0.5 px `outlineVariant` border, 16 px radius; padding 10 top, 18 sides, 14 bottom (10 / 14 / 12 stacked); row labels in a 62 px column (54 stacked), scaled with the text so a label never breaks mid-word, with a 12 px gap (8 stacked)
- Bars: 14 px high, 6 px radius; the Budget bar has no track, the Forecast bar has an `outlineVariant` one, so the room left under the limit shows against the card; slices are cut with 2 px gaps in the card colour, only when there are 2–30 and each is at least 6 px wide; a non-zero segment is at least 3 px wide
- Colours, all from the `ColorScheme`: spent `secondary`; over the limit `error`; small-purchase reserve `onSurfaceVariant` @ 45 %; shops and remaining `primary`; projected `secondary` @ 38 %; projected beyond the limit hatched at 135° (5 px `error`, 4 px `error` @ 50 %); limit mark `onSurface`, 2 px wide, 5 px past each edge of the bar; "under the limit" `onSecondaryContainer`
- Amounts in whole units; an amount under one unit that a warning names ("over the limit", "over budget", "under the limit") keeps its cents
- Legend: 12 px `onSurfaceVariant` with values in w600 `onSurface`, an 8 px dot (3 px radius) before each item, in a `Wrap` with 18 × 2 px spacing; warnings are said in words as well as in coral
- Limit label: 12 px w600 `onSurface`, right of the mark when at least 120 px of the bar and the label's own width remain there, left of it otherwise, never outside the card

### Section Headers
- Pattern: `Icon` (18 px, primary color) + `SizedBox(width: 8)` + `Text` (titleLarge, bold)

## Spacing Conventions

| Context | Value |
|---|---|
| Page padding (horizontal) | 32 px |
| Page padding (vertical) | 8–20 px |
| Between summary cards | 16 px |
| Between category tiles | 8 px (4 px padding each side) |
| Section gap | 32–36 px |
| Sidebar item horizontal padding | 12 px |
| Card internal padding | 16–20 px |

## Accessibility

- Text contrast ratio ≥ 4.5 : 1 on all surface backgrounds (verified for `onSurface #E8E6F0` on `#121218` scaffold and `#1E1E2E` cards)
- All interactive elements have `InkWell` / `Material` wrappers for keyboard focus and hover feedback
- Icon-only elements are always paired with text labels (sidebar, section headers)
