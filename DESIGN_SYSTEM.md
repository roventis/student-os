# DESIGN_SYSTEM.md — Student OS (Phase 1.8)

Surface-based Material 3 system ("Calm Academic Premium"). One source
of truth: `lib/core/theme/tokens.dart` (`AppTokens`, `SurfaceTokens`,
`SurfaceVariant`, `AppMotion`) +
`lib/core/theme/typography.dart` (`AppTypography`) +
`lib/core/theme/app_theme.dart` (`AppTheme.light` / `AppTheme.dark`) +
`lib/shared/widgets/surface/` (the component library — see §7a) and
the shared content-row widgets in `lib/shared/widgets/` (§7b).
Screens must read tokens or `Theme.of(context)` — never hardcode hex,
font sizes, radii or durations in a screen.

Phase 1.8 replaced the Phase 1.6 glassmorphic system with opaque
surfaces. What changed and why: translucent, blurred surfaces made
text contrast depend on whatever happened to sit behind the card
(the gradient + ambient orbs), cost one `BackdropFilter` per surface,
and read as artificial on a real device. The new system keeps the
brand and the palette (midnight navy / indigo identity, system font
Roboto on Android, no bundled fonts) and changes the material only:
every fill is opaque, every edge is a hairline border, shadows are
small and restrained. Dark is separately designed (deep midnight
`#080D20`, navy surfaces `#101A35`, lighter tonal primaries) and
light is separately designed (soft ivory `#F5F3EE`, white opaque
surfaces, fine neutral borders, dark readable text, restrained
indigo highlights) — neither is an inversion of the other. No dynamic
colour, no seed scheme — light and dark are explicit, independently
controllable `ColorScheme`s. No new dependencies.

The full design rationale, including the skill guidance it follows
and the dark-theme reasoning, lives in
`docs/design/phase-1.8-design-system.md`; this file is the concise
normative spec.

## 1. Colour roles

### 1a. Primary / secondary / tertiary

| Role | Light | Dark |
|---|---|---|
| Primary | `#5146D8` (indigo) | `#8378FF` (electric violet) |
| On primary | `#FFFFFF` (6.53:1) | `#0A0F24` (5.51:1) |
| Primary container | `#E3E1FB` | `#2A2A5E` |
| On primary container | `#221D5C` (11.75:1) | `#E4E4FB` (10.55:1) |
| Secondary | `#0E7490` (deep cyan) | `#54C8E8` (cool cyan) |
| On secondary | `#FFFFFF` (5.36:1) | `#0A0F24` (9.76:1) |
| Secondary container | `#CDEFF8` | `#143A4A` |
| On secondary container | `#0C4A5E` (8.02:1) | `#B3E9F7` (9.18:1) |
| Tertiary | `#7C3AED` (violet) | `#A5A6F5` (light violet) |
| On tertiary | `#FFFFFF` (5.70:1) | `#0A0F24` (8.47:1) |
| Tertiary container | `#EDE9FE` | `#2E2E5E` |
| On tertiary container | `#3B1A7A` (10.95:1) | `#E4E4FB` (10.06:1) |

Role discipline: primary is the single most important action only;
secondary takes no immediate attention; tertiary is for small
elements needing special emphasis. Never put a `container` role on
text or icons — containers are fills only; use the paired `on *`
role for content sitting on them. One restrained accent: indigo is
the only colour used for primary actions and selected states;
secondary cyan and tertiary violet are supporting roles, never
competing accents.

### 1b. Surfaces and text

