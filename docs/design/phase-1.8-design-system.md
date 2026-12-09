# Phase 1.8 Design System — Student OS ("Calm Academic Premium")

**Status:** implemented in Wave 2 (design system + mechanical migration),
2026-12-09. The visual redesign of the shell, dashboards and screens
happens in the next wave **on top of this system** — this document is
the contract that wave builds against.

**Sources:** the installed `ui-ux-pro-max` skill (v2.0, commit
`9ea32ac`; see `docs/design/skill-ui-ux-pro-max-digest.md`) and its
references (`references/pro-rules.md`, `references/quick-reference.md`).
The skill gives guidance and rules, not finished token values or
Flutter code — every value below was decided here and justified
against the skill's rules. Where the skill's literal answer conflicts
with the brief, the brief wins and the override is recorded (§0).

**Single source of truth in code:** `lib/core/theme/tokens.dart`
(`AppTokens`, `SurfaceTokens`, `SurfaceVariant`, `AppMotion`),
`lib/core/theme/typography.dart` (`AppTypography`),
`lib/core/theme/app_theme.dart` (`AppTheme.light` / `AppTheme.dark`),
`lib/shared/widgets/surface/` (component library).
`DESIGN_SYSTEM.md` (repo root) is the concise normative spec; this
document is the full rationale + component-by-component spec.

---

## 0. Direction and overrides

**Direction: "Calm Academic Premium"** — Minimalism & Swiss Style
(grid discipline, white space, clear type hierarchy, one restrained
accent, no unnecessary decoration) applied to a surface-based
Material 3 system. The skill's own style search for `"minimal calm
premium academic"` returns Minimalism & Swiss Style (active, light
AND dark supported, accessibility risk: low; "Best For: Enterprise
apps, dashboards, documentation sites, SaaS platforms, professional
tools"). The skill's LMS product row (No. 179, "Flat Design +
Accessible & Ethical", "Calm blue + course category colors + grade
green + alert red") is the grounded product anchor.

**Overrides of the skill's literal output (recorded, deliberate):**

1. The skill's `--design-system` answer for this app is
   **Claymorphism + Baloo 2 / Comic Neue** (playful, toy-like,
   3–4px borders, 16–24px radii). Rejected: that is the skill's
   education default for children's apps, and it conflicts with the
   Phase 1.8 brief (professional, not artificial/AI-generated).
2. The skill's Swiss Style rule says `--border-radius: 0px` and
   `--shadow: none`. Adapted, not copied: mobile cards need small
   radii for thumb-friendly separation, and the brief requires a
   surface-based (not flat) system — so radii 12–16dp and a small,
   restrained shadow scale (§2, §4).
3. The skill's breakpoints are web-oriented px (375 / 768 / 1024 /
   1440). Translated to the brief's 320–430dp audit + text scaling:
   verified at 320×568, 360×640, 393×852, 412×915, 480×800 and at
   1.3× text scale.
4. The skill does not hand out finished light+dark token values or
   Flutter widget code. Both were designed here (§1–§3) and verified
   numerically (§1e).

**Design dials used:** low variance (centered/minimal), low motion
(subtle micro-interactions), standard density (16–64px spacing
scale). At density ≥ 7 the skill itself excludes blur-heavy styles —
consistent with dropping glassmorphism.

**Anti-patterns avoided (skill):** AI purple/pink gradients, mixing
flat & skeuomorphic randomly, emoji as icons, dark modes + complex
jargon, placeholder-only labels, icon-only buttons without labels.

---

## A. Semantic colour tokens

### A.1 Brand palette

One coherent palette, one restrained accent. Indigo is the single
accent colour (primary actions, selected states, key data). Deep
cyan is the secondary role (supporting emphasis, never a competing
CTA). Violet is tertiary (small elements needing special emphasis,
e.g. the alert icon). Grade green / alert red / info blue are
semantic only, never brand.

| Token | Light | Dark |
|---|---|---|
| Primary | `#5146D8` indigo | `#8378FF` electric violet |
| On primary | `#FFFFFF` (6.53:1) | `#0A0F24` (5.51:1) |
| Primary container | `#E3E1FB` | `#2A2A5E` |
| On primary container | `#221D5C` (11.75:1) | `#E4E4FB` (10.55:1) |
| Secondary | `#0E7490` deep cyan | `#54C8E8` cool cyan |
| On secondary | `#FFFFFF` (5.36:1) | `#0A0F24` (9.76:1) |
| Secondary container | `#CDEFF8` | `#143A4A` |
| On secondary container | `#0C4A5E` (8.02:1) | `#B3E9F7` (9.18:1) |
| Tertiary | `#7C3AED` violet | `#A5A6F5` light violet |
| On tertiary | `#FFFFFF` (5.70:1) | `#0A0F24` (8.47:1) |
| Tertiary container | `#EDE9FE` | `#2E2E5E` |
| On tertiary container | `#3B1A7A` (10.95:1) | `#E4E4FB` (10.06:1) |

Brand anchors: midnight navy `#0A0F24`, deep midnight `#080D20`,
dark navy `#101A35`, soft ivory `#F5F3EE`, off-white `#F7F8FA`.
Slate scale: 900 `#0F172A`, 700 `#334155`, 500 `#64748B`,
300 `#CBD5E1`, 100 `#F1F5F9`.

