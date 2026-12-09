# DESIGN_SYSTEM.md — Student OS (Phase 1.6)

Premium glassmorphic Material 3 system. One source of truth:
`lib/core/theme/tokens.dart` (`AppTokens`, `GlassTokens`,
`GlassVariant`, `AppMotion`) +
`lib/core/theme/typography.dart` (`AppTypography`) +
`lib/core/theme/app_theme.dart` (`AppTheme.light` / `AppTheme.dark`) +
`lib/shared/widgets/glass/` (the component library — see §6).
Screens must read tokens or `Theme.of(context)` — never hardcode hex,
font sizes, radii or durations in a screen.

Phase 1.6 rebuilt the system on the Phase 1.5 base: the flat-card
language is replaced by frosted glass. Dark glass is the showcase
(deep midnight `#080D20`, indigo `#5146D8`, electric violet `#8378FF`,
cool cyan `#54C8E8`); light glass is separately designed (soft ivory
`#F5F3EE`, white translucent surfaces, fine neutral borders, dark
readable text, restrained indigo/violet highlights) — not an inversion
of dark. The brand did not change: midnight navy / indigo identity,
system font (Roboto on Android, no bundled fonts). No dynamic colour,
no seed scheme — light and dark are explicit, independently
controllable `ColorScheme`s. No new dependencies.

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

Role discipline (M3 expressive): primary is the single most important
action only; secondary takes no immediate attention; tertiary is for
small elements needing special emphasis. Never put a `container` role
on text or icons — containers are fills only; use the paired `on *`
role for content sitting on them.

### 1b. Surfaces and text

| Role | Light | Dark |
|---|---|---|
| Surface | `#FFFFFF` | `#101A35` (dark navy) |
| On surface (textPrimary) | `#0F172A` (slate 900) | `#F4F6FF` (soft white) |
| On surface variant (textSecondary) | `#475569` (slate 600) | `#A5B0CB` (muted blue-grey) |
| Scaffold background | `#F5F3EE` (soft ivory) | `#080D20` (deep midnight) |
| Surface dim | `#F7F5F0` | `#0A1024` |
| Surface bright | `#FFFFFF` | `#1F2A4D` |
| Surface container lowest | `#FFFFFF` | `#0A1024` |
| Surface container low | `#F7F5F0` | `#0A1024` |
| Surface container | `#EFEDE6` | `#131C38` |
| Surface container high | `#E6E2D6` | `#182242` |
| Surface container highest | `#DAD5C6` | `#1F2A4D` |
| Surface elevated (dialogs/sheets) | `#FFFFFF` | `#1F2A4D` |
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
`outlineStrong` instead. Never use `outline` as a text colour. Glass
surfaces do not use these tokens for their edge — they use the
light-catching border in §2.

### 1e. Contrast (WCAG 2.2 AA — verified numerically)

`test/glass_contrast_test.dart` computes every ratio below from the
real token constants (including alpha compositing for glass). Targets:
4.5:1 normal text, 3:1 large text and non-text. If a token changes,
the test fails until the doc and the token agree again.

**Text on plain surfaces**

| Pair | Ratio |
|---|---|
| Primary text light: slate 900 on white / on ivory | 17.85:1 / 16.10:1 |
| Primary text dark: `#F4F6FF` on `#101A35` / on `#080D20` | 15.95:1 / 17.89:1 |
| Secondary text light: slate 600 on white / on ivory | 7.58:1 / 6.83:1 |
| Secondary text dark: `#A5B0CB` on `#101A35` / on `#080D20` | 7.92:1 / 8.88:1 |
| Disabled text light / dark on surface | 4.76:1 / 6.71:1 |
| `outlineStrong` boundary light / dark on surface | 4.76:1 / 6.71:1 |

**Text on glass (worst case: fill composited over two overlapping
decorative orbs on the gradient base)**