| Role | Light | Dark |
|---|---|---|
| Surface (primary variant) | `#FFFFFF` | `#101A35` (dark navy) |
| Surface container (secondary variant) | `#EFEDE6` | `#131C38` |
| Surface elevated (floating variant) | `#FFFFFF` | `#1F2A4D` |
| On surface (textPrimary) | `#0F172A` (slate 900) | `#F4F6FF` (soft white) |
| On surface variant (textSecondary) | `#475569` (slate 600) | `#A5B0CB` (muted blue-grey) |
| Scaffold background | `#F5F3EE` (soft ivory) | `#080D20` (deep midnight) |
| Surface dim | `#F7F5F0` | `#0A1024` |
| Surface bright | `#FFFFFF` | `#1F2A4D` |
| Surface container lowest | `#FFFFFF` | `#0A1024` |
| Surface container low | `#F7F5F0` | `#0A1024` |
| Surface container high | `#E6E2D6` | `#182242` |
| Surface container highest | `#DAD5C6` | `#1F2A4D` |
| Disabled / inactive text | `#64748B` (slate 500) | `#94A3B8` (slate 400) |

Brand anchors: midnight navy `#0A0F24`, deep midnight `#080D20`,
dark navy `#101A35`, soft ivory `#F5F3EE`, off-white `#F7F8FA`.
Slate scale: 900 `#0F172A`, 700 `#334155`, 500 `#64748B`,
300 `#CBD5E1`, 100 `#F1F5F9`.

### 1c. Semantic colours

Base colours are for icons, fills and graphics (3:1 non-text
threshold). The `*Text` variants are the 4.5:1-safe colours for body
text — use those for any semantic text on a surface. Badge fills are
the `*Container` pairs (icon + text inside, never colour alone).

| Meaning | Base light / dark | Text light / dark | Container light / dark (on-container) |
|---|---|---|---|
| Success | `#16A34A` / `#4ADE80` | `#15803D` (5.02:1) / `#4ADE80` (9.87:1) | `#DCFCE7` (`#14532D`) / `#14532D` (`#BBF7D0`) |
| Warning | `#D97706` / `#FBBF24` | `#B45309` (5.02:1) / `#FBBF24` (10.30:1) | `#FEF3C7` (`#78350F`) / `#78350F` (`#FDE68A`) |
| Error | `#DC2626` / `#F87171` | `#DC2626` (4.83:1) / `#F87171` (6.22:1) | `#FEE2E2` (`#7F1D1D`) / `#450A0A` (`#FECACA`) |
| Info | `#0284C7` / `#38BDF8` | `#0369A1` (5.93:1) / `#38BDF8` (8.03:1) | `#E0F2FE` (`#0C4A6E`) / `#0C4A6E` (`#BAE6FD`) |
| Neutral | — | — | `#F1F5F9` (`#334155`) / `#1E2745` (`#E2E8F0`) |

Error role (ColorScheme): error `#DC2626` / `#F87171`,
onError `#FFFFFF` / `#0A0F24`, errorContainer `#FEE2E2` / `#450A0A`,
onErrorContainer `#7F1D1D` / `#FECACA`.

### 1d. Borders, inverse, shadow, scrim

| Token | Light | Dark |
|---|---|---|
| `outlineVariant` (hairline card/divider) | `#E4E1D8` | `#24304F` |
| `outline` (decorative only) | `#C9C4B4` | `#3B4767` |
| `outlineStrong` (3:1+ boundary, e.g. inputs) | `#64748B` (4.76:1) | `#94A3B8` (6.71:1) |
| Inverse surface / on inverse surface | `#0A0F24` / `#F7F8FA` | `#F7F8FA` / `#0A0F24` |
| Inverse primary | `#8378FF` | `#5146D8` |
| Shadow | `#1A0A0F24` (10% navy) | `#40000000` |
| Scrim | `#660A0F24` | `#99000000` |

Use `outlineVariant` on dividers and multi-element components;
`outline` only where a boundary needs 3:1 against surface — then use
`outlineStrong` instead. Never use `outline` as a text colour.
Surface edges use `outlineVariant` (see §2).

### 1e. Contrast (WCAG 2.2 AA — verified numerically)

`test/surface_contrast_test.dart` computes every ratio below from
the real token constants. Because every fill is opaque, the fill
*is* the colour the text sits on — no compositing over a background
is needed. Targets: 4.5:1 normal text, 3:1 large text and non-text.
If a token changes, the test fails until the doc and the token agree
again.