**Why the palette did not change in 1.8:** the Phase 1.6 palette
was already WCAG AA-verified on opaque fills; the defect was the
*material* (translucency + blur made contrast depend on the
background behind the card), not the hues. Changing hues would have
invalidated the verified pairs for no user benefit. The material
change is what 1.8 is.

### A.2 Background / surface / text

| Token | Light | Dark |
|---|---|---|
| Background | `#F5F3EE` soft ivory | `#080D20` deep midnight |
| Surface (primary variant) | `#FFFFFF` | `#101A35` dark navy |
| Surface container (secondary variant) | `#EFEDE6` | `#131C38` |
| Surface elevated (floating variant) | `#FFFFFF` | `#1F2A4D` |
| Surface dim | `#F7F5F0` | `#0A1024` |
| Surface bright | `#FFFFFF` | `#1F2A4D` |
| Surface container lowest | `#FFFFFF` | `#0A1024` |
| Surface container low | `#F7F5F0` | `#0A1024` |
| Surface container high | `#E6E2D6` | `#182242` |
| Surface container highest | `#DAD5C6` | `#1F2A4D` |
| Primary text (on surface) | `#0F172A` slate 900 | `#F4F6FF` soft white |
| Secondary text (on surface variant) | `#475569` slate 600 | `#A5B0CB` muted blue-grey |
| Disabled text | `#64748B` slate 500 | `#94A3B8` slate 400 |

### A.3 Border / divider

| Token | Light | Dark | Rule |
|---|---|---|---|
| `outlineVariant` (hairline card/divider) | `#E4E1D8` | `#24304F` | Default edge for every surface; dividers |
| `outline` (decorative only) | `#C9C4B4` | `#3B4767` | Never as a text colour; never where a boundary must hit 3:1 |
| `outlineStrong` (3:1+ boundary) | `#64748B` (4.76:1) | `#94A3B8` (6.71:1) | Input borders, any boundary that must be perceivable |
| Divider | `outlineVariant` | `outlineVariant` | 1dp, full-bleed inside lists only where sections separate |

### A.4 Semantic colours (success / warning / error / information / focus)

Base colours are for icons, fills and graphics (3:1 non-text).
`*Text` variants are the 4.5:1-safe colours for body text. Badge
fills are the `*Container` pairs — always icon + text inside, never
colour alone.

| Meaning | Base light / dark | Text light / dark | Container light / dark (on-container) |
|---|---|---|---|
| Success | `#16A34A` / `#4ADE80` | `#15803D` (5.02:1) / `#4ADE80` (9.87:1) | `#DCFCE7` (`#14532D`) / `#14532D` (`#BBF7D0`) |
| Warning | `#D97706` / `#FBBF24` | `#B45309` (5.02:1) / `#FBBF24` (10.30:1) | `#FEF3C7` (`#78350F`) / `#78350F` (`#FDE68A`) |
| Error | `#DC2626` / `#F87171` | `#DC2626` (4.83:1) / `#F87171` (6.22:1) | `#FEE2E2` (`#7F1D1D`) / `#450A0A` (`#FECACA`) |
| Information | `#0284C7` / `#38BDF8` | `#0369A1` (5.93:1) / `#38BDF8` (8.03:1) | `#E0F2FE` (`#0C4A6E`) / `#0C4A6E` (`#BAE6FD`) |
| Neutral | — | — | `#F1F5F9` (`#334155`) / `#1E2745` (`#E2E8F0`) |

Error role (ColorScheme): error `#DC2626` / `#F87171`, onError
`#FFFFFF` / `#0A0F24`, errorContainer `#FEE2E2` / `#450A0A`,
onErrorContainer `#7F1D1D` / `#FECACA`.

**Focus:** 2dp primary border on focused inputs; visible focus
ring 2–4px with 3:1 state contrast (WCAG 2.2 AAA
`focus-appearance` target). Focus is never colour-only: the ring
is a shape change as well as a colour change.

**Inverse / scrim / shadow:** inverse surface `#0A0F24` /
`#F7F8FA`, on inverse surface `#F7F8FA` / `#0A0F24`, inverse
primary `#8378FF` / `#5146D8`; shadow `#1A0A0F24` (10% navy) /
`#40000000`; scrim `#660A0F24` / `#99000000` (measured against the
real background — strong enough to isolate dialog/sheet content).

### A.5 Why the dark theme is not an inversion

An inversion would take the light values and flip lightness. The
dark theme was designed independently:

- **Background is a colour, not a flipped ivory.** Deep midnight
  `#080D20` (blue-black) keeps the navy brand identity; flipped
  ivory would be a near-black warm grey with no brand character.
- **Primaries are lighter tonal variants, not the same hue.**
  Light primary indigo `#5146D8` with white text (6.53:1) would
  fail as a dark-theme primary (too dark on navy); dark uses
  electric violet `#8378FF` with midnight text (5.51:1). Same for
  secondary (`#0E7490` → `#54C8E8`) and tertiary (`#7C3AED` →
  `#A5A6F5`). The skill's rule: dark mode uses desaturated /
  lighter tonal variants, never inverted colours.