| Surface | Effective fill | Primary text | Secondary text | Primary accent (3:1) |
|---|---|---|---|---|
| Dark primary | `#222656` | 13.16:1 | 6.54:1 | 4.12:1 |
| Dark secondary | `#282B63` | 12.05:1 | 5.99:1 | 3.77:1 |
| Dark floating | `#212855` | 12.99:1 | 6.45:1 | 4.07:1 |
| Dark fallback (reduced) | `#141D38` | 15.42:1 | 7.66:1 | 4.83:1 |
| Light primary | `#F0EFF8` | 15.65:1 | 6.64:1 | 5.72:1 |
| Light secondary | `#EAE7F5` | 14.66:1 | 6.22:1 | 5.36:1 |
| Light floating | `#F6F6FB` | 16.57:1 | 7.03:1 | 6.06:1 |
| Light fallback (reduced) | `#FFFFFF` | 17.85:1 | 7.58:1 | 6.53:1 |

Rules that follow from the numbers:

- Text on glass uses the theme's `onSurface` / `onSurfaceVariant`
  colours only. Primary-coloured **body** text on glass is not
  allowed — primary is for icons and large text (3:1) on glass.
- Colour is never the sole means of conveying information:
  attendance Present/Absent has icon + label as well as colour, error
  states have text as well as red, unread notifications have a dot +
  semibold title, not colour alone.
- Small text elements (badges) keep **opaque** fills: a translucent
  fill over a busy glass background would put a 4.5:1 pair at risk.
  `GlassStatusBadge` uses the same opaque semantic containers as
  `StatusBadge` and keeps the glass language through its 1px edge
  border.

## 2. Glass material

Three variants — the whole vocabulary. Screens pick one; they never
invent a fourth blur/alpha combination.

| Variant | Use | Dark fill | Light fill | Blur σ | Border (dark / light) | Shadow |
|---|---|---|---|---|---|---|
| `primary` | Prominent dashboard panels, hero cards | `#141D38` @ 0.62 | white @ 0.62 | 20 | white 0.20 / white 0.75 | 24 blur, y 8 |
| `secondary` | Smaller info cards, tiles, list rows | `#141D38` @ 0.45 | white @ 0.45 | 12 | white 0.14 / white 0.60 | 16 blur, y 4 |
| `floating` | Navigation, dialogs, sheets, FABs | `#182242` @ 0.72 | white @ 0.78 | 24 | white 0.26 / white 0.90 | 32 blur, y 12 |

Recipes live in `GlassTokens` (primitives) and resolve through
`GlassMaterial.of(context, variant)` (variant + brightness + mode →
one recipe). Widgets read `GlassMaterial`; they never recompute a
recipe.

**Background system** (`GlassBackground`, painted once per route by
`GlassScaffold`): a top → bottom gradient (dark `#080D20` →
`#0E1730` → `#101A35`; light `#F5F3EE` → `#FAF8F3` → `#FFFFFF`) with
three ambient orbs — indigo, violet, cyan — as soft radial-gradient
circles (320dp) at the top-left, top-right and bottom-left corners,
mostly off-screen. Orb alphas are capped (dark 0.32 / 0.26 / 0.22,
light 0.12 / 0.10 / 0.10) so the worst-case background behind any
glass surface still passes AA — see §1e. Orbs are drawn with radial
gradients, not a blur filter, so the background costs one paint.
Orbs are `ExcludeSemantics` (decorative).

**Performance contract (non-negotiable):**

- One scoped blur per surface: `ClipRRect` bounds the
  `BackdropFilter` to that surface only — never full-screen, never
  leaking. The filter sits inside a `RepaintBoundary`, so repaints of
  content above the glass do not re-run the blur.
- Glass surfaces are **never nested**. A glass widget that needs an
  inner panel uses opaque container colours for the inner element.
- No full-screen blur on any route; no nested unnecessary filters.
- The background is painted once per route, never per card, and never
  scrolls with content.