**Text on surfaces (all three variants, both themes)**

| Pair | Ratio |
|---|---|
| Primary text light: slate 900 on white / on ivory / on container / on container-highest | 17.85:1 / 16.10:1 / 15.24:1 / 12.17:1 |
| Primary text dark: `#F4F6FF` on `#101A35` / on `#080D20` / on container / on container-highest | 15.95:1 / 17.89:1 / 15.57:1 / 13.01:1 |
| Secondary text light: slate 600 on white / on ivory / on container-highest | 7.58:1 / 6.83:1 / 5.17:1 |
| Secondary text dark: `#A5B0CB` on `#101A35` / on `#080D20` / on container-highest | 7.92:1 / 8.88:1 / 6.46:1 |
| Disabled text light / dark on surface | 4.76:1 / 6.71:1 |
| `outlineStrong` boundary light / dark on surface | 4.76:1 / 6.71:1 |
| Primary accent light on surface (large text / icons, 3:1) | 6.53:1 |
| Primary accent dark on surface (large text / icons, 3:1) | 4.99:1 |

Rules that follow from the numbers:

- Text on a surface uses the theme's `onSurface` /
  `onSurfaceVariant` colours only. Primary-coloured **body** text on
  a surface is not allowed — primary is for icons and large text
  (3:1) on a surface.
- Colour is never the sole means of conveying information:
  attendance Present/Absent has icon + label as well as colour, error
  states have text as well as red, unread notifications have a dot +
  semibold title, not colour alone.
- Badges keep **opaque** semantic container fills (see §1c) —
  `SurfaceStatusBadge` is the `StatusBadge` under the surface name.

## 2. Surface material

Three variants — the whole vocabulary. Screens pick one; they never
invent a fourth fill/shadow combination.

| Variant | Use | Fill light / dark | Border | Shadow |
|---|---|---|---|---|
| `primary` | Prominent dashboard panels, hero cards | white `#FFFFFF` / navy `#101A35` | hairline `outlineVariant` | 12 blur, y 4 |
| `secondary` | Smaller info cards, tiles, list rows | container `#EFEDE6` / `#131C38` | hairline `outlineVariant` | none |
| `floating` | Navigation, dialogs, sheets, FABs | elevated white `#FFFFFF` / `#1F2A4D` | hairline `outlineVariant` | 24 blur, y 8 |

Recipes live in `SurfaceTokens` (primitives) and resolve through
`SurfaceMaterial.of(context, variant)` (variant + brightness → one
recipe). Widgets read `SurfaceMaterial`; they never recompute a
recipe.

**Background system:** there is none beyond the theme scaffold
background — `SurfaceScaffold` is a plain `Scaffold` on
`#F5F3EE` (light) / `#080D20` (dark). The Phase 1.6 gradient +
ambient orbs were deleted with the glass library: with no blur and
no translucency there is nothing behind the content to paint.

**Rules (non-negotiable):**

- No `BackdropFilter` anywhere in the app. Enforced by test:
  `test/surface_test.dart` asserts zero `BackdropFilter` for every
  variant, for scaffold + card compositions, for the dark shell, and
  at app level in `test/phase16_test.dart`.
- Every fill is opaque (`alpha == 1.0` for every variant in both
  themes — enforced by test).
- Surfaces may be nested one level (a `secondary` panel inside a
  `primary` card), never deeper; never put body text on a
  `secondary` fill inside a `secondary` fill.
- A border-colour override exists for semantic edges only (e.g. the
  error colour on an invalid input field).

**What was removed (Phase 1.6 → 1.8):** `GlassVariant` /
`GlassTokens` (translucent fills, blur radii σ12/20/24, gradient +
orbs), `GlassMode` / `GlassNotifier` / `glassModeProvider` /
`GlassModeScope` and the persisted `student_os.glass_mode` key, and
the Settings "Glass effect" section. The setting was removed
outright, not migrated: it represented no legitimate user preference
beyond the material itself (a performance/aesthetic fallback for
blur, not a density or content choice). Any future display
preference (e.g. density) belongs to the redesign wave's Settings
rebuild. The orphaned preference key is removed once in
`PrefsService.init()` on upgrade.

