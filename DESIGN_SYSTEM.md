# DESIGN_SYSTEM.md — Student OS

Premium, restrained Material 3 system. One source of truth:
`lib/core/theme/tokens.dart` + `lib/core/theme/app_theme.dart`.
Screens must read tokens or `Theme.of(context)` — never hardcode hex.

## 1. Palette

| Token | Light | Dark | Usage |
|---|---|---|---|
| Midnight navy `#0A0F24` / `#0B1226` | — | background | Dark theme background, inverse surfaces |
| Off-white `#F7F8FA` | scaffold bg | — | Light theme background |
| Primary indigo `#5B5BD6` | primary | — | Light primary |
| Primary violet `#7C7CF4` | — | primary | Dark primary |
| Slate 900/700/500/300/100 | text scale | muted text | Headings / body / captions / borders |
| Success `#16A34A` | both | both | Positive states |
| Warning `#D97706` | both | both | Alerts, fee balances |
| Error `#DC2626` | both | both | Errors, destructive actions |

No excessive gradients, no glassmorphism, no random colours. Surfaces are
flat with a hairline `outlineVariant` border (elevation 0 cards).

## 2. Type

- Material 3 type scale (`display/headline/title/body/label`).
- System font (Roboto on Android). No downloaded fonts in Phase 1.
- Headings `w700`, section titles `w700` at `titleMedium`, body at
  `bodyMedium`, captions at `bodySmall` in `onSurfaceVariant`.

## 3. Spacing & shape

- 8pt grid: 4 / 8 / 12 / 16 / 24 / 32 / 48.
- Radii: S 12, M 16 (cards, buttons, inputs), L 20, XL 28 (pills).
- Minimum touch target 48dp (Android guidance, mobile-design skill).
- Screen padding 16; section gaps 24; card gaps 12.

## 4. Themes

- `AppTheme.light` / `AppTheme.dark`: explicit `ColorScheme`s.
- `AppBar` flat (elevation 0), `NavigationBar` with `primaryContainer`
  indicator, `FilledButton` min height 48, inputs with 16dp radius and a
  2dp primary focus border, floating `SnackBar` with 16dp radius.
- Theme switching: Settings → System / Light / Dark (persisted).

## 5. Components (`lib/shared/widgets/`)

| Widget | Purpose |
|---|---|
| `AppCard` | Standard card; optional `onTap` (InkWell) |
| `StatCard` | Icon + big value + label + subtext |
| `SectionHeader` | Title + optional action button |
| `LoadingSkeleton` | Grey placeholder blocks while "loading" |
| `ErrorState` | Icon + message + Retry button |
| `EmptyState` | Icon + title + message + optional action |
| `DemoBanner` | "DEMO DATA — not real records" chip |
| `OfflineBanner` | Red offline strip at top of the shell |
| `ResponsiveBody` | `<600dp` single column; `>600dp` centred 720dp max width |

## 6. States & feedback

- Every list/async surface shows loading, error or empty — never blank.
- Destructive actions (delete task, sign out) use confirmation dialogs.
- Success/failure feedback via `SnackBar`.
- All demo content carries the `DemoBanner` chip.

## 7. Responsive & accessibility

- `LayoutBuilder` breakpoint at 600dp; content capped at 720dp centred.
- Verified by widget tests at 360×640 and 411×914 (no overflow).
- 48dp targets, keyboard-aware layouts (scrollable forms), semantic
  labels on icon buttons (`tooltip`), sufficient contrast in both themes.

## 8. Rules for future work

1. Add a token before adding a hex value anywhere.
2. New screens reuse `AppCard`/`SectionHeader`/states — no bespoke cards.
3. New colours need a light AND dark value.
4. Test every new screen at 360×640 (smallest supported width).