- Verified by test: a shell with one card contains exactly one
  `BackdropFilter` (`test/glass_test.dart`).

**Reduced-blur fallback** (`GlassMode`, `glassModeProvider`,
`GlassModeScope`):

- `GlassMode.full` (default) — complete frosted glass: translucent
  fills + scoped blur.
- `GlassMode.reduced` — the same tints at full opacity, the same
  borders as hairline outlines, the same layout, but **no blur
  filter at all**. For low-end devices and for users who prefer a
  calmer/flatter UI.
- The mode is persisted in SharedPreferences
  (`student_os.glass_mode`, via `GlassNotifier`) and installed once by
  the app root (`StudentOsApp` wraps the router in a `GlassModeScope`
  reading `glassModeProvider`). Screens never read the provider
  directly — they read `GlassModeScope.of(context)`, so a subtree can
  override the mode without touching global state:
  `GlassModeScope(mode: GlassMode.reduced, child: …)`. With no scope
  installed (standalone widget tests), the mode defaults to full.
- No Settings UI exposes the choice yet — a later worker should add a
  Full/Reduced control next to the theme switcher.
- Reduced motion (`MediaQuery.disableAnimations`, via
  `motionEnabled`) is separate from reduced blur: it gates entrance
  animations, not the frost. Glass entrance animations check
  `motionEnabled` and skip to their final state when false.

## 3. Typography

System font (Roboto on Android). No downloaded fonts in Phase 1.6.
Headings `w700`, line heights ~1.3–1.4. Metric styles use tabular
figures so numbers do not jitter when they change. Unchanged from
Phase 1.5:

| Style | Size / weight / height / spacing | M3 slot |
|---|---|---|
| `display` | 28 / w700 / 1.3 / −0.5 | displayLarge, displayMedium |
| `pageTitle` | 22 / w700 / 1.3 / −0.25 | displaySmall, headlineLarge, headlineMedium |
| `sectionTitle` | 17 / w700 / 1.35 | titleLarge |
| `cardTitle` | 15 / w600 / 1.35 | titleMedium, titleSmall |
| `body` | 15 / w400 / 1.4 | bodyLarge |
| `bodySmall` | 13 / w400 / 1.4 | bodyMedium |
| `caption` | 12 / w500 / 1.35 | bodySmall, labelSmall |
| `label` | 13 / w600 / 1.35 | labelLarge, labelMedium |
| `metric` | 28 / w700 / 1.2, tabular | (direct use only) |
| `metricSmall` | 20 / w700 / 1.25, tabular | headlineSmall |

Read type via `Theme.of(context).textTheme` (wired from
`AppTypography.textTheme`) or the named `AppTypography` styles —
never a bare `TextStyle(fontSize: …)` in a screen. Emphasized type
(same size, heavier weight) is for headlines, selection states,
badges and primary-button labels only; it never becomes the whole
scale.

## 4. Spacing, shape, layout

- 8pt grid: `space4/8/12/16/20/24/32/40/48`. Screen padding 16;
  section gaps 24; card gaps 12.
- Radii: S 12, M 16 (cards), L 20, XL 28 (pills/chips); button 14,
  input 14, sheet/dialog 28, hero 32, full 999 (pills).
  Nested radii rule: `inner = outer − padding`; never reuse a
  parent's radius on its child. Large/full corners are for hero and
  pill elements only — never on information-dense cards.
- Minimum touch target 48dp (`AppTokens.minTouchTarget`), absolute:
  no premium treatment may shrink a target below it.
- Breakpoint 600dp (`AppTokens.compactMaxWidth`); content capped at
  720dp centred (`AppTokens.contentMaxWidth`). Layout decisions from
  `LayoutBuilder` + `constraints.maxWidth` only — never from device
  type or orientation. Above 600dp, stat cards use a
  `GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent`
  instead of stretching single-column cards.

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
- `AppBar` flat (elevation 0), `NavigationBar` theme is transparent
  (the glass bar paints its own surface) with a `primaryContainer`
  indicator, `FilledButton` min height 48, inputs with 14dp radius
  and a 2dp primary focus border, floating `SnackBar` with 16dp
  radius, dialogs/sheets with 28dp top radius and a hairline border.