## 3. Typography

System font (Roboto on Android). No downloaded fonts. Headings
`w700`, line heights ~1.3–1.4. Metric styles use tabular figures so
numbers do not jitter when they change. Unchanged from Phase 1.5
(the type scale was not the problem — the material was):

| Style | Size / weight / height / spacing | M3 slot | Use |
|---|---|---|---|
| `display` | 28 / w700 / 1.3 / −0.5 | displayLarge, displayMedium | Hero / display text |
| `pageTitle` | 22 / w700 / 1.3 / −0.25 | displaySmall, headlineLarge, headlineMedium | Screen title |
| `sectionTitle` | 17 / w700 / 1.35 | titleLarge | Section title |
| `cardTitle` | 15 / w600 / 1.35 | titleMedium, titleSmall | Card title |
| `body` | 15 / w400 / 1.4 | bodyLarge | Body |
| `bodySmall` | 13 / w400 / 1.4 | bodyMedium | Secondary body |
| `caption` | 12 / w500 / 1.35 | bodySmall, labelSmall | Caption / eyebrow |
| `label` | 13 / w600 / 1.35 | labelLarge, labelMedium | Label / button text |
| `metric` | 28 / w700 / 1.2, tabular | (direct use only) | Numeric (large) |
| `metricSmall` | 20 / w700 / 1.25, tabular | headlineSmall | Numeric (compact) |

Read type via `Theme.of(context).textTheme` (wired from
`AppTypography.textTheme`) or the named `AppTypography` styles —
never a bare `TextStyle(fontSize: …)` in a screen. One typeface
only: the native Android system font. No mixed typefaces, no
downloaded fonts. Emphasized type (same size, heavier weight) is
for headlines, selection states, badges and primary-button labels
only; it never becomes the whole scale. Body text is never below
12px; base body is 15px with 1.4 line height.

## 4. Spacing, shape, layout

- 8pt grid: `space4/8/12/16/20/24/32/40/48`. Named layout tokens
  (`AppTokens`): screen padding 16 (`screenPadding`), header
  spacing 16 (`headerSpacing`), section spacing 24
  (`sectionSpacing`), card padding 16 (`cardPadding`), panel
  padding 12 (`panelPadding`), list-item spacing 12
  (`listItemSpacing`), form spacing 16 (`formSpacing`), bottom-nav
  clearance 16 (`bottomNavClearance`). Screens use the names, never
  raw numbers.
- Radii: S 12, M 16 (cards), L 20, XL 28 (pills/chips); button 14,
  input 14, sheet/dialog 28, hero 32, full 999 (pills). Nested radii
  rule: `inner = outer − padding`; never reuse a parent's radius on
  its child. Large/full corners are for hero and pill elements only
  — never on information-dense cards.
- Minimum touch target 48dp (`AppTokens.minTouchTarget`), absolute:
  no premium treatment may shrink a target below it; minimum 8dp
  gap between targets.
- Breakpoint 600dp (`AppTokens.compactMaxWidth`); content capped at
  720dp centred (`AppTokens.contentMaxWidth`). Layout decisions from
  `LayoutBuilder` + `constraints.maxWidth` only — never from device
  type or orientation. Above 600dp, stat cards use a
  `GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent`
  instead of stretching single-column cards.
- Safe areas: fixed headers, tab bars and CTA bars respect top/bottom
  safe areas; scroll content is never hidden behind the bottom nav
  (the shell keeps `extendBody: false`, §6).

## 5. Motion

