# ui-ux-pro-max skill digest — Student OS Phase 1.8 ("Calm Academic Premium")

**Skill installed:** `~/workspace/custom-skills/ui-ux-pro-max/` — v2.0, commit
`9ea32ac`, MIT, verified 2026-12-09 (see `INSTALL_VERIFIED.md` in the skill dir).
**What it is:** a searchable local design-intelligence database (80 searchable styles /
51 active, 194 product palettes + reasoning profiles, 74 font pairings, 141 UX
guidelines, 105 icons, 25 chart types, 23 stacks) plus a stdlib-only Python search
engine (`scripts/search.py`) that generates design systems, exports W3C DTCG / CSS
tokens, and returns stack-specific guidelines. It gives *guidance and rules*, not a
component library and not Flutter code.

**How implementation agents must use it:** run the search tool for each decision
(`python3 scripts/search.py "<query>" --design-system`, `--domain ux|style|color|
typography|icons|chart`, `--stack flutter`), read `references/quick-reference.md`
for the full rule set and `references/pro-rules.md` before delivery. Never present a
0-result search as if it returned data; retry once narrower, then say so and label
general guidance as fallback.

---

## 1. Product design direction for a premium education app

**The skill's literal answer for this app is WRONG for this brief — override it.**
Running `--design-system` on `"education student mobile app calm premium"` returned
**Claymorphism** (soft 3D, chunky, playful, toy-like, thick 3–4px borders, 16–24px
radii) with **Baloo 2 / Comic Neue** typography and a playful indigo `#4F46E5` +
energetic orange accent. That is the skill's education default: its
`products.csv` "Educational App" row (No. 9) recommends "Claymorphism +
Micro-interactions", "playful colors + clear hierarchy", "age-appropriate design" —
and its "Kids Learning" row is the same family. That direction is for children's
apps, not a premium academic product, and it conflicts with the Phase 1.8 brief
(replace glassmorphism with a surface-based design system; professional, not
artificial/AI-generated).

**The correct anchor inside the skill is the LMS row (products.csv No. 179):**
"Flat Design + Accessible & Ethical", secondary "Minimalism & Swiss Style",
palette "Calm blue + course category colors + grade green + alert red", dashboard
"Education Analytics Dashboard", key considerations: "Dashboard with enrolled
courses. Assignment deadlines. Gradebook view. Discussion forums. File upload.
Calendar integration. Mobile offline sync." The "Micro-Credentials/Badges Platform"
row (No. 29) similarly uses "Minimalism & Swiss Style + Flat Design" with
"Trust Blue + Gold (#FFD700)".