- Theme switching: Settings → System / Light / Dark (persisted in
  SharedPreferences via `themeProvider` / `PrefsService`).
- The scaffold background is the gradient base colour
  (`#F5F3EE` / `#080D20`); `GlassScaffold` paints the real
  background. Opaque legacy cards (`AppCard`) keep working unchanged
  on top of it.
- The app shell (`_AppShell` in `lib/app/router.dart`) renders
  `GlassScaffold` + `GlassNavigationBar`. **The shell keeps
  `extendBody: false`**: with it true, the body (and nested screens'
  FABs / bottom input rows) extends under the nav bar and the bar's
  blur layer covers them and intercepts their taps (found by failing
  tasks/AI tests during this phase). A screen that wants content
  under glass chrome opts in per-screen with bottom padding — never
  by flipping the shell.

## 7. Components

Import the glass library through its barrel — never the individual
files:

```dart
import 'package:student_os/shared/widgets/glass/glass.dart';
```

### 7a. Glass components (`lib/shared/widgets/glass/`)

| Widget | File | Purpose |
|---|---|---|
| `GlassSurface` | `glass_surface.dart` | **The primitive.** One scoped blur + translucent fill + light edge + shadow. `variant`, `padding`, `borderRadius`, `borderColor` (override, e.g. error), `onTap`, `semanticLabel`. |
| `GlassMaterial` | `glass_surface.dart` | Resolved recipe: `GlassMaterial.of(context, variant)` → fill / border / blurSigma / shadows / isReduced. Widgets read this, never raw values. |
| `GlassBackground` | `glass_scaffold.dart` | Gradient + three ambient orbs. Painted once per route; never per card. |
| `GlassScaffold` | `glass_scaffold.dart` | App-level scaffold: background root + body. `body`, `appBar`, `bottomNavigationBar`, `floatingActionButton`, `extendBody` (default false — see §6). |
| `GlassCard` | `glass_cards.dart` | Standard glass content surface (`primary` by default). Same API shape as `AppCard`: `child`, `variant`, `padding`, `onTap`, `semanticLabel`. |
| `GlassPanel` | `glass_cards.dart` | Smaller, calmer surface (`secondary`, 12dp padding) for info cards, tiles, list rows. |
| `GlassMetricCard` | `glass_cards.dart` | Icon chip + label + large tabular metric + subtext + optional delta chip. Mirrors the `DashboardMetricCard` API one-for-one. |
| `GlassChartContainer` | `glass_cards.dart` | Titled glass panel framing a chart/visualisation (`title`, `subtitle`, `trailing`, `child`). Ships no charting — the screen draws the chart inside. |
| `GlassAppBar` | `glass_chrome.dart` | Transparent `AppBar` on a floating glass strip (rounded bottom corners). `title`, `leading`, `actions`, `centerTitle`. |
| `GlassNavigationBar` | `glass_chrome.dart` | Bottom navigation on a floating glass strip. `selectedIndex`, `onDestinationSelected`, `destinations`. `GlassNavigationBar.floating` renders a centred pill with 16dp margins. |
| `GlassFloatingActionButton` | `glass_chrome.dart` | Floating-glass round/rounded button (`icon`, optional `label`, `onPressed`, `tooltip`). Not a Material FAB — its frosted surface matches the system. |
| `GlassDialog` | `glass_overlays.dart` | Dialog on a floating glass surface. `title`, `content`, `actions`; shown via `GlassDialog.show<T>(…)`. |
| `GlassBottomSheet` | `glass_overlays.dart` | Drag handle, title + Reset, scrollable content, full-width Apply. Mirrors the `FilterBottomSheet` API; shown via `showGlassBottomSheet<T>(…)`. |
| `GlassSearchField` | `glass_fields.dart` | Frosted search input, search prefix icon, clear button while typing. Mirrors the `SearchField` API. |
| `GlassInputField` | `glass_fields.dart` | Frosted labelled input. Mirrors the `AppTextField` API; `errorText` turns the glass edge into the error colour. |
| `GlassStatusBadge` | `glass_tiles.dart` | Pill badge, icon + text, five tones. Mirrors the `StatusBadge` API; fill stays **opaque** by design (see §1e). |
| `GlassProgressIndicator` | `glass_tiles.dart` | Linear bar on a glass track (`value`, `color`, `semanticLabel`); `.circular` named constructor for the animated ring (`size`, `strokeWidth`, `centerLabel`). Reduced-motion aware. |
| `GlassNotificationTile` | `glass_tiles.dart` | Unread dot + icon, title, body, timestamp. Mirrors the `NotificationItem` API. |
| `GlassProfileCard` | `glass_tiles.dart` | Avatar circle (initials or icon), name, subtitle, optional trailing. Optionally tappable. |

