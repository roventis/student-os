# DESIGN_SYSTEM.md — Student OS (Phase 1.5)

Premium, restrained Material 3 system. One source of truth:
`lib/core/theme/tokens.dart` (`AppTokens`, `AppMotion`) +
`lib/core/theme/typography.dart` (`AppTypography`) +
`lib/core/theme/app_theme.dart` (`AppTheme.light` / `AppTheme.dark`).
Screens must read tokens or `Theme.of(context)` — never hardcode hex,
font sizes, radii or durations in a screen.

Phase 1.5 rebuilt the system on top of the Phase 1 base: explicit
secondary/tertiary roles, 4.5:1-safe semantic text colours and badge
containers, full surface-container steps, a named typography scale, the
reconciled motion palette, and the shared-widget inventory below. The
brand did not change: midnight navy / indigo identity, system font
(Roboto on Android, no bundled fonts), flat elevation-0 cards with a
hairline `outlineVariant` border. No dynamic colour, no seed scheme —
light and dark are explicit, independently controllable `ColorScheme`s.

## 1. Colour roles

### 1a. Primary / secondary / tertiary

| Role | Light | Dark |
|---|---|---|
| Primary | `#5B5BD6` | `#7C7CF4` |
| On primary | `#FFFFFF` | `#0A0F24` |
| Primary container | `#E4E4FB` | `#2A2A5E` |
| On primary container | `#0A0F24` | `#E4E4FB` |
| Secondary | `#4F46A8` | `#A5A6F5` |
| On secondary | `#FFFFFF` | `#0A0F24` |
| Secondary container | `#E8E7F9` | `#2E2E5E` |
| On secondary container | `#0A0F24` | `#E4E4FB` |
| Tertiary | `#0E7490` | `#67E8F9` |
| On tertiary | `#FFFFFF` | `#0A0F24` |
| Tertiary container | `#CFFAFE` | `#155E75` |
| On tertiary container | `#164E63` | `#A5F3FC` |

Role discipline (M3 expressive): primary is the single most important
action only; secondary takes no immediate attention; tertiary is for
small elements needing special emphasis. Never put a `container` role
on text or icons — containers are fills only; use the paired `on *`
role for content sitting on them.

### 1b. Surfaces and text

| Role | Light | Dark |
|---|---|---|
| Surface | `#FFFFFF` | `#141B33` |
| On surface (textPrimary) | `#0F172A` (slate 900) | `#F1F5F9` (slate 100) |
| On surface variant (textSecondary) | `#475569` (slate 600) | `#94A3B8` (slate 400) |
| Scaffold background | `#F7F8FA` (off-white) | `#0B1226` |
| Surface dim | `#F7F8FA` | `#0B1226` |
| Surface bright | `#FFFFFF` | `#1E2745` |
| Surface container lowest | `#FFFFFF` | `#0B1226` |
| Surface container low | `#F7F8FA` | `#0B1226` |
| Surface container | `#F1F5F9` | `#121A30` |
| Surface container high | `#E8EDF3` | `#182036` |
| Surface container highest | `#E2E8F0` | `#1E2745` |
| Surface elevated (dialogs/sheets) | `#FFFFFF` | `#1E2745` |
| Disabled / inactive text | `#64748B` (slate 500) | `#94A3B8` (slate 400) |

Region colours stay constant: body = `surface`, navigation =
`surface container`, at every breakpoint. Brand anchors:
midnight navy `#0A0F24` / `#0B1226`, off-white `#F7F8FA`.
Slate scale: 900 `#0F172A`, 700 `#334155`, 500 `#64748B`,
300 `#CBD5E1`, 100 `#F1F5F9`.

### 1c. Semantic colours

Base colours are for icons, fills and graphics (3:1 non-text
threshold). The `*Text` variants are the 4.5:1-safe colours for body
text — use those for any semantic text on a surface. Badge fills are
the `*Container` pairs (icon + text inside, never colour alone).

| Meaning | Base light / dark | Text light / dark | Container light / dark (on-container) |
|---|---|---|---|
| Success | `#16A34A` / `#4ADE80` | `#15803D` / `#4ADE80` | `#DCFCE7` (`#14532D`) / `#14532D` (`#BBF7D0`) |
| Warning | `#D97706` / `#FBBF24` | `#B45309` / `#FBBF24` | `#FEF3C7` (`#78350F`) / `#78350F` (`#FDE68A`) |
| Error | `#DC2626` / `#F87171` | `#DC2626` / `#F87171` | `#FEE2E2` (`#7F1D1D`) / `#450A0A` (`#FECACA`) |
| Info | `#0284C7` / `#38BDF8` | `#0369A1` / `#38BDF8` | `#E0F2FE` (`#0C4A6E`) / `#0C4A6E` (`#BAE6FD`) |
| Neutral | — | — | `#F1F5F9` (`#334155`) / `#1E2745` (`#E2E8F0`) |

Error role (ColorScheme): error `#DC2626` / `#F87171`,
onError `#FFFFFF` / `#0A0F24`, errorContainer `#FEE2E2` / `#450A0A`,
onErrorContainer `#7F1D1D` / `#FECACA`.

