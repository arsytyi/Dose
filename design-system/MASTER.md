# Dose design system

Source of truth for how Dose looks. Code tokens live in `lib/ui/theme.dart`; screens use `Theme.of(context)` and these tokens, never raw hex values. Rules follow the UI UX Pro Max checklist.

## Direction

Calm, clinical but friendly health utility. Material 3, flat surfaces with tonal layers, no shadows on cards and no decorative effects. The most important information on every screen is "what to take and when", so time and dose get the strongest type.

## Color

Seed: teal `#2E7D6B` (trust, health, not alarming). Material 3 generates the full light and dark schemes from it; dark mode uses the tonal dark scheme, not inverted colors. Since v0.16 a few roles are overridden (`_Surfaces` in `theme.dart`), everything else stays generated so dialogs, switches and fields match:

| Role | Light | Dark | Used for |
|---|---|---|---|
| surface | `#EFF3F1` | `#0F1413` | screen background (neutral, no green tint) |
| surfaceContainerLow | `#FFFFFF` | `#18201E` | flat cards, tile groups, bottom sheets |
| surfaceContainer | `#E5EBE8` | `#141B19` | done doses (step back), panels in sheets, navigation bar |
| primary | `#1F6F5E` | `#7AD4BF` | FAB, main buttons, upcoming times |
| secondaryContainer | generated | generated | hero blocks (progress, adherence, Dose Pro), tonal icons, Pro badge |

Cards are separated from the background by tone only (about 1.12:1 in both themes). Do not put a white card on a lighter background than `#EFF3F1`: it disappears.

| Role | Use |
|---|---|
| primary / onPrimary | Main action per screen (FAB, Save), upcoming dose times |
| surface / onSurface | Screen background and main text |
| onSurfaceVariant | Secondary text (subtitles, hints) – still ≥4.5:1 |
| outline | Past/inactive state, always paired with a text label |
| error / errorContainer | Validation problems, destructive actions |

Medication colors (`medColors`) are user-chosen identification colors. They are always shown together with the medication's name, never as the only signal.

Accents (`Accents` theme extension in `lib/ui/theme.dart`): a few bright touches on top of the teal, never on large surfaces. Light values are dark enough for text on light surfaces; dark values are lighter tones.

| Token | Light | Dark | Used for |
|---|---|---|---|
| good | `#16753E` | `#6FD39A` | taken, days ≥ 90%, progress ring |
| warn | `#A65F00` | `#F5C04A` | skipped, days 60–89% |
| bad | `#C4413C` | `#FF8A80` | not marked, days < 60% |
| flame | `#E8590C` | `#FFA24D` | streak |
| morning / afternoon / evening / night | `#D9731A` / `#B88A00` / `#5B55D6` / `#3F64C8` | `#FFB36B` / `#FFD45C` / `#A9A4FF` / `#8FB4FF` | day-part icons |

Fill versions for bars, rings and the days bar (non-text, at least 3:1 against the background): `goodFill` `#1E8E5A` / `#6FD39A`, `warnFill` `#C97524` / `#F2B45C`, `badFill` `#D14343` / `#FF8A80`. Text and icons keep `good`/`warn`/`bad` above, which reach 4.5:1 (`#D9822B` was rejected for text: 2.9:1 on white).

Rules: an accent always sits next to a number, label or icon that says the same thing. Today's bar in the daily chart stays teal until the day is over. Per-medication bars use the medication's own color. Settings icons all use one calm teal circle (`TonalIcon`, secondaryContainer): they carry no meaning, so they get no color. The compatibility icon is green for a good pair and red for a warning, always with the sentence next to it.

## Typography

System font (Roboto on Android) with Material 3 type roles:

- Dose times: `titleLarge`/`titleMedium`, weight 600, tabular figures.
- Section headers: `titleSmall` in primary.
- Body: `bodyLarge` 16sp, list subtitles `bodyMedium`.
- Screen titles (app bar): 24sp weight 600 on the four tabs (`tabTitleStyle`), 22sp weight 600 on detail screens so long names fit. Long dates on Today shrink to fit instead of being cut.
- Navigation bar labels: 12sp, weight 600 on the current tab, 500 otherwise.
- No orphan words: a list subtitle puts stock on its own line; stock dates drop the year when it is the current one.
- Supports system font scaling; text wraps instead of truncating where it carries meaning.

## Spacing and shape

- 4/8dp rhythm: 4, 8, 12, 16, 24, 32. Screen gutter 16dp. Section gap 24dp.
- Corner radius: 20dp (`Radii.large`) for cards, 12dp for inputs, full for avatars and chips.
- Lists leave 96dp bottom inset so the FAB never covers the last row.

## Interaction

- Touch targets ≥48dp; icon-only buttons always have a tooltip (accessible name).
- One primary action per screen (FAB or Save). Delete lives in an overflow menu or app bar, in error color, and always asks for confirmation.
- Material ripple for press feedback. Default Material motion; button groups animate shape and color in 200ms easeOutCubic.
- Forms: visible labels, required fields marked with *, errors shown next to the problem with a clear fix.

## Navigation

Bottom navigation bar with three top-level destinations (Today, Medications, Settings), icon + label, active state highlighted. Detail screens push on top with a standard back arrow.

## Expressive components (v0.15)

Material 3 Expressive style, built in `lib/ui/expressive.dart`:

- `TileGroup`: tiles of one section as separate flat cards in `surfaceContainerLow`, 2dp apart. Outer corners of the group 20dp, inner corners 4dp. Used for Medications, every Settings section, every section of the medication screen, Stats by medication and the Dose Pro features.
- `ButtonGroup`: connected single-choice buttons, 48dp high, 2dp apart. The chosen one is `primary`, fully rounded, bold; the others `secondaryContainer` with 8dp inner corners. Used for the 7/30/90 day period, theme and snooze length. Exposes button + selected semantics.
- `WavyProgressRing`: today's progress on the Today tab. Filled part is a gentle wave in the `good` accent, the rest is a plain track with a small gap.
- Navigation bar is 68dp high.

## Components added in v0.16

- `ButtonGroup` replaces every `SegmentedButton` (medication analysis period, medication kind, guide supplements/drugs).
- Dose sheet: each medication on a `surfaceContainer` panel with its status once, as a tinted pill (`StatusChip(pill: true)`). Actions: Taken (filled) > Snooze (tonal) > Skip (text). A running-low medication shows a row that opens its screen.
- `LowStockChip(days:)`: "Running low · 5 days" on the Today dose card (today only), in the Medications list and in the stock card. Replaces the Today restock banner; the daily restock notification stays.
- `ProBadge`: small "Pro" pill with a lock in secondaryContainer for locked features. Dose Pro screen: hero block, features in a TileGroup with tonal icons, the free-forever note in an outlined card.
- Language: one row with the current language; the five choices open in a bottom sheet.
- Medication analysis: two-line header (name, course day · schedule), days with doses as one proportional bar with a numbered legend, stock as one row that opens the medication.
- Stats: period buttons pinned above the list; a hairline appears under them once the list scrolls.