**Recommended style from the skill's own style search:** `"minimal calm premium
academic" --domain style` returns **Minimalism & Swiss Style** (active, light AND
dark supported, accessibility risk: low): "Clean, simple, spacious, functional,
white space, high contrast, geometric, sans-serif, grid-based, essential" —
"Best For: Enterprise apps, dashboards, documentation sites, SaaS platforms,
professional tools". Its rules: grid-based layout, clear type hierarchy, no
unnecessary decorations, single primary accent, subtle hover 200–250ms, sharp
shadows if any, `--border-radius: 0px`, `--shadow: none`. Adapt (don't copy) for
mobile: keep the grid discipline, white space, and single-accent restraint; use
small radii (the skill's 0px is a web-landing default) and soft surface elevation
instead of hard shadows, per the surface-based brief.

**Design dials (skill `--design-system` flags):** for this redesign use low
variance (1–3, centered/minimal), low motion (1–3, subtle micro-interactions),
standard density (4–7; 16–64px spacing scale). Note the skill's own rule: at
`--density >= 7` (or for internal-tool queries) it selects an app-shell layout and
**excludes blur-heavy styles** — consistent with dropping glassmorphism.

**Anti-patterns the skill attaches to education products:** "Dark modes + Complex
jargon" (from the generated system) and generally: "AI purple/pink gradients",
mixing flat & skeuomorphic randomly, emoji as icons.

## 2. Mobile design systems (how the skill expects a system to be built)

- **Always start with `--design-system`** for a product-wide direction; it aggregates
  product/style/color/landing/typography matches, applies reasoning rules, and returns
  pattern + style + colors + typography + effects + anti-patterns + pre-delivery
  checklist. Persist it with `--persist --output-dir <project-root>` into
  `design-system/<project-slug>/MASTER.md` (global source of truth) plus per-page
  overrides in `design-system/<project-slug>/pages/`; `--force` needs explicit user
  authorization and an existing MASTER.md must be read first, never silently discarded.
- **Tokens:** `--tokens dtcg` prints W3C Design Tokens JSON (`$value`/`$type`, `color`,
  `font`, and a `semantic` layer such as `color.primary`, `color.on-primary`,
  `color.background`, `font.heading`); `--tokens css` prints `:root` custom
  properties (`--color-primary`, `--font-heading`, …). Dark-mode results emit resolved
  dark values. With `--persist`, `tokens.json` / `tokens.css` are written next to
  MASTER.md. **In Flutter, translate these into a `ColorScheme`/`ThemeData` token
  file — do not keep hex in widgets** (see §3).
- **Theme migration checklist (README, "Apply a theme to an existing app"):** Audit
  (find hard-coded values), Map (reuse semantic roles: `background`, `surface`,
  `foreground`, `primary`, `border`, `ring`; add missing roles per the library's
  conventions), Migrate (replace hard-coded values with token references in small
  component batches — changing tokens alone won't affect styles that don't use them),
  Verify (contrast, hover/focus/disabled states, responsive layouts, every supported
  theme after each batch).
- **Style discipline:** match style to product type; one style across all pages;
  effects (shadows, blur, radius) aligned with the chosen style; consistent elevation/
  shadow scale for cards, sheets, modals; one icon set/visual language; one primary
  CTA per screen; secondary actions visually subordinate.

## 3. Flutter implementation notes (from `data/stacks/flutter.csv`, 52 rows)

Categories: Widgets 4, State 5, Layout 5, Lists 4, Navigation 4, Async 4, Theming 4,
Animation 4, Forms 4, Performance 4, Accessibility 3, Testing 3, Platform 2, Packages 2.
The most load-bearing rules for this redesign:

- **Theming:** use `ThemeData` for consistent theming; use `ColorScheme` — "Material 3
  color system", Do: `ColorScheme.fromSeed()`, Don't: `primaryColor: Colors.blue` /
  individual color properties; access theme via `context` (dynamic theme access);
  support dark mode / respect system theme.
- **Navigation:** use Navigator 2.0 or GoRouter (declarative routing; Do: `go_router`,
  Don't: `Navigator.push` for complex apps); use named routes; handle back button
  with `PopScope` (Android back behavior and predictive back, Android 14+); pass typed
  route arguments. (Student OS already uses GoRouter — this confirms, not changes, it.)
- **State:** prefer Riverpod or Provider for complex apps ("Use state management for
  complex apps — Provider Riverpod BLoC"); `setState` only for minimal local state,
  never call `setState` during build; dispose resources/controllers/subscriptions.
  (Student OS already uses Riverpod — confirmed.)
- **Widgets/Layout:** prefer `StatelessWidget` when possible; keep widgets small
  (single responsibility); use `const` constructors; prefer composition over
  inheritance; use `Column`/`Row`, `Expanded`/`Flexible`, `SizedBox` for spacing,
  `LayoutBuilder` for responsive layouts; avoid deep nesting.
- **Lists:** `ListView.builder` (lazy building); provide `itemExtent` when known;
  use keys for stateful items; `SliverList` for custom scroll.
- **Async:** `FutureBuilder` / `StreamBuilder`; always handle loading AND error states;
  cancel subscriptions.
- **Animation:** implicit animations for simple cases; `AnimationController` for complex;
  dispose controllers; use `Hero` for shared-element transitions.
- **Forms:** `Form` widget; `TextEditingController`; validate on submit; dispose controllers.
- **Performance:** `const` widgets; avoid rebuilding the entire tree; `RepaintBoundary`
  to isolate repaints; profile with DevTools ("measure before optimizing").
- **Accessibility:** `Semantics` widget for screen reader support; support large fonts
  via `TextScaler` (nonlinear text scaling); test with TalkBack and VoiceOver.
- **Testing/Platform/Packages:** widget tests + integration tests, mock dependencies;
  platform checks / `kIsWeb`; use pub.dev packages only after checking quality.
- **⚠️ Data-quality caveat:** every flutter.csv row stamps "Applies To: flutter 3.44.x
  (current stable line), Verified At: 2026-08-13". Flutter 3.44.x is not a real stable
  release (Student OS targets Flutter 3.35.7). Treat the *guidance* as sound but do
  not trust the CSVs' version stamps; verify API claims against Flutter docs / pubspec.

## 4. Navigation (quick-reference §9, priority HIGH)

- Bottom navigation max **5 items**, with **labels + icons** (icon-only nav harms
  discoverability); bottom nav is for **top-level screens only**, never nest
  sub-navigation inside it.
- Current location must be visually highlighted (color, weight, indicator).
- Primary nav (tabs/bottom bar) vs secondary nav (drawer/settings) clearly separated;
  don't mix Tab + Sidebar + Bottom Nav at the same hierarchy level.
- Back navigation predictable and consistent; preserve scroll/state; never silently
  reset the navigation stack or jump to home; support system gesture navigation
  (iOS swipe-back, Android predictive back) without conflict.
- All key screens reachable via deep link; after a route change, move focus to main
  content for screen readers.
- Modals/sheets must offer a clear close/dismiss affordance (swipe-down on mobile);
  modals must not be used for primary navigation flows.
- Search easily reachable (top bar or tab) with recent/suggested queries; badges on
  nav items sparingly, cleared after visiting; overflow/"more" menu instead of cramming.
- Dangerous actions (delete account, logout) visually and spatially separated from
  normal nav items; if a nav destination is unavailable, explain why instead of
  silently hiding it.
- Large screens (≥1024px) prefer sidebar; small screens use bottom/top nav (Material
  Adaptive). Core navigation must remain reachable from deep pages.

## 5. Layout (quick-reference §5 + pro-rules.md)

- **Mobile-first**, then scale up; systematic breakpoints (skill's web-oriented set:
  375 / 768 / 1024 / 1440 — see §10 caveat for the 320–430dp audit).
- No horizontal scroll on mobile; content fits viewport width; never disable zoom.
- **4/8dp spacing rhythm** for padding/gaps/section spacing; vertical rhythm tiers
  (e.g. 16/24/32/48) by hierarchy; same UI levels must not have inconsistent spacing.
- **Safe areas:** respect top/bottom safe areas for all fixed headers, tab bars, CTA
  bars; add spacing for status/navigation bars and gesture home indicator; keep
  primary touch targets away from notch, Dynamic Island, gesture bar, screen edges.
- Fixed navbar/bottom bar must reserve safe padding for underlying content; add
  bottom/top content insets so lists are not hidden behind fixed bars; avoid nested
  scroll regions.
- Consistent content width per device class (phone/tablet); adaptive gutters —
  increase horizontal insets on larger widths and in landscape; long-form text must
  not run edge-to-edge on tablets (readable measure).
- Content priority: core content first on mobile; fold or hide secondary content.
  Visual hierarchy via size, spacing, contrast — not color alone.
- Cards/surfaces clearly separated from background in light mode (sufficient
  opacity/elevation, not over-transparent); borders/dividers visible in **both** themes.
- Chips/badges: wrap the collection before shrinking labels; a `+n` overflow summary
  must be an operable disclosure, not a hidden value; keep essential labels available.

## 6. Typography (quick-reference §6)

- Base **16px** body text on mobile (avoids iOS auto-zoom); never body text < 12px.
- Line-height **1.5–1.75** for body; line length 35–60 chars mobile, 60–75 desktop
  (65–75 chars general limit); prefer wrapping over truncation; when truncating, use
  ellipsis and provide full text via tooltip/expand.
- Consistent type scale (e.g. 12 14 16 18 24 32); use the platform type system —
  Material's 5 type roles (display, headline, title, body, label).
- Weight hierarchy: bold headings (600–700), regular body (400), medium labels (500).
- Match heading/body font personalities (font pairing); respect default letter-spacing
  per platform; avoid tight tracking on body text.
- Balanced wrapping on short headings is a progressive enhancement only — designs
  must still work with natural wrapping; never force final words together with blanket
  non-breaking spaces. Long URLs/IDs reflow with `overflow-wrap: anywhere`.
- Use tabular/monospaced figures for data columns, prices, and timers to prevent
  layout shift. Whitespace intentionally groups related items and separates sections.

## 7. Color systems (quick-reference §6 + pro-rules.md)

- **Semantic color tokens, not raw hex in components** (primary, secondary, error,
  surface, on-surface, background, foreground, border, ring). Token-driven theming:
  semantic tokens mapped per theme across all surfaces/text/icons.
- **Contrast:** normal text ≥ 4.5:1, large text 3:1; meaningful icons and control
  boundaries ≥ 3:1 against adjacent colors; accessible pairs 4.5:1 (AA) or 7:1 (AAA) —
  verify with tools, don't eyeball.
- **Dark mode:** use desaturated / lighter tonal variants, **not inverted colors**;
  design light/dark variants together; test contrast separately in each theme —
  never assume light-mode values carry over. State contrast parity: pressed/focused/
  disabled states equally distinguishable in both themes.
- **Color is never the only indicator:** functional color (error red, success green,
  badge meaning) must include an icon/text/pattern as well; decorative icons must not
  carry information. (Charts: avoid red/green-only pairs for colorblind users;
  supplement with patterns/textures/shapes.)
- Avoid gray-on-gray; darker text on light backgrounds. Modal/drawer scrim: measure
  the composed result and use a scrim strong enough to isolate foreground content —
  don't reuse one opacity without checking the actual background.

## 8. Component design

- **Icons (pro-rules.md):** no emoji as structural icons — vector icons only (Lucide
  / platform vector icons; in Flutter: Material Symbols / Icon widgets, never emoji);
  SVG/platform vector assets that scale and theme; **one icon family and style** across
  the product; icon sizes as design tokens (e.g. icon-md = 24pt); **consistent stroke
  width** within a visual layer (1.5px or 2px); **filled vs outline discipline** — one
  icon style per hierarchy level, never mixed at the same level; align icons to text
  baseline with consistent padding; use official brand assets with correct proportions
  and clear space. Semantics from use, not glyph: decorative icons beside visible text
  hidden from the accessibility tree; meaningful standalone icons get a text
  alternative; icon controls get an accessible name plus selected/pressed/expanded state.
- **Buttons / CTAs:** one primary CTA per screen; pressed feedback (ripple/opacity/
  elevation) within 80–150ms; disabled states visually clear (reduced opacity
  0.38–0.5) + semantic disabled + no tap action; controls that look tappable must do
  something.
- **Cards / surfaces:** consistent elevation/shadow scale; pressed-state visuals must
  not shift layout bounds or cause jitter (color/opacity/elevation transitions only);
  subtle press scale 0.95–1.05, restored on release.
- **Forms & feedback (§8):** visible label per input (never placeholder-only); error
  shown below the related field, connected via semantics, stating cause + how to fix;
  validate on blur (not keystroke); don't flag a field before the user has entered
  something and left it; keep submit enabled and show what to fix on click (disable
  only while the request is in flight); a failed submit keeps every entered value;
  multi-error forms focus a linked error summary after submit; inline field errors
  retained; helper text persistent below complex inputs; progressive disclosure for
  complex options; confirm before destructive actions; undo support ("Undo delete"
  toast); toasts auto-dismiss 3–5s, must not steal focus; dialogs move focus inside
  on open, keep Tab inside, close on Escape, return focus to opener; confirm before
  dismissing a sheet/modal with unsaved changes; allow paste everywhere (incl.
  password/OTP); accept forgiving formats.
- **Charts & data (§10, for dashboards/attendance/grades):** match chart type to data
  (trend → line, comparison → bar, proportion → pie/donut; no pie for >5 categories);
  always show legend near the chart; tooltips/data labels on tap with exact values;
  label axes with units, readable scale; provide a table alternative for accessibility
  + a text summary of the key insight for screen readers; empty state ("No data yet" +
  guidance), loading skeleton, and error-with-retry states — never a blank/broken
  chart; aggregate 1000+ points; locale-aware number/date formatting; interactive
  chart elements keyboard-navigable with ≥44pt tap areas; data lines/bars vs
  background ≥3:1, data text ≥4.5:1.

## 9. Accessibility (quick-reference §1, priority CRITICAL)

- Contrast 4.5:1 normal text (3:1 large text); visible focus rings 2–4px with 3:1
  state contrast (visible focus alone is not enough — WCAG 2.2 AAA `focus-appearance`).
- Screen-reader labels for icon-only buttons (`accessibilityLabel` in native);
  meaningful `accessibilityLabel`/`accessibilityHint`; logical reading order;
  **focus order matches visual order**; sticky UI/overlays must not hide the
  keyboard-focused control (`focus-not-obscured`, WCAG 2.2 AA).
- Support system text scaling (Dynamic Type / `TextScaler`); avoid truncation as text
  grows; respect `prefers-reduced-motion` / reduced-motion (reduce/disable animations).
- Heading hierarchy sequential, no level skip; skip-to-content for keyboard users.
- Every drag action needs a single-pointer and keyboard alternative; swipe-only
  interactions need button/keyboard alternatives; carousels/auto-rotating content
  need pause/stop controls and must stop on focus or reduced motion.
- Authentication must allow password managers and paste, with a non-cognitive
  alternative. Live badge/count changes announced as a complete contextual phrase
  without moving focus. Failed forms retain inline errors (see §8).
- Search contract for a11y work: query one observable outcome at a time, semantic
  outcome first (e.g. `"error summary validation" --domain ux`), then a component
  domain (`--domain icons`) and only then the stack. Do not accept a generic
  accessibility result for a specific interaction or WCAG criterion.

## 10. Interaction states (quick-reference §2 + §7, pro-rules.md)

- **Touch targets:** ≥ 44×44pt (iOS) / ≥ 48×48dp (Android); expand the hit area when
  the visual icon is smaller; minimum 8px/8dp gap between targets; keep targets away
  from screen edges; no precision taps on small icons/thin edges.
- **Feedback speed:** visual feedback within 80–150ms of tap (pro-rules) / 100ms
  (quick-ref `tap-feedback-speed`); input latency < ~100ms; per-frame work < ~16ms.
- **Timing tokens:** choose shared motion tokens by distance, complexity, platform,
  and user context — **never one duration/easing copied to every transition**;
  deceleration when arriving, acceleration when leaving, linear only for constant-rate
  progress; exit animations ~60–70% of enter duration; stagger list/grid entrance
  30–50ms per item; prefer spring/physics curves; animate transform/opacity only
  (never width/height/top/left); animations interruptible (tap cancels in-progress
  animation immediately) and must never block input; rapid state changes must set the
  final semantic state explicitly and never depend on an animation-end event.
- **Meaning & continuity:** every animation expresses cause-effect, not decoration;
  1–2 animated elements per view max; state changes animate smoothly, not snap;
  page transitions keep spatial continuity (shared element / directional slide;
  forward = left/up, backward = right/down); modals/sheets animate from their trigger
  source; drag/swipe/pinch give real-time visual response tracking the finger.
- **Haptics/gestures:** haptic for confirmations/important actions, avoid overuse;
  use platform-standard gestures, don't redefine them; don't block system gestures;
  one primary gesture per region; no nested tap/drag conflicts; swipe actions show
  clear affordance (chevron/label); drag needs a movement threshold to avoid accidents.
- **Loading:** disable button during async ops with spinner/progress; skeleton/shimmer
  (not long blocking spinners) for waits >1s; match feedback to expected wait.

## 11. Responsive mobile layouts

- Mobile-first; the skill's breakpoint set is web-oriented (375 / 768 / 1024 / 1440).
  **For Phase 1.8, translate to the brief's 320–430dp audit + text scaling** — the
  skill has no dp-specific breakpoints; verify on small phone (375px), large phone,
  and tablet, portrait + landscape, and with largest system text size.
- Essential text must reflow without clipping at narrow widths, browser zoom, text
  scaling, and user spacing overrides; long tokens wrap safely; chip/tag collections
  wrap or use an operable `+n` disclosure.
- Orientation: keep layout readable and operable in landscape; horizontal insets/
  gutters adapt by device size and orientation; adaptive navigation (sidebar ≥1024px,
  bottom/top nav on phones).
- Reserve space for async content (CLS < 0.1 on web; on mobile: no layout jumps when
  images/data load); virtualize lists with 50+ items; lazy-load below-the-fold content.
- Performance rules that protect perceived quality: WebP/AVIF + lazy loading (web);
  on mobile the equivalents are const widgets, minimal rebuild scope, `RepaintBoundary`,
  and profiling with DevTools before optimizing (see §3).

## 12. UI quality checks (the gates before delivery)

**Canonical pre-delivery checklist (pro-rules.md — "the only one"), mobile scope:**
Process — ran only searches relevant to the interface; reviewed quick-reference §1–§3
as a final pass; tested on 375px (small phone) and in landscape; verified with
reduced-motion enabled and Dynamic Type/largest system text; checked dark-mode
contrast independently; confirmed all touch targets ≥44pt and no content hidden
behind safe areas.
Visual — no emojis as icons; all icons one consistent family/style; official brand
assets correct; pressed states don't shift layout; semantic theme tokens used
consistently (no ad-hoc per-screen hard-coded colors).
Interaction — pressed feedback on all tappables; touch targets met; shared,
platform-appropriate motion tokens; disabled states clear and non-interactive;
screen-reader focus order matches visual order with descriptive labels; no
nested/conflicting gestures.
Light/dark — primary AND secondary text ≥4.5:1 in both themes; dividers/borders and
interaction states distinguishable in both modes; scrim measured against the real
background; both themes tested, not inferred.
Layout — safe areas respected; scroll content not hidden behind fixed/sticky bars;
verified small phone / large phone / tablet, portrait + landscape; gutters adapt by
size/orientation; 4/8dp rhythm maintained; long-form text measure readable.
Accessibility — decorative icons hidden from the a11y tree; meaningful images/icons
have text alternatives; icon controls have accessible names + state; form fields have
labels/hints/clear errors; color is not the only indicator; reduced motion and dynamic
text supported without breakage; sticky UI/overlays don't obscure keyboard focus;
drag/swipe-only interactions have alternatives; auth allows password managers/paste;
auto-rotating content has pause/stop; failed forms retain inline errors + focus a
linked error summary.

**Design-system pre-delivery checklist (generated output):** no emojis as icons (SVG:
Heroicons/Lucide); cursor-pointer on clickable elements (web); interaction timing
follows platform/component/user preference; light-mode text contrast 4.5:1 minimum;
focus states visible; `prefers-reduced-motion` respected; text/chips/badges reflow
without clipping; responsive at 375/768/1024/1440px.

---

## 13. What the skill does NOT cover (gaps the redesign must fill elsewhere)

- **"Calm Academic Premium" itself.** The skill has no such named style; its education
  defaults are playful/kids-oriented (Claymorphism, Baloo 2/Comic Neue). The direction,
  the exact palette, and the type pairing must be decided by the design lead and
  justified against the skill's rules (Minimalism & Swiss Style + LMS row is the
  grounded starting point in §1), not taken from the generator's first answer.
- **Exact color values and dark-mode token values.** The generator emits one palette
  per query; the dark theme must be designed as desaturated tonal variants and
  contrast-checked independently — the skill does not hand you a finished light+dark
  token set for this product.
- **Flutter widget code / a component library.** The skill gives guidelines
  (ColorScheme, GoRouter, const constructors, Semantics…) but no ready-made widgets,
  no screen layouts, and no Figma file. All 7 role dashboards, the shell, and every
  screen are still designed and built by the implementation agents.
- **dp-specific responsive rules (320–430dp) and text-scaling audit procedure.** The
  skill's breakpoints are px/web-oriented; the 320–430dp + scaling audit is a Phase 1.8
  requirement the skill does not define.
- **Real-device QA method.** It says "test with TalkBack/VoiceOver" and "test on 375px
  and landscape" but gives no device-test procedure, no screenshot-diff process, and
  no performance budget for this app.
- **Material 3 Expressive specifics.** The style exists in the catalog as a mobile
  Material variant, but the skill's Flutter guidance is generic Material 3; expressive
  motion/shape details must come from Material docs.
- **Localization / Indian context, offline sync design, and backend-driven UI** (roles,
  permissions, institution data) — out of scope for a UI-style skill.
- **Stack CSV version stamps are unreliable** (flutter.csv claims "3.44.x, verified
  2026-08-13" — not a real stable release). Verify every API/version claim against
  Flutter docs or the project's pubspec (Flutter 3.35.7 / Dart 3.9.2).
- **Premium tier** (brand identity, logo, banners, asset generation via uupm.cc) was
  not purchased or evaluated; the open-source skill covers UI/UX only.

---

## 14. Commands implementation agents should run

From `~/workspace/custom-skills/ui-ux-pro-max/` (Python 3.x, stdlib only):

```bash
# Product-wide direction (override the playful education default per §1)
python3 scripts/search.py "education student mobile app calm premium" --design-system -p "Student OS" --variance 3 --motion 3 --density 5
# Tokens for the Flutter theme file
python3 scripts/search.py "education student mobile app calm premium" --design-system --tokens dtcg
# Focused rules
python3 scripts/search.py "bottom navigation five items" --domain ux
python3 scripts/search.py "minimal calm premium academic" --domain style
python3 scripts/search.py "accessible color pairs dark mode" --domain ux
python3 scripts/search.py "material 3 navigation bottom bar cards" --stack flutter
```