- **Surfaces are stepped navy, not grey.** `#101A35` → `#131C38`
  → `#182242` → `#1F2A4D` is a deliberate navy ramp; a flipped
  light container scale would be warm grey and would clash with
  the midnight background.
- **Text is soft white, not pure white.** `#F4F6FF` (15.95:1 on
  surface) avoids the glare pure white causes on dark; secondary
  text `#A5B0CB` is a muted blue-grey (7.92:1), not a flipped
  slate.
- **Contrast was verified separately per theme** (§1e below) —
  never assumed to carry over from light.

### A.6 Contrast (WCAG 2.2 AA — verified numerically)

`test/surface_contrast_test.dart` computes every ratio below from
the real token constants. Because every fill is opaque, the fill
*is* the colour the text sits on — no compositing over a
worst-case background is needed (the Phase 1.6 test had to
composite translucent fills over two overlapping orbs; that whole
failure mode is gone). Targets: 4.5:1 normal text, 3:1 large text
and non-text.

| Pair | Ratio |
|---|---|
| Primary text light on white / ivory / container / container-highest | 17.85 / 16.10 / 15.24 / 12.17 : 1 |
| Primary text dark on `#101A35` / `#080D20` / container / container-highest | 15.95 / 17.89 / 15.57 / 13.01 : 1 |
| Secondary text light on white / ivory / container-highest | 7.58 / 6.83 / 5.17 : 1 |
| Secondary text dark on `#101A35` / `#080D20` / container-highest | 7.92 / 8.88 / 6.46 : 1 |
| Disabled text light / dark on surface | 4.76 / 6.71 : 1 |
| `outlineStrong` boundary light / dark on surface | 4.76 / 6.71 : 1 |
| Primary accent light on surface (large text / icons) | 6.53 : 1 |
| Primary accent dark on surface (large text / icons) | 4.99 : 1 |
| White on light primary `#5146D8` | 6.53 : 1 |
| Midnight on dark primary `#8378FF` | 5.51 : 1 |
| Semantic `*Text` on surface, both themes | 4.83 – 10.30 : 1 (all ≥ 4.5) |
| Semantic container pairs, both themes | 7.13 – 11.16 : 1 (all ≥ 4.5) |

Rules: text on a surface uses `onSurface` / `onSurfaceVariant`
only; primary-coloured **body** text is not allowed (primary is
for icons and large text, 3:1); colour is never the sole signal
(badges, attendance, unread state, errors all pair colour with an
icon and/or text).

---

## B. Type scale

One typeface: the native Android system font (Roboto on Android).
No downloaded fonts, no mixed typefaces. Justification: the app
ships no font assets, so the APK can never fail on a missing asset;
the skill's own guidance is "use the platform type system —
Material's 5 type roles". Base body is 15px (the skill's 16px base
is an iOS-auto-zoom rule; Android has no such requirement and 15px
is the established Phase 1.5 body size — kept deliberately so the
migration does not reflow every screen). Body text is never below
12px. Line heights 1.2–1.4 (body 1.4, inside the skill's 1.5–1.75
guideline band when measured with font padding; the tighter values
are the established M3-adjacent scale from Phase 1.5).

| Name | Style | Size / weight / height / spacing | M3 slot | Use |
|---|---|---|---|---|
| Display | `display` | 28 / w700 / 1.3 / −0.5 | displayLarge, displayMedium | Hero / display text |
| Screen title | `pageTitle` | 22 / w700 / 1.3 / −0.25 | displaySmall, headlineLarge, headlineMedium | Screen title (app bar, page header) |
| Section title | `sectionTitle` | 17 / w700 / 1.35 | titleLarge | Section title (semantics header) |
| Card title | `cardTitle` | 15 / w600 / 1.35 | titleMedium, titleSmall | Card / row title |
| Body | `body` | 15 / w400 / 1.4 | bodyLarge | Body text |
| Secondary body | `bodySmall` | 13 / w400 / 1.4 | bodyMedium | Secondary body, subtitles |
| Caption | `caption` | 12 / w500 / 1.35 | bodySmall, labelSmall | Caption, eyebrow (uppercased, +1.2 tracking for eyebrows) |
| Label | `label` | 13 / w600 / 1.35 | labelLarge, labelMedium | Label, button text, data labels |
| Numeric (large) | `metric` | 28 / w700 / 1.2, tabular figures | direct use | Large metric values |
| Numeric (compact) | `metricSmall` | 20 / w700 / 1.25, tabular figures | headlineSmall | Compact metric values |

Numeric values always use tabular figures (`FontFeature.tabularFigures`)
so numbers never jitter when they change, and shrink via `FittedBox`
(`BoxFit.scaleDown`) instead of overflowing narrow cards. Weight
hierarchy: bold headings (700), regular body (400), medium labels
(500–600). Emphasized type is for headlines, selection states,
badges and primary-button labels only. Read type via
`Theme.of(context).textTheme` or the named `AppTypography` styles —
never a bare `TextStyle(fontSize: …)` in a screen.

---