### 1d. Borders, inverse, shadow, scrim

| Token | Light | Dark |
|---|---|---|
| `outlineVariant` (hairline card/divider) | `#E2E8F0` | `#1E293B` |
| `outline` (decorative only) | `#CBD5E1` | `#334155` |
| `outlineStrong` (3:1+ boundary, e.g. inputs) | `#64748B` | `#94A3B8` |
| Inverse surface / on inverse surface | `#0A0F24` / `#F7F8FA` | `#F7F8FA` / `#0A0F24` |
| Inverse primary | `#7C7CF4` | `#5B5BD6` |
| Shadow | `#1A0A0F24` (10% navy) | `#66000000` |
| Scrim | `#660A0F24` | `#99000000` |

Use `outlineVariant` on dividers and multi-element components
(cards); `outline` only where a boundary needs 3:1 against surface —
then use `outlineStrong` instead. Never use `outline` as a text colour.

### 1e. Contrast (WCAG 2.2 AA — verified, see Phase 1.5 report)

| Pair | Ratio |
|---|---|
| Primary text light: slate 900 on white | 17.85:1 |
| Primary text dark: slate 100 on `#141B33` | 15.53:1 |
| Secondary text light: slate 600 on white | 7.58:1 |
| Secondary text dark: slate 400 on `#141B33` | 6.64:1 |
| Disabled text light / dark | 4.76:1 / 6.64:1 |
| `outlineStrong` boundary light / dark | 4.76:1 / 6.64:1 |

Targets: 4.5:1 normal text, 3:1 large text and non-text. Every new
text/background pair must be computed for **both** themes before
merging. Colour is never the sole means of conveying information:
attendance Present/Absent has icon + label as well as colour, error
states have text as well as red, unread notifications have a dot +
semibold title, not colour alone.

## 2. Typography

System font (Roboto on Android). No downloaded fonts in Phase 1.5.
Headings `w700`, line heights ~1.3–1.4. Metric styles use tabular
figures so numbers do not jitter when they change.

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

## 3. Spacing, shape, layout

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

## 4. Motion

Single reconciled palette (`AppMotion`). Durations: micro 140ms,
press 160ms, card 240ms, screen 280ms, onboarding/hero 350ms,
stagger step 40ms, stagger total budget 480ms (< 500ms ceiling).
Curves: `standard` = M3 emphasized easing
(`Curves.easeInOutCubicEmphasized`), `emphasizedDecelerate`
(`Curves.easeOutCubic`) for entrances, `emphasizedAccelerate`
(`Curves.easeInCubic`) for exits. Entrances run 30–50% longer than
exits.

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
  rebuild is noise. The stagger values are our design decision, not
  M3 values — M3 publishes no stagger timings.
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

## 5. Themes

- `AppTheme.light` / `AppTheme.dark`: explicit `ColorScheme`s built
  entirely from `AppTokens` (no seed, no dynamic colour).
- `AppBar` flat (elevation 0), `NavigationBar` with
  `primaryContainer` indicator, `FilledButton` min height 48,
  inputs with 14dp radius and a 2dp primary focus border, floating
  `SnackBar` with 16dp radius, dialogs/sheets with 28dp top radius
  and a hairline border.
- Theme switching: Settings → System / Light / Dark (persisted in
  SharedPreferences via `themeProvider` / `PrefsService`).
- Cards stay flat: elevation 0 + hairline `outlineVariant` border.
  Premium comes from type, colour roles, shape and motion — never
  from elevation shadows (deliberate divergence from the
  material-design skill's `Card(elevation: 2)` example).

## 6. Components (`lib/shared/widgets/`)

| Widget | File | Purpose |
|---|---|---|
| `AppCard` | `app_card.dart` | Standard card (16dp radius, hairline border); optional `onTap` (InkWell) and `semanticLabel` |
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

## 7. States & feedback

- Every list/async surface shows loading, error or empty — never
  blank, never a spinner without a label.
- Destructive actions (delete task, sign out) use `ConfirmDialog`.
- Success/failure feedback via `SnackBar`.
- All demo content carries the `DemoBanner` chip.
- Read/unread is display-only in Phase 1.5: no mark-read behaviour;
  every announcement renders with its unread dot and semibold title.

## 8. Responsive & accessibility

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
  non-text. No TalkBack check has been run yet (no device on the dev
  VM) — that is an open item, not a verified claim.

## 9. Rules for future work

1. Add a token before adding a hex value anywhere; new colours need a
   light AND dark value.
2. New screens reuse `AppCard`/`SectionHeader`/states — no bespoke cards.
3. Every number in a spec is either from M3 (with source) or labelled
   as our design decision — never a plausible-sounding invention.
4. Test every new screen at 360×640 (smallest supported width) and
   320×568; test at 1.3× text scale where the layout is dense.
5. No elevation shadows; no dynamic colour; no new dependencies for
   UI work without a phase decision.
6. Every icon-only control gets a `tooltip`/`semanticLabel`; every
   entrance checks `motionEnabled`; every async surface gets all
   three states.