Single reconciled palette (`AppMotion`). Durations: micro 140ms
(120–180 band), press 160ms, card 240ms (180–260 band), screen
280ms (240–320 band), onboarding 350ms, hero 400ms (350–450 band),
stagger step 40ms, stagger total budget 480ms (< 500ms ceiling).
Curves: `standard` = M3 emphasized easing
(`Curves.easeInOutCubicEmphasized`), `emphasizedDecelerate`
(`Curves.easeOutCubic`) for entrances, `emphasizedAccelerate`
(`Curves.easeInCubic`) for exits. Entrances run 30–50% longer than
exits. The stagger values are our design decision, not M3 values —
M3 publishes no stagger timings.

Personality: Premium (350–600ms, emphasized easing, 0% overshoot)
for hero moments and page transitions; Corporate (200–400ms) for
everyday UI. One archetype per surface, never Playful/Energetic
bounce in this app.

Rules:

- Animate `transform` and `opacity` only (GPU-composited); never
  width/height/top/left. Micro-interactions live in 100–250ms;
  anything over ~400ms feels laggy for a tap response.
- Implicit first (`AnimatedContainer` / `AnimatedOpacity` /
  `AnimatedSwitcher` / `TweenAnimationBuilder`); an explicit
  controller only where control is genuinely needed, always disposed.
- Stagger: dashboard hero groups only, 20–40ms per item, total
  budget < 500ms. Never stagger lists the user scrolls repeatedly
  (tasks, schedule, notifications) — entrance animation on every
  rebuild is noise.
- Reduced motion: every entrance checks `motionEnabled(context)`
  (`MediaQuery.disableAnimations`) and skips instantly to its final
  state when false. Keep opacity/state changes, drop large movement.
- Hero moments: one or two per product, maximum — onboarding/role
  picker hero and the student-dashboard header. No hero treatment on
  any other screen. Shared-element (Hero) transitions: unique stable
  tags, similar widget trees on both routes.
- Never linear for spatial movement (linear only for
  spinners/progress); never opacity-only for important state changes
  — combine with position or scale.

## 6. Themes

- `AppTheme.light` / `AppTheme.dark`: explicit `ColorScheme`s built
  entirely from `AppTokens` (no seed, no dynamic colour).
- `AppBar` flat (elevation 0), `NavigationBar` theme is the opaque
  surface colour with a `primaryContainer` indicator,
  `FilledButton` min height 48, inputs with 14dp radius and a 2dp
  primary focus border, floating `SnackBar` with 16dp radius,
  dialogs/sheets with 28dp top radius and a hairline border.
- Theme switching: Settings → System / Light / Dark (persisted in
  SharedPreferences via `themeProvider` / `PrefsService`).
- The scaffold background is the plain theme background
  (`#F5F3EE` / `#080D20`); `SurfaceScaffold` paints no background
  beyond it.
- The app shell (`_AppShell` in `lib/app/router.dart`) renders
  `SurfaceScaffold` + `SurfaceNavigationBar`. **The shell keeps
  `extendBody: false`**: with it true, the body (and nested screens'
  FABs / bottom input rows) extends under the nav bar and the bar
  covers them and intercepts their taps. A screen that wants content
  under chrome opts in per-screen with bottom padding — never by
  flipping the shell.

## 7. Components

Import the surface library through its barrel — never the individual
files:

```dart
import 'package:student_os/shared/widgets/surface/surface.dart';
```

### 7a. Surface components (`lib/shared/widgets/surface/`)