### 7b. Legacy components (`lib/shared/widgets/`) — unchanged, still supported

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
| `DashboardMetricCard` | `metric_card.dart` | Icon chip, label, large tabular metric, subtext, optional delta chip |
| `AnimatedProgressRing` | `metric_card.dart` | Animated circular progress ring, centre label, semantics value; skips animation when reduced motion is on |
| `PageHeader` | `page_header.dart` | Eyebrow + title + subtitle + optional trailing action; compact by design (no giant hero headers on utilitarian screens) |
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

## 8. States & feedback

- Every list/async surface shows loading, error or empty — never
  blank, never a spinner without a label.
- Destructive actions (delete task, sign out) use `ConfirmDialog`
  (glass equivalent: `GlassDialog` — a later worker migrates the
  call sites).
- Success/failure feedback via `SnackBar`.
- All demo content carries the `DemoBanner` chip.
- Read/unread is display-only in Phase 1.5: no mark-read behaviour;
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
  glass variants in `test/glass_contrast_test.dart` (§1e). No TalkBack
  check has been run yet (no device on the dev VM) — that is an open
  item, not a verified claim.
- Reduced blur and reduced motion are independent settings (§2):
  blur is a rendering cost choice, motion is an animation choice.
  Neither is inferred from the other.

## 10. Rules for future work

1. Add a token before adding a hex value anywhere; new colours need a
   light AND dark value.
2. New screens reuse the glass library (§7a) — no bespoke cards, no
   bespoke blur/alpha. A new glass surface uses one of the three
   variants.
3. Every number in a spec is either from M3 (with source) or labelled
   as our design decision — never a plausible-sounding invention.
4. Test every new screen at 360×640 (smallest supported width) and
   320×568; test at 1.3× text scale where the layout is dense.
5. No elevation shadows; no dynamic colour; no new dependencies for
   UI work without a phase decision.
6. Every icon-only control gets a `tooltip`/`semanticLabel`; every
   entrance checks `motionEnabled`; every async surface gets all
   three states.
7. Glass surfaces are never nested; a glass widget that needs an
   inner panel uses opaque container colours for the inner element.
8. A new translucent fill must pass `test/glass_contrast_test.dart`
   against the worst-case orb background before merging.
9. Never regenerate a golden to hide a regression. Goldens were
   regenerated once in Phase 1.6, deliberately, because the theme
   itself changed (new palette + glass shell + glass nav bar); the
   new renders were visually inspected (light + dark student
   dashboard) before regenerating, and the layout is structurally
   identical to the Phase 1.5 masters.
10. Keep the shell's `extendBody: false` (§6) — glass chrome must
    never cover or intercept another screen's input.