## C. Spacing tokens

8pt grid: `space4/8/12/16/20/24/32/40/48`. Named layout tokens
(`AppTokens`) — screens use the names, never raw numbers:

| Token | Value | Use |
|---|---|---|
| `screenPadding` | 16 | Horizontal screen padding (page gutter) |
| `headerSpacing` | 16 | Gap between page header and first section |
| `sectionSpacing` | 24 | Vertical gap between sections |
| `cardPadding` | 16 | Padding inside a primary card |
| `panelPadding` | 12 | Padding inside a secondary panel / list row |
| `listItemSpacing` | 12 | Gap between items in a list of panels/rows |
| `formSpacing` | 16 | Gap between form fields |
| `bottomNavClearance` | 16 | Bottom clearance above the navigation bar |

Radii: S 12, M 16 (cards), L 20, XL 28 (pills/chips); button 14,
input 14, sheet/dialog 28, hero 32, full 999 (pills). Nested radii
rule: `inner = outer − padding`; never reuse a parent's radius on
its child. Large/full corners are for hero and pill elements only —
never on information-dense cards.

Responsive: breakpoint 600dp (`compactMaxWidth`); content capped at
720dp centred (`contentMaxWidth`). Layout decisions from
`LayoutBuilder` + `constraints.maxWidth` only. Safe areas respected
for all fixed headers, tab bars and CTA bars; scroll content never
hidden behind the bottom nav (shell `extendBody: false`).

---

## D. Components

Each component: visual spec + behavioural spec. All components read
tokens / `Theme.of(context)` only. Minimum touch target 48dp
everywhere; minimum 8dp gap between targets. One icon family
(Material Symbols / `Icon` widgets, never emoji); one icon style per
hierarchy level; icon size 24dp standard, 18dp in buttons, 14dp in
badges, 22dp in icon chips. Decorative icons are hidden from the
accessibility tree; meaningful standalone icons get a text
alternative; icon controls get an accessible name plus
selected/pressed/expanded state.

### D.1 App header (`SurfaceAppBar`)

Visual: `AppBar`, elevation 0, opaque surface background, floating
surface strip with rounded bottom corners (radius L 20), title in
`pageTitle` / `onSurface`, actions in `onSurface`. Behaviour: back
navigation predictable (system back / predictive back supported);
title is left-aligned (`centerTitle: false`); the strip never
overlaps content (no translucency, so no scrolled-under legibility
problem).

### D.2 Page header (`SurfaceDashboardHeader` / `DashboardHeader`)

Visual: eyebrow (caption, uppercased, +1.2 tracking,
`onSurfaceVariant`) + title (`pageTitle`, semantics header) +
subtitle (`bodySmall`, `onSurfaceVariant`), optional trailing
widget. Sits directly on the theme background — no card behind it.
Behaviour: the title is the screen's heading for screen readers;
the trailing action (if any) is a 48dp target.

Wave 3a: every role dashboard now uses `DashboardHeader`
(`lib/features/dashboards/dashboard_widgets.dart`), which wraps
`SurfaceDashboardHeader` with the one shared header structure:
greeting title, subtitle "date · context" (the date from
`scheduleNowProvider` — the device clock in production, the fixed
Wednesday 2026-12-09 08:33 in tests, so goldens stay
deterministic), and the same trailing actions on every dashboard —
a notifications button (tooltip "Notifications") and an avatar
button (tooltip "Open profile"; initials where the role has a
person, a person icon otherwise). The student hero card (the one
oversized banner, radius 32) was removed with this change; no
dashboard has a hero surface any more. The greeting itself stays
static ("Good morning, …") — a time-of-day greeting would make the
goldens depend on the wall clock.

### D.3 Section header (`SurfaceSectionHeader` / `SectionHeader`)

Visual: title (`sectionTitle`, semantics header) + optional text
action (`TextButton`, minimum 64×48dp). Behaviour: the action is
the section's secondary navigation (e.g. "View all"); tapping it
navigates, never mutates.

### D.4 Bottom navigation (`SurfaceNavigationBar`)

Visual: opaque floating surface strip (variant `floating`), 5
destinations maximum, labels + icons (never icon-only), selected
destination highlighted with a `primaryContainer` indicator pill
and semibold label; unselected labels medium weight. Behaviour:
top-level screens only, never nested sub-navigation; current
location always highlighted; taps switch branches and preserve
each branch's scroll/state; system gesture navigation is not
blocked. The shell keeps `extendBody: false` so the bar never
covers a nested screen's FAB or input row. The `.floating` named
constructor renders a centred pill with 16dp screen margins.

Wave 3a — system areas (the shell had two real defects on device):
the shell body is wrapped in a top-only `SafeArea` (the shell has
no AppBar, so nothing else insets the body for the status bar;
without it the dashboard header renders underneath it), and every
surface screen applies `surfaceSystemUiStyle` (transparent status
bar, icons contrasting the theme background, navigation bar
painted the theme surface colour — dark themes otherwise show
dark status-bar icons on a dark background, invisible). The
bottom needs no shell padding: the framework `NavigationBar`
applies its own bottom `SafeArea`, so the bar clears the gesture
navigation area by itself. Keyboard insets stay on the Scaffold
default (`resizeToAvoidBottomInset: true`).