| Widget | File | Purpose |
|---|---|---|
| `SurfaceSurface` | `surface_surface.dart` | **The primitive.** One opaque fill + hairline border + restrained shadow. `variant`, `padding`, `borderRadius`, `borderColor` (override, e.g. error), `onTap`, `semanticLabel`. No blur. |
| `SurfaceMaterial` | `surface_surface.dart` | Resolved recipe: `SurfaceMaterial.of(context, variant)` → fill / border / shadows. Widgets read this, never raw values. |
| `SurfaceScaffold` | `surface_scaffold.dart` | App-level scaffold: plain theme background + body. `body`, `appBar`, `bottomNavigationBar`, `floatingActionButton`, `extendBody` (default false — see §6). |
| `SurfaceCard` | `surface_cards.dart` | Standard content surface (`primary` by default). Same API shape as `AppCard`: `child`, `variant`, `padding`, `onTap`, `semanticLabel`. |
| `SurfacePanel` | `surface_cards.dart` | Smaller, calmer surface (`secondary`, 12dp padding) for info cards, tiles, list rows. |
| `SurfaceMetricCard` | `surface_cards.dart` | Icon chip + label + large tabular metric + subtext + optional delta chip. |
| `SurfaceChartContainer` | `surface_cards.dart` | Titled panel framing a chart/visualisation (`title`, `subtitle`, `trailing`, `child`). Ships no charting — the screen draws the chart inside. |
| `SurfaceAppBar` | `surface_chrome.dart` | `AppBar` on an opaque surface strip (rounded bottom corners). `title`, `leading`, `actions`, `centerTitle`. |
| `SurfaceNavigationBar` | `surface_chrome.dart` | Bottom navigation on an opaque floating surface strip. `selectedIndex`, `onDestinationSelected`, `destinations`. `SurfaceNavigationBar.floating` renders a centred pill with 16dp margins. |
| `SurfaceFloatingActionButton` | `surface_chrome.dart` | Opaque-surface round/rounded button (`icon`, optional `label`, `onPressed`, `tooltip`). Not a Material FAB — its surface matches the system. |
| `SurfaceDialog` | `surface_overlays.dart` | Dialog on a floating surface. `title`, `content`, `actions`; shown via `SurfaceDialog.show<T>(…)`. |
| `SurfaceBottomSheet` | `surface_overlays.dart` | Drag handle, title + Reset, scrollable content, full-width Apply. Mirrors the `FilterBottomSheet` API; shown via `showSurfaceBottomSheet<T>(…)`. |
| `SurfaceSearchField` | `surface_fields.dart` | Search input, search prefix icon, clear button while typing. Mirrors the `SearchField` API. |
| `SurfaceInputField` | `surface_fields.dart` | Labelled input. Mirrors the `AppTextField` API; `errorText` turns the surface edge into the error colour. |
| `SurfaceStatusBadge` | `surface_tiles.dart` | Pill badge, icon + text, five tones. Delegates to `StatusBadge` (same opaque semantic containers); kept under the surface name so screens use one badge spelling. |
| `SurfaceProgressIndicator` | `surface_tiles.dart` | Linear bar on a surface-container track (`value`, `color`, `semanticLabel`); `.circular` named constructor for the animated ring (`size`, `strokeWidth`, `centerLabel`). Reduced-motion aware. |
| `SurfaceNotificationTile` | `surface_tiles.dart` | Unread dot + icon, title, body, timestamp. Delegates to `NotificationItem`; kept under the surface name so screens use one tile spelling. |
| `SurfaceProfileCard` | `surface_tiles.dart` | Avatar circle (initials or icon), name, subtitle, optional trailing. Optionally tappable. |

Dashboard rows (`lib/features/dashboards/dashboard_widgets.dart`)
are the same row set renamed: `SurfaceSectionHeader`,
`SurfaceIconChip`, `SurfaceDashboardHeader`, `SurfaceSummaryBar`,
`SurfaceBarData`, `SurfaceBarChart`, `SurfaceTimetableRow`,
`SurfaceAssignmentRow`, `SurfaceAnnouncementRow`, `SurfacePersonRow`,
`SurfaceAlertRow`, `SurfaceExamCountdownCard`,
`SurfaceQuickActionTile`, `SurfaceStatTile` — same APIs, same
sections and demo data as the Phase 1.6 `Glass*` rows.

### 7b. Shared content-row widgets (`lib/shared/widgets/`) — part of the surface system

These pre-date the surface library and are already opaque,
token-driven widgets; they are the content-row half of the system,
not a competing set. The surface library is the primitive/chrome
half. One rule governs both: no raw hex, no blur, 48dp targets.

| Widget | File | Purpose |
|---|---|---|
| `AppCard` | `app_card.dart` | Standard opaque card (16dp radius, hairline border); optional `onTap` and `semanticLabel` |
| `StatCard` | `app_card.dart` | Icon chip + compact metric value + label + subtext |
| `SectionHeader` | `app_card.dart` | Title + optional action button; title is a semantics header |
| `StatusBadge` | `cards.dart` | Pill badge, icon + text, five tones (success/warning/error/info/neutral) |
| `AssignmentCard` | `cards.dart` | Subject, title, due date, status badge, priority badge |
| `TimetableItem` | `cards.dart` | Time block, subject, faculty, room; `isCurrent` gets a primary leading edge + "Now" badge |
| `SubjectCard` | `cards.dart` | Avatar initial, name, code/faculty, optional progress |
| `FacultyCard` | `cards.dart` | Initials avatar, name, department, optional contact rows |
| `AnnouncementCard` | `cards.dart` | Title, body, date, optional category badge |
| `NotificationItem` | `cards.dart` | Unread dot + icon, title, body, timestamp; unread = filled dot + semibold title |
| `PrimaryButton` / `SecondaryButton` | `buttons.dart` | 48dp tall, 14dp radius, icon + loading state, optional full width |
| `SearchField` | `fields.dart` | Search prefix icon, clear button with semantic label |
| `AppTextField` | `fields.dart` | Labelled text field; border/fill/error from the theme's `InputDecorationTheme` |
| `ConfirmDialog` | `dialogs.dart` | Title, message, cancel + confirm; destructive variant uses the error colour; destructive actions stay pushed away from the primary action |
| `FilterBottomSheet` | `dialogs.dart` | Drag handle, title + Reset, scrollable content, full-width Apply; shown via `showFilterBottomSheet` (28dp top radius, safe area) |
| `FadeSlideIn` | `motion.dart` | Fade + 12dp slide-up over `AppMotion.screen`; reduced-motion aware |
| `StaggeredEntrance` | `motion.dart` | Staggers a short list of children by `AppMotion.staggerStep`, capped at the 480ms budget; dashboard hero groups only |
| `motionEnabled` | `motion.dart` | `false` when the platform requests reduced motion |
| `LoadingSkeleton` | `states.dart` | Grey placeholder blocks + "Loading" semantics label |
| `ErrorState` | `states.dart` | Icon + "Something went wrong" + message + Retry |
| `EmptyState` | `states.dart` | Icon + title + message + optional action |
| `DemoBanner` | `demo_banner.dart` | "DEMO DATA — not real records" chip |
| `OfflineBanner` | `demo_banner.dart` | Red offline strip at the top of the shell |
| `ResponsiveBody` | `demo_banner.dart` | `<600dp` single column; `>600dp` centred 720dp max width |

Deleted in Phase 1.8 (dead code, 0 importers): `metric_card.dart`
(`DashboardMetricCard`, `AnimatedProgressRing` — superseded by
`SurfaceMetricCard` / `SurfaceProgressIndicator.circular`) and
`page_header.dart` (`PageHeader` — superseded by
`SurfaceDashboardHeader`).

### 7c. Component states

Every interactive component specifies all of these; a state that is
not visually distinguishable in both themes is a defect.

| State | Visual | Behaviour |
|---|---|---|
| Default | Spec fill/border/text for the component | — |
| Pressed | InkWell ripple within the component's radius; pressed scale 0.95–1.05 where the component animates, restored on release; never shifts layout bounds | Feedback within 80–150ms |
| Focused | 2dp primary border (inputs) / visible focus ring 2–4px, 3:1 against adjacent colours | Focus order = visual order; focus is never hidden behind sticky UI |
| Disabled | Opacity 0.38–0.5, disabled-text colour (`#64748B` / `#94A3B8`, still ≥4.5:1 on surface), no tap action, semantic disabled | Cannot be tapped; submit buttons stay enabled during validation except while a request is in flight |
| Selected | `primaryContainer` fill + `onPrimaryContainer` text/icon; nav indicator pill; semibold label | Announced as selected |
| Loading | Spinner replaces the action icon (buttons) / skeleton blocks (lists); button disabled while loading | Waits >1s use skeleton, not a bare spinner |
| Error | Error-coloured edge + error text below the field stating cause + how to fix; error icon + text, never colour alone | Failed submit keeps every entered value; multi-error forms focus a linked error summary |
| Success | Success container fill + icon + text (badges, confirmations) | Announced as a complete phrase; toasts auto-dismiss in 3–5s and never steal focus |