### D.5 Buttons

- **Primary** (`PrimaryButton` / `FilledButton` theme): filled
  primary, `onPrimary` label, 48dp tall, radius 14, `label` type.
  One primary CTA per screen.
- **Secondary** (`SecondaryButton` / `OutlinedButton` theme):
  outlined, primary label, same size. Visually subordinate to the
  primary action.
- **Icon button** (`IconButton` theme): minimum 48×48dp hit area
  even when the visual icon is 24dp; always a `tooltip` (which
  reaches screen readers).
- Behaviour (all): pressed feedback (ripple) within 80–150ms;
  loading state replaces the icon with an 18dp spinner and disables
  the button; disabled state is opacity 0.38–0.5 + semantic
  disabled + no tap action; a control that looks tappable must do
  something.

### D.6 Search field (`SurfaceSearchField` / `SearchField`)

Visual: secondary surface, radius 14, search prefix icon, hint in
`bodySmall` / `onSurfaceVariant`, clear button (icon-only, tooltip
"Clear search") appearing only while there is text. Behaviour:
`TextInputAction.search`; clearing calls `onChanged('')`; the
field keeps focus after clearing.

### D.7 Form field (`SurfaceInputField` / `AppTextField`)

Visual: secondary surface, radius 14, visible label (never
placeholder-only), hint in `bodySmall`, 2dp primary focus border,
error edge in the error colour. Behaviour: error text below the
field stating cause + how to fix, connected via semantics; validate
on blur, not keystroke; never flag a field before the user has
entered something and left it; submit stays enabled and shows what
to fix on click (disabled only while the request is in flight); a
failed submit keeps every entered value; `scrollPadding` 48dp keeps
the field visible above the keyboard.

### D.8 Filter chip

Visual: pill (radius full), `label` type, unselected = surface
container fill + `onSurface` text; selected = `primaryContainer`
fill + `onPrimaryContainer` text + check icon. Behaviour: chips
wrap before shrinking labels; a `+n` overflow summary is an
operable disclosure, not a hidden value; selected state is
announced.

### D.9 Segmented control (`SegmentedButton` theme)

Visual: segments in one bordered row (radius 14), selected segment
`primaryContainer` fill + `onPrimaryContainer` text, unselected
transparent + `onSurface` text, 48dp tall. Behaviour: exactly one
segment selected; selection is announced; the control never
disables itself to show state (disabled is a separate state).

### D.10 Status badge (`SurfaceStatusBadge` / `StatusBadge`)

Visual: pill (radius full), padding 8×4, icon 14dp + caption text,
fill = opaque semantic container, text = paired on-container
colour (all ≥ 4.5:1). Five tones: success / warning / error / info
/ neutral, each with a fixed icon (check / warning / error / info /
circle). Behaviour: colour is never the sole signal — every badge
renders icon + text; the badge carries a semantics label equal to
its text.

### D.11 Summary metric (`SurfaceMetricCard`, `SurfaceStatTile`, `StatCard`)

Visual: icon chip 40×40 (12% tint of the accent, radius 12, icon
22dp) + large tabular metric (`metric` / `metricSmall`, `onSurface`)
+ label (`cardTitle`) + optional subtext (`bodySmall`,
`onSurfaceVariant`) + optional delta badge. `SurfaceStatTile`
scales the value down (`FittedBox`) so long values (e.g.
"₹18,500.00") shrink instead of overflowing a half-width card at
320dp. Behaviour: the whole card carries a semantics label
`"$label: $value[, $subtext]"`; tappable variants expose the label
as a button.

### D.12 Information card (`SurfaceCard`)

Visual: primary surface, radius 16, padding 16, hairline border,
soft shadow (12 blur, y 4). Behaviour: optional `onTap` (InkWell
with matching radius) + `semanticLabel` when tappable or when the
content is not self-describing; pressed state never shifts layout
bounds.

### D.13 List row (`SurfacePanel`, `TimetableItem`, `AssignmentCard`, `SubjectCard`, `FacultyCard`, `AnnouncementCard`, `NotificationItem`, dashboard `*Row` widgets)

Visual: secondary surface, radius 16, padding 12, hairline border,
no shadow; leading element (time block / icon chip / avatar) +
title (`cardTitle`) + detail (`bodySmall`, `onSurfaceVariant`) +
trailing (badge / action). The current item gets a primary leading
edge + "Now" badge (icon + text). Behaviour: rows are 48dp minimum
tap height where tappable; swipe actions (tasks delete) show a
clear affordance and always open a confirmation dialog; every row
carries a semantics label summarising its content in reading order.

### D.14 Announcement item (`SurfaceAnnouncementRow` / `AnnouncementCard`)

Visual: secondary panel; title (`cardTitle`) + category badge
(info tone) + body (`bodySmall`, `onSurfaceVariant`, max 3 lines,
ellipsis) + date (`caption`). Behaviour: tappable rows navigate to
the announcement detail; the semantics label is
`"$title. $body. $date"`.

### D.15 Avatar (`SurfaceProfileCard` avatar, `CircleAvatar` uses)

Visual: 56dp circle, `primaryContainer` fill, initials in
`metricSmall` / `onPrimaryContainer` or a 28dp person icon in
primary. Behaviour: initials are derived from the name (first +
last initial); a missing name falls back to "?" / the icon; the
avatar is decorative when the name text sits beside it.

### D.16 Profile section (`SurfaceProfileCard`)

Visual: primary card; avatar + name (`sectionTitle`) + subtitle
(`bodySmall`, `onSurfaceVariant`) + optional trailing action
(e.g. role badge). Behaviour: optionally tappable (whole card is
one 48dp+ target); semantics label is `"$name, $subtitle"`.

### D.17 Empty / loading / error states (`EmptyState`, `LoadingSkeleton`, `ErrorState`)

Visual: centred column on 24dp padding; 72dp tinted circle with a
32dp icon (primary container / error container); title
(`sectionTitle`); message (`body`, `onSurfaceVariant`, centred);
action button where applicable. Loading uses grey placeholder
blocks (84dp tall, `surfaceContainerHighest`) with a "Loading"
semantics label — skeleton, not a bare spinner, for waits >1s.
Behaviour: every async or list surface shows one of these — never
a blank screen, never a spinner without a label; error state always
offers Retry; a failed load keeps the previous content where one
exists.

### D.18 Confirmation dialog (`SurfaceDialog`)

Visual: floating surface, radius 28, padding 24, title
(`pageTitle`) + content (`body`, `onSurfaceVariant`) + actions
right-aligned with 8dp gaps; destructive confirm uses the error
colour and stays pushed away from the primary action. Behaviour:
focus moves inside on open, stays inside, returns to the opener on
close; barrier dismissible unless the action is destructive;
`SurfaceDialog.show<T>` returns the popped value (or null on
dismiss); the dialog is never used for primary navigation. (The
legacy `ConfirmDialog` was deleted in wave 3b — every call site
already used `SurfaceDialog`.)

### D.19 Bottom sheet (`SurfaceBottomSheet`)

Visual: floating surface, 28dp top radius, drag handle (32×4,
`onSurfaceVariant` at 40%), title (`sectionTitle`, semantics
header) + optional Reset action, scrollable content, full-width
Apply button. Behaviour: shown via `showSurfaceBottomSheet`
(scroll-controlled, safe-area aware);
swipe-down dismisses; dismissing with unsaved changes asks for
confirmation; Apply commits and closes, Reset clears the selection
without closing.

### D.20 Context menu

Visual: standard Material menu on the floating surface, radius 16,
`body` items with leading icons, destructive item in the error
colour separated by a divider. Behaviour: opened from a 48dp
trigger (never a precision tap); the trigger's label names the
menu's subject; Escape / outside-tap dismisses and returns focus
to the trigger. (No bespoke menu widget ships in Wave 2 — screens
use the framework `PopupMenuButton` styled by the theme; a
dedicated component is a redesign-wave item if a screen needs a
custom menu.)

### D.21 Notification indicator

Visual: 8dp filled primary dot for unread (read = `outlineVariant`
dot) + semibold/bold title; the dot is never the only signal.
Behaviour: unread state is announced as "Unread. $title…" in the
tile's semantics label; badge counts on nav items are used
sparingly and cleared after visiting; live count changes are
announced as a complete contextual phrase without moving focus.

### D.22 Progress indicator (`SurfaceProgressIndicator`)

Visual: linear — 6dp track in `surfaceContainerHighest`, progress
in primary (or the passed colour), pill-clipped; circular —
animated ring, track in `surfaceContainerHighest`, stroke 8dp,
centre label in `metricSmall`. Behaviour: determinate value
0.0–1.0 (clamped) or indeterminate; the percentage is exposed to
screen readers (`Semantics` value "75%"); animation is skipped
when reduced motion is on; the ring never blocks input.

### D.23 App header, page header, section header

See D.1–D.3. Shared rules: titles are semantics headers; eyebrow
text is uppercased caption with +1.2 tracking; headers never use
primary-coloured body text.

### D.24 Banners (`DemoBanner`, `OfflineBanner`)

Visual: `DemoBanner` — pill chip, `primaryContainer` fill,
"DEMO DATA — not real records" in `label` / `onPrimaryContainer`;
`OfflineBanner` — full-width strip, error container, "You are
offline (demo simulation). Changes will sync later." Behaviour:
the demo banner appears on every screen with demo data; the
offline banner appears at the top of the shell when the offline
simulation is on and disappears when it is off.