## 8. States & feedback

- Every list/async surface shows loading, error or empty — never
  blank, never a spinner without a label.
- Destructive actions (delete task, sign out) use `ConfirmDialog`
  (surface equivalent: `SurfaceDialog` — a later worker migrates the
  call sites).
- Success/failure feedback via `SnackBar`.
- All demo content carries the `DemoBanner` chip.
- Read/unread is display-only in Phase 1: no mark-read behaviour;
  every announcement renders with its unread dot and semibold title.

## 9. Responsive & accessibility

- `LayoutBuilder` breakpoint at 600dp; content capped at 720dp centred.
- Verified by widget tests at 320×568, 360×640, 393×852, 412×915
  and 480×800 (no overflow), plus 1.3× text scaling on the student
  dashboard. Tests render with the Roboto device font
  (`test/fixtures/`, see the Phase 1.5 report) because the test
  environment's fallback font is ~2× Roboto's width and produces
  false overflow failures.
- 48dp targets, keyboard-aware layouts (scrollable forms), semantic
  labels on icon buttons (`tooltip` / `semanticLabel` — tooltips reach
  screen readers through the semantics `tooltip` property), semantics
  headers on section titles, `Semantics` labels on tappable cards and
  on the progress ring, attendance and task rows.
- Target: WCAG 2.2 AA — 4.5:1 normal text, 3:1 large text and
  non-text; verified numerically for both themes and for all three
  surface variants in `test/surface_contrast_test.dart` (§1e). No
  TalkBack check has been run yet (no device on the dev VM) — that is
  an open item, not a verified claim.
- Reduced motion is the only motion setting (`MediaQuery.disableAnimations`,
  via `motionEnabled`): it gates entrance animations. There is no
  reduced-blur setting any more — there is no blur to reduce.

## 10. Rules for future work

1. Add a token before adding a hex value anywhere; new colours need a
   light AND dark value.
2. New screens reuse the surface library (§7a) — no bespoke cards, no
   bespoke fills. A new surface uses one of the three variants.
3. Every number in a spec is either from M3 (with source) or labelled
   as our design decision — never a plausible-sounding invention.
4. Test every new screen at 360×640 (smallest supported width) and
   320×568; test at 1.3× text scale where the layout is dense.
5. No elevation shadows beyond the §2 scale; no dynamic colour; no new
   dependencies for UI work without a phase decision.
6. Every icon-only control gets a `tooltip`/`semanticLabel`; every
   entrance checks `motionEnabled`; every async surface gets all
   three states.
7. Surfaces nest at most one level deep (§2); never put body text on
   a `secondary` fill inside a `secondary` fill.
8. A new fill must pass `test/surface_contrast_test.dart` before
   merging — and no new fill may be translucent: opacity is 1.0 by
   rule, enforced by test.
9. Never regenerate a golden to hide a regression. Goldens were
   regenerated in Phase 1.8, deliberately, because the theme itself
   changed (opaque surfaces, flat background, solid nav bar); the
   new renders were visually inspected (surface card primary,
   student dashboard light, compared against the Phase 1.6 masters)
   before regenerating, and the layout is structurally identical to
   the Phase 1.6 masters.
10. Keep the shell's `extendBody: false` (§6) — surface chrome must
    never cover or intercept another screen's input.
11. Never reintroduce blur, translucency, gradients or ambient
    decoration behind content. If a future design wants depth, it
    uses the §2 shadow scale — not a filter.