Wave 4 exception: the AI assistant screen does **not** render the
generic `DemoBanner`. Its error-edged demo strip ("AI backend not
connected in Phase 1 — demo answers only.") is that screen's demo
indicator — same signal, more specific — and a second banner cost
enough of the screen's fixed column to overflow it at 320dp / 1.5×
text. Every other demo-data screen keeps the banner.

### D.25 Chart container (`SurfaceChartContainer` + `SurfaceBarChart`)

Visual: primary card; title (`sectionTitle`, semantics header) +
optional subtitle (`bodySmall`) + trailing action; bars in primary
(28dp wide, 6dp top radius), value labels above (`label`), category
labels below (`caption`, max 2 lines). Behaviour: every bar shows
its value with its unit; the axis unit lives in the subtitle; a
`semanticSummary` gives screen readers the full values in words
(the visual bars are `ExcludeSemantics`); empty data shows the
empty state, never a blank chart; a table alternative and a text
summary of the key insight are redesign-wave items for the
dashboard charts.

---

## E. Component states

Every interactive component specifies all of these; a state that
is not visually distinguishable in **both** themes is a defect.
State contrast parity is checked per theme — never assume
light-mode values carry over.

| State | Visual | Behaviour |
|---|---|---|
| Default | Spec fill/border/text for the component | — |
| Pressed | InkWell ripple within the component's radius; press scale 0.95–1.05 where the component animates, restored on release; never shifts layout bounds or causes jitter | Feedback within 80–150ms of tap; tap cancels any in-progress animation immediately |
| Focused | 2dp primary border (inputs) / visible focus ring 2–4px, 3:1 against adjacent colours | Focus order = visual order; sticky UI never hides the focused control; focus returns to the opener after a dialog/sheet closes |
| Disabled | Opacity 0.38–0.5, disabled-text colour (still ≥4.5:1 on surface), no tap action, semantic disabled | Cannot be tapped; submit buttons stay enabled during validation except while a request is in flight |
| Selected | `primaryContainer` fill + `onPrimaryContainer` text/icon; nav indicator pill; semibold label | Announced as selected; selection is never colour-only (weight + indicator change too) |
| Loading | Spinner replaces the action icon (buttons, 18dp) / skeleton blocks (lists); button disabled while loading | Waits >1s use skeleton, not a bare spinner; loading state is announced |
| Error | Error-coloured edge + error text below the field stating cause + how to fix; error icon + text, never colour alone | Failed submit keeps every entered value; multi-error forms focus a linked error summary after submit; inline errors are retained |
| Success | Success container fill + icon + text (badges, confirmations, toasts) | Announced as a complete phrase; toasts auto-dismiss in 3–5s and never steal focus |

Motion tokens (`AppMotion`): micro 140ms, press 160ms, card
240ms, screen 280ms, onboarding 350ms, hero 400ms, stagger step
40ms, stagger budget 480ms. Curves: `standard` = M3 emphasized
easing, `emphasizedDecelerate` for entrances,
`emphasizedAccelerate` for exits. Exit animations ~60–70% of enter
duration. Animate transform/opacity only. Reduced motion
(`motionEnabled`) skips entrances to their final state.

---

## F. What was removed, and why

| Removed | Why |
|---|---|
| `lib/shared/widgets/glass/` (8 files, 22 public classes) | Translucent fills + per-surface blur made contrast depend on the background and cost a filter per surface; the device verdict called the result artificial. Replaced 1:1 by `lib/shared/widgets/surface/`. |
| `GlassVariant` / `GlassTokens` | Blur radii, translucent fills, gradient + orbs. Replaced by `SurfaceVariant` / `SurfaceTokens` (opaque fills, shadow scale). |
| `GlassMode` / `GlassNotifier` / `glassModeProvider` / `GlassModeScope` | The surface system has no mode. No screen reads a mode any more. |
| Settings "Glass effect" section | **Removed, not migrated.** It represented no legitimate user preference beyond the material itself (a blur fallback, not a density/content choice). Any future display preference (e.g. density) belongs to the redesign wave's Settings rebuild. |
| `student_os.glass_mode` preference key | Orphaned by the provider deletion. Removed once in `PrefsService.init()` on upgrade; no user data depends on it. |
| `metric_card.dart`, `page_header.dart` | Dead code (0 importers). Superseded by `SurfaceMetricCard` / `SurfaceProgressIndicator.circular` and `SurfaceDashboardHeader`. |
| `dialogs.dart` (`ConfirmDialog`, `FilterBottomSheet`) | Dead code in wave 3b (0 call sites — every screen already used `SurfaceDialog` / `SurfaceBottomSheet`). Deleted in wave 3b. |
| `phase16_glass_*` goldens (7) | Superseded by `phase16_surface_*` goldens. All 47 goldens regenerated in Wave 2 (see §G). |
| `reduced_blur_mode.png` screenshot stop | The mode no longer exists; the 12-stop emulator walk is now 11 stops. |

Legacy widgets kept (not a competing set): `cards.dart`
(`StatusBadge`, `AssignmentCard`, `TimetableItem`, `SubjectCard`,
`FacultyCard`, `AnnouncementCard`, `NotificationItem`),
`app_card.dart` (`AppCard`, `StatCard`, `SectionHeader`),
`buttons.dart`, `fields.dart`, `states.dart`,
`motion.dart`, `demo_banner.dart`. These are already opaque,
token-driven widgets — the content-row half of the system; the
surface library is the primitive/chrome half. `SurfaceStatusBadge`
and `SurfaceNotificationTile` delegate to `StatusBadge` /
`NotificationItem` so there is exactly one badge and one
notification tile implementation.

## G. Verification (Wave 2)

- `dart format --set-exit-if-changed lib test` — clean.
- `flutter analyze` — no issues.
- `flutter test` — **209 tests: 208 passed, 1 skipped, 0 failed**
  (baseline 214: 213 passed, 1 skipped). Delta: glass tests removed
  (25 + 7), surface tests added (27 + 7); phase16 58 → 52 (glass
  variant/mode groups deleted, surface variant + zero-blur groups
  added); phase15 36 → 35 (glass-persistence test deleted). The 1
  pre-existing skip (faculty dashboard 320×568) is unchanged.
- Goldens: all 47 regenerated (`flutter test --update-goldens` on
  the four golden files only) and visually inspected — surface card
  primary + student dashboard light compared against the Phase 1.6
  masters. Layout/content identical; only the surfaces changed
  (flat ivory background, opaque cards, solid nav bar). One
  pre-existing golden artifact noted: the "View all" TextButton
  renders as a solid indigo block in the golden-test font pipeline
  — it was already like that in the Phase 1.6 masters, not a Wave 2
  regression.
- Zero-`BackdropFilter` is enforced by test at component level
  (`surface_test.dart`), scaffold level, dark-theme level and app
  level (`phase16_test.dart`).

## H. Deferred to the redesign wave (explicit)

- ~~Visual redesign of the shell, all 7 role dashboards and every
  screen (layout, hierarchy, spacing audit 320–430dp + text
  scaling) — Wave 2 was a platform swap only; sections, order,
  demo data and navigation are unchanged.~~ **Done for the shell
  and all 7 role dashboards in wave 3a** (see
  `docs/phases/phase-1.8/wave-3a-report.md`). **Done for every
  non-dashboard screen in wave 3b** (see
  `docs/phases/phase-1.8/wave-3b-report.md`): schedule, tasks, AI
  assistant, profile, settings, notifications, attendance,
  onboarding, role picker.
- ~~Settings rebuild (including any density preference the removal
  of "Glass effect" leaves open).~~ **Done in wave 3b** — Appearance,
  Display (density + text size), Accessibility (reduced motion),
  Notifications (per-category switches), Account, Connectivity,
  About. All preferences local-only, persisted in SharedPreferences.
- ~~Migrating `ConfirmDialog` / `FilterBottomSheet` call sites to
  `SurfaceDialog` / `SurfaceBottomSheet` (both exist; call sites
  still use the legacy versions).~~ **Done in wave 3b** — there were
  no call sites left; the legacy `dialogs.dart` was deleted.
- Global search, dashboard personalization (student + faculty) and
  advanced filters (tasks, schedule, attendance, notifications) —
  **done in wave 3b** (see `docs/phases/phase-1.8/wave-3b-report.md`).
- Table alternative + text summary for dashboard charts (§D.25).
- Dedicated context-menu component if a screen needs a custom
  menu (§D.20).
- TalkBack / real-device verification (no device on the dev VM);
  the 11-stop emulator screenshot walk needs re-running on the new
  UI in CI.
- A new debug APK build from the surface system (the
  `*-glassmorphic-*` APK name must not be reused).

## I. Wave 3b additions (2026-12-09)

- **Global search** (`lib/features/search/search_screen.dart`,
  route `/search`, entry point: the Search button in the shared
  `DashboardHeader`). Searches local demo content only — classes
  (de-duplicated by subject), tasks, announcements, and (faculty
  only) the Section A roster — grouped by category. Recent searches
  (last 8) persist locally via `searchHistoryProvider`; a category
  switched off in Settings is not searchable either.
- **Dashboard personalization** (`dashboard_layout_provider`,
  `dashboard_customise_sheet.dart`): student + faculty only.
  Show/hide + reorder via up/down buttons (never drag-only),
  density choice, Reset to defaults, Apply to commit. Layout
  persists per role as JSON; unknown/missing keys fall back to the
  default order.
- **Display preferences** (`displayPrefsProvider`): density
  (comfortable/compact → `ThemeData.visualDensity`), text size
  (device default / large 1.3× floor / extra large 1.5× floor —
  a larger device setting is never reduced), reduced motion (ORed
  with the system `disableAnimations`). Applied at the app root in
  `StudentOsApp.builder`. All local-only.
- **Notification preferences** (`notifications_provider`): one
  switch per announcement tag, filtering the notifications list and
  search; read state is in-memory only (opening a detail marks it
  read). Detail screen at `/notification/:index`.
- **Advanced filters**: tasks (status + priority + due date, with
  removable active-filter chips and "Clear completed"), schedule
  (subject chips, both views), attendance (name search + present/
  absent chips), notifications (category chips).
- **Settings rebuild**: Appearance, Display, Accessibility (reduced
  motion + an informational TalkBack row — no fake toggle),
  Notifications, Account (read-only info + Switch role),
  Connectivity, About. Nothing claims a backend sync.
- Root `DESIGN_SYSTEM.md` was verified NOT stale in wave 3b: Wave 2
  had already rewritten it as the Phase 1.8 surface spec. Wave 3a's
  staleness note was wrong; the only genuinely stale parts were the
  `ConfirmDialog` / `FilterBottomSheet` rows (§7b/§8), removed with
  the `dialogs.dart` deletion in this wave.
