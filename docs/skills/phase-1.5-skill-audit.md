# Skill Audit — Student OS Phase 1.5 (Premium Mobile UI/UX Transformation)

Only skills whose `SKILL.md` was actually read are listed as used or rejected.
No skill is claimed as applied unless it was inspected. All 14 candidate
`SKILL.md` files were read in full on 2026-12-08, plus the Phase 1 audit,
`DESIGN_SYSTEM.md`, `lib/core/theme/tokens.dart` and
`lib/core/theme/app_theme.dart`.

Project context for this phase: Flutter 3.35.7 / Dart 3.9.2, Android-only,
Flutter + Riverpod + GoRouter, Material 3, light + dark themes, 7 roles,
43 passing tests, 14 screens, shared widgets in `lib/shared/widgets/`.
Phase 1.5 changes the UI/UX only — no backend, no new data layer, no
restructure. Anything that would require those is out of scope for this audit.

## Decisions at a glance

| Skill | Verdict |
|---|---|
| `mobile-design` | SELECTED (governing constraints, carried from Phase 1) |
| `material-design` | SELECTED (M3 baseline, carried from Phase 1, applied selectively) |
| `m3-expressive` | SELECTED (the premium upgrade path — with verification conditions) |
| `flutter-dev` | SELECTED (implementation discipline, carried from Phase 1) |
| `flutter-animations` | SELECTED (new — the motion implementation vehicle) |
| `flutter-add-widget-test` | SELECTED (testing, carried from Phase 1) |
| `micro-interaction` | SELECTED — principles only (its code is web/React, not Flutter) |
| `motion-design` | SELECTED (motion strategy / personality / timing) |
| `accessibility-compliance-accessibility-audit` | SELECTED (audit method, adapted to Flutter) |
| `flutter-build-responsive-layout` | SELECTED (carried from Phase 1) |
| `flutter-fix-layout-issues` | SELECTED (supporting — overflow verification for new layouts) |
| `interaction-design` | REJECTED (redundant overlap, web/React code) |
| `mobile-android-design` | REJECTED as implementation skill (Jetpack Compose, not Flutter) |
| `flutter-apply-architecture-best-practices` | REJECTED for Phase 1.5 (restructure skill, not a UI skill) |

---

## Selected skills

### 1. `mobile-design` — SELECTED (governing constraints)

- **Source path:** `~/workspace/custom-skills/mobile-design/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (MFRI feasibility index,
  mandatory-checkpoint rules, AI anti-pattern tables, platform
  unification/divergence matrix, Fitts' Law / thumb-zone rules, Flutter
  performance pattern, release checklist). Its referenced sub-files
  (`mobile-design-thinking.md`, `touch-psychology.md`, etc.) were **not**
  read — they are named as required by the skill but were not in scope for
  this audit; do not claim them as read.
- **Why selected:** Carried from Phase 1. It is the constraint layer every
  premium choice must pass: touch-first, battery-conscious,
  platform-respectful, offline-capable. Phase 1.5 adds bigger type, richer
  surfaces and motion — exactly the changes that most easily break touch
  targets and low-end performance.
- **How it will be applied:**
  - 48dp minimum touch target stays absolute (`AppTokens.minTouchTarget`);
    no premium treatment may shrink a target below it.
  - Primary CTAs stay in the thumb zone; destructive actions stay pushed
    away (delete-task / sign-out confirmations keep their current placement).
  - `ListView.builder` for all long lists (schedule, tasks, notifications,
    attendance); never `ScrollView` + `Column` for unbounded lists.
  - `const` constructors wherever possible; targeted rebuilds only
    (`ref.watch(provider.select(...))`).
  - Every new screen gets an MFRI-style gut check (platform clarity,
    interaction complexity, performance risk, offline dependence,
    accessibility risk) before implementation; MFRI < 3 means simplify.
  - Release checklist re-run at the phase gate: targets ≥ 48dp, offline
    handled, lists optimised, accessibility labels present.
- **Screens / components influenced:** All 14 screens; `NavigationBar`
  (thumb-zone placement), `AppCard`/`StatCard` tap targets, task and
  schedule lists, confirmation dialogs.

### 2. `material-design` — SELECTED (M3 baseline, applied selectively)

- **Source path:** `~/workspace/custom-skills/material-design/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (core principles, visual DNA,
  Flutter/SwiftUI/RN/Compose implementation sections, do's and don'ts).
- **Why selected:** Carried from Phase 1. Student OS is a Material 3 app;
  this skill is the baseline the premium work builds on, not replaces.
- **How it will be applied — and where the project deliberately diverges:**
  - Keep: `useMaterial3: true`, explicit `ColorScheme` (already in
    `app_theme.dart` — do **not** switch to the skill's `colorSchemeSeed`
    example; explicit schemes keep light/dark independently controllable),
    M3 type scale via `Theme.of(context).textTheme`, 8dp grid, standard
    easing `cubic-bezier(0.4, 0, 0.2, 1)`, 280ms transitions.
  - **Divergence (project rule wins):** the skill's Flutter example uses
    `Card(elevation: 2)` and shadow-based hierarchy. `DESIGN_SYSTEM.md`
    mandates flat elevation-0 cards with a hairline `outlineVariant`
    border. Do **not** reintroduce elevation shadows in Phase 1.5 —
    premium comes from type, colour roles, shape and motion, not shadows.
  - **Divergence:** the skill's radii guidance (4–16px) is superseded for
    hero/pill elements by `m3-expressive` (see §3); the base 12/16/20/28
    tokens stay.
- **Screens / components influenced:** `app_theme.dart` (all component
  themes), `AppCard`, `StatCard`, `SectionHeader`, buttons, inputs, chips,
  `SnackBar`, `NavigationBar`.

### 3. `m3-expressive` — SELECTED (the premium upgrade path)

- **Source path:** `~/workspace/custom-skills/m3-expressive/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (quick-reference table,
  seven expressive tactics, source contract, common-mistakes table). Its
  `references/` folder (`tokens.md`, `component-tokens.md`,
  `components/*.md`, `motion.md`, etc.) **does not exist in the local
  install** — the folder was checked and is absent. No exact token value
  beyond what the `SKILL.md` itself states was verified.
- **Why selected:** This is the skill that defines what "premium" means in
  Phase 1.5: expressive is a usability mechanism (research finding: key UI
  elements spotted up to 4× faster), not decoration. Every expressive
  choice must answer "does this guide attention to what matters on this
  screen?" — that question is the phase's design test.
- **How it will be applied:**
  - **Motion scheme:** Expressive for hero moments and key interactions;
    Standard for utilitarian screens (tasks list, attendance marking).
  - **Shape:** adopt the 10-step corner scale (0/4/8/12/16/20/28/32/48/full)
    as an extension of the existing tokens — add 32 and 48 (and `full`)
    only where a hero or pill element justifies them. Nested radii rule:
    `inner = outer − padding`; never reuse a parent's radius on its child.
    No large/full corners on information-dense cards (they clip content).
  - **Typography:** emphasized type (`md.sys.typescale.emphasized.*` —
    same size, heavier weight) for headlines, selection states, badges and
    primary-button labels only. Baseline and emphasized are used together;
    emphasized never becomes the whole scale.
  - **Colour roles:** primary = most important action only; secondary =
    no immediate attention; tertiary = small elements needing special
    emphasis. Region colours stay constant: body = `surface`, navigation =
    `surface container`, at every breakpoint. Use `outline variant` on
    dividers and multi-element components (cards); `outline` only where a
    target boundary needs 3:1 against surface. Never put `container` roles
    on text/icons — containers are fills only, use the paired `on *` role.
  - **Hero moments: one or two per product, maximum.** Candidates:
    role-picker/onboarding hero and the student-dashboard header. No hero
    treatment on any other screen.
  - **Source-contract rule (mandatory):** every number, token name and
    component name in a Phase 1.5 spec must come from M3's published
    values. Where a value is genuinely not in M3, write it as two labelled
    parts — "**From M3:** …" / "**My design decision (not in M3):** …".
    M3 publishes no stagger values, no per-component choreography timings
    and no reduce-motion scheme-swap rule — those are always our design
    decisions and must be labelled as such.
- **Verification conditions (do not skip):**
  1. Before speccing any component, look up its exact dp values — the
     local `references/` folder is missing, so verify against
     m3.material.io (or Flutter's M3 Expressive docs) and record the
     source in the spec.
  2. Verify what Flutter 3.35.7 actually supports: the skill warns
     availability is uneven across platforms and Compose M3 Expressive
     APIs were still experimental. Do not spec expressive springs until
     the Flutter implementation path is confirmed; the safe fallback is
     standard M3 motion tokens (280ms, emphasized easing).
  3. Abstract/decorative shapes are for decorative and image elements
     only — never on text-heavy containers.
- **Screens / components influenced:** onboarding + role picker (hero
  moment), student dashboard header (hero moment), `AppCard` radii,
  `StatCard` emphasis, primary buttons / extended FAB (if added),
  `NavigationBar` indicator, `tokens.dart` (new radius steps).

### 4. `flutter-dev` — SELECTED (implementation discipline)

- **Source path:** `~/workspace/custom-skills/flutter-dev/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (widget-patterns table,
  performance patterns, core principles, checklists). Its `references/`
  sub-files were not read individually.
- **Why selected:** Carried from Phase 1. The premium UI must not cost
  the performance and architecture discipline Phase 1 established.
- **How it will be applied:**
  - `const` constructors on all static widgets; extract reusable premium
    widgets (e.g. hero header, emphasized stat) to separate files.
  - Riverpod: immutable state, `NotifierProvider`, `select()` for granular
    rebuilds — motion state (e.g. expanded/collapsed header) must not
    rebuild whole screens.
  - GoRouter: no navigation changes in Phase 1.5 beyond any new
    hero-transition routes; typed routes and redirect guards untouched.
  - 8pt spacing increments; responsive breakpoints mobile <650 / tablet
    650–1100 (project uses 600dp — see §10; do not silently change it).
  - Performance bar: <16ms frame time, profile-mode check
    (`flutter run --profile`) after motion lands; `RepaintBoundary`
    around complex animated widgets.
- **Screens / components influenced:** All screens; new shared widgets in
  `lib/shared/widgets/`; theme-adjacent providers.

### 5. `flutter-animations` — SELECTED (motion implementation vehicle)

- **Source path:** `~/workspace/custom-skills/flutter-animations/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (decision tree, implicit
  widgets, explicit controller patterns, Hero, staggered, physics,
  best-practice lists). Its `references/` and `assets/templates/` were
  not read.
- **Why selected:** New in Phase 1.5. Phase 1 explicitly deferred
  animation/motion skills ("not needed — Phase 1 uses only M3 defaults").
  Phase 1.5 is the phase that needs them, and this is the only candidate
  skill written for Flutter's actual animation APIs.
- **How it will be applied:**
  - **Implicit first:** `AnimatedContainer` / `AnimatedOpacity` /
    `AnimatedSwitcher` / `TweenAnimationBuilder` for state-driven change
    (theme switch, expanded cards, loading → content, attendance
    present/absent toggle). No controller unless control is genuinely
    needed.
  - **Explicit only where required:** single `AnimationController` +
    `Interval`s for staggered dashboard entrances; always `dispose()` the
    controller; prefer `AnimatedBuilder`/`AnimatedWidget` over `setState`
    in listeners.
  - **Hero:** shared-element transitions for dashboard card → detail
    (e.g. task card → task detail, schedule item → detail) with unique,
    stable tags and similar widget trees on both routes. Wrap images in
    `Material(color: transparent)` where a hero wraps an image.
  - **Staggered entrances:** dashboard cards only, micro-cascade
    20–40ms per item, total budget < 500ms (see §8). No stagger on lists
    the user scrolls through repeatedly (tasks, schedule, notifications)
    — entrance animation on every rebuild is noise.
  - **Duration/curve defaults:** implicit widgets at 200–300ms,
    `Curves.easeInOut` (or the M3 emphasized curve where the spec says
    so); never linear for spatial movement.
  - **Reduced motion (gap to close):** no `disableAnimations` handling
    exists in `lib/` today. Gate non-essential motion on
    `MediaQuery.of(context).disableAnimations`; keep opacity/state
    changes, drop large movement.
- **Screens / components influenced:** all four role dashboards (staggered
  entrance, hero cards), `LoadingSkeleton` → content cross-fade
  (`AnimatedSwitcher`), `AppCard` press/expand, onboarding transitions,
  settings theme switch, attendance marking feedback.

### 6. `flutter-add-widget-test` — SELECTED (testing)

- **Source path:** `~/workspace/custom-skills/flutter-add-widget-test/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (setup, `WidgetTester` /
  `Finder` / `Matcher` core components, 9-step workflow, interaction and
  state-management rules, worked TodoList example).
- **Why selected:** Carried from Phase 1. Premium UI is the easiest place
  to silently break layouts; the 43-test suite is the guardrail.
- **How it will be applied:**
  - Every new or restyled widget gets a widget test following the skill's
    workflow: `testWidgets` → `pumpWidget` (wrapped in `MaterialApp` +
    `AppTheme` + providers as in `test/test_helpers.dart`) → finders →
    `expect` → interact → `pump`/`pumpAndSettle` → `expect`.
  - Animation tests use `pumpAndSettle()`; never assert mid-animation
    state with a bare `pump()` unless the test is specifically about an
    intermediate frame.
  - `scrollUntilVisible` for items in long lists (tasks, schedule).
  - Keep the Phase 1 rule: every new screen tested at 360×640 (smallest
    supported width) and 411×914; add a large-width check (>600dp) for
    any screen whose premium layout changes above the breakpoint.
  - Golden tests (`matchesGoldenFile`) are **not** adopted on this skill's
    say-so alone — they need a golden-management decision (font rendering
    on CI vs local) first; record as open, don't silently add.
- **Screens / components influenced:** All changed screens; new shared
  widgets; theme switching (settings screen); hero-transition routes.

### 7. `micro-interaction` — SELECTED, principles only

- **Source path:** `~/workspace/custom-skills/micro-interaction/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (principles, Framer Motion
  recipes, pure-CSS path, state-not-decoration, deliver/verify loop,
  quick-reference table). Its `references/` recipe files and `scripts/`
  were not read.
- **Why selected — with a hard boundary:** its *principles* are
  platform-agnostic and directly usable; its *code* is Framer Motion
  (`motion/react`) and CSS and must **not** be copied into a Flutter app.
  The value is the numbers and the rules, translated into Flutter by §5.
- **How it will be applied (translated to Flutter):**
  - Micro-interactions live in **100–250ms**; anything over ~400ms feels
    laggy for a tap response.
  - Animate `transform` and `opacity` only (GPU-composited); never animate
    width/height/top/left — use scale or layout animation instead.
  - Instant press feedback: Flutter's `InkWell` ripple is the native
    equivalent of `whileTap scale 0.96` — do not build custom scale-on-tap
    wrappers that fight the M3 state layer; where a scale press is
    specced, use `AnimatedScale` at ~150ms and keep the ripple.
  - Asymmetric timing: enter slightly slower (ease-out), exit faster
    (ease-in). Applies to `SnackBar`, dialogs, bottom sheets and the
    `OfflineBanner`/`DemoBanner` show/hide.
  - Loading → success → error as one continuous motion (keep the element
    mounted, animate between states) — applies to attendance marking and
    task completion feedback.
  - Reduced motion: gate non-essential motion (see §5); keep opacity
    changes, drop large movement.
  - Its standalone-HTML deliver/verify loop (`?state=` freeze, screenshot
    states) does **not** apply to Flutter — the Flutter equivalent is
    widget tests + profile-mode device checks (see §6).
- **Screens / components influenced:** `AppCard` press feedback,
  `SnackBar` enter/exit, dialogs (delete-task / sign-out confirmations),
  attendance toggle, task checkboxes, `LoadingSkeleton` → success/error
  transitions, theme switch.

### 8. `motion-design` — SELECTED (motion strategy)

- **Source path:** `~/workspace/custom-skills/motion-design/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (8-step checklist, three
  pillars, motion-personality archetypes, property selection, duration
  table, easing selection, patterns, choreography, emotion-to-motion map,
  weight classification, quality rules, troubleshooting). Its
  `director/` and `reference/` sub-files were not read.
- **Why selected:** It supplies what `flutter-animations` does not: the
  *strategy* — which personality, which durations, how elements are
  choreographed, and when motion is wrong. Without it, Phase 1.5 motion
  would be a grab-bag of durations.
- **How it will be applied:**
  - **Motion personality: Premium** (350–600ms, `cubic-bezier(0.4,0,0.2,1)`,
    0% overshoot, elegant/minimal) for hero moments and page transitions;
    **Corporate** (200–400ms, `cubic-bezier(0.2,0,0,1)`, 0–3% overshoot)
    for everyday UI. One archetype per surface, applied consistently —
    never Playful/ Energetic bounce in this app (it is a school admin
    tool, not a game).
  - **Brand motion identity (define once, in `DESIGN_SYSTEM.md`):**
    signature easing, a 3-duration palette (quick / standard / slow),
    one consistent entrance pattern.
  - **Duration palette (reconciled across skills — see Conflicts):**
    micro-feedback 100–150ms; button press/toggle 120–180ms; icon
    transition 150–250ms; card enter/exit 200–350ms; modal/dialog
    300–400ms; page transition 400–600ms; dramatic reveal 600–1200ms
    (hero only). Entrances 30–50% longer than exits. Distance scales
    duration (100px = base, 200px = 1.3×, 400px = 1.6×).
  - **Choreography:** hero enters first/most prominently; spatial
    consistency (all elements enter from the same direction); 1/3 rules —
    no motion travels > 1/3 of the screen without a keyframe change, and
    with 3+ elements no more than 1/3 in active motion simultaneously.
    Stagger budgets: micro cascade 20–40ms (<200ms total), standard
    50–100ms (<400ms), dramatic 100–200ms (<600ms); **total stagger
    always < 500ms**.
  - **Quality rules (non-negotiable):** never linear for spatial
    movement (linear only for spinners/progress); never opacity-only for
    important state changes — combine with position or scale; always
    three motion layers (primary + secondary + ambient) on hero moments;
    minimum properties needed (one = direct, two = polished, three+ =
    potentially overwhelming).
  - **Weight classification:** heavy = modals/overlays 300–500ms, 0%
    overshoot; medium = cards/panels 200–350ms; light = tooltips/badges/
    icons 80–200ms.
- **Screens / components influenced:** onboarding hero, dashboard headers,
  dialogs and bottom sheets, `AppCard` entrances, `SnackBar`, attendance
  success state, theme transition.

### 9. `accessibility-compliance-accessibility-audit` — SELECTED (audit method, adapted to Flutter)

- **Source path:**
  `~/workspace/custom-skills/accessibility-compliance-accessibility-audit/SKILL.md`
  and `resources/implementation-playbook.md` (both read in full).
- **Documentation inspected:** Full `SKILL.md` (scope, instructions) and
  the full playbook (axe-core automation, contrast validation, keyboard
  navigation, screen-reader testing, manual checklist, remediation
  examples, CI integration, reporting).
- **Why selected:** Phase 1.5's bigger type, richer colour roles and new
  motion create new accessibility risk. This skill supplies the audit
  method and the WCAG targets — but its tooling is web (axe-core,
  Puppeteer, jest-axe) and does **not** run against a Flutter app. Apply
  the method, not the tooling.
- **How it will be applied (Flutter adaptation):**
  - **Target: WCAG 2.2 AA** — contrast 4.5:1 normal text, 3:1 large text
    (m3-expressive confirms the same ratios; M3 colour roles are designed
    to guarantee 3:1 pairs). Re-verify contrast for **both** themes for
    every new colour role — including the dark theme's violet primary
    `#7C7CF4` on dark surfaces and the new tertiary usage.
  - **Contrast check is a gate, not a vibe:** compute ratios for every
    new text/background pair before merging; colour is never the sole
    means of conveying information (attendance present/absent needs an
    icon/label as well as colour; error states need text, not just red).
  - **Semantics (current gap):** a grep of `lib/` found **no**
    `Semantics`/`semanticLabel` usage. Add `Semantics` labels (or
    `tooltip`/`semanticLabel` on icon buttons) to every icon-only control
    introduced or restyled in Phase 1.5, and keep the Phase 1 `tooltip`
    rule for existing ones. Verify with TalkBack on a real device and
    with `flutter test` semantics assertions where practical.
  - **Manual checklist (from the playbook, adapted):** all interactive
    elements reachable/activatable; focus indicator always visible;
    logical focus order; headings form a logical outline per screen;
    form fields labelled; error messages announced (via `Semantics`
    live regions / `SnackBar` semantics); text resizes to 200% without
    loss; content reflows at 320px width; animations can be paused or
    disabled (see §5 reduced-motion gap).
  - **Severity mapping:** map findings to WCAG criteria + severity +
    user impact; critical/serious (contrast failures, missing labels on
    primary actions, motion with no reduced-motion path) block the phase
    gate; moderate/minor are logged and scheduled.
  - **No web-tooling claims:** do not report axe/pa11y scores for this
    app — there is no web build to scan. The audit evidence is contrast
    computations, semantics assertions, manual TalkBack/keyboard checks,
    and widget tests.
- **Screens / components influenced:** All screens; attendance marking
  (colour + icon + label), task checkboxes, icon-only buttons
  (notifications, settings), dialogs, `ErrorState`/`EmptyState`,
  `DemoBanner`/`OfflineBanner`, theme switching (contrast in both themes).

### 10. `flutter-build-responsive-layout` — SELECTED (carried from Phase 1)

- **Source path:**
  `~/workspace/custom-skills/flutter-build-responsive-layout/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (space-measurement
  guidelines, constraints rules, device/orientation behaviours, both
  workflows, worked examples).
- **Why selected:** Carried from Phase 1. Premium layouts (hero headers,
  larger cards, multi-column dashboard grids) are the most likely to break
  at the edges of the width range.
- **How it will be applied:**
  - Layout decisions from `LayoutBuilder` + `constraints.maxWidth` only —
    never from device type or orientation. Keep the project breakpoint at
    **600dp** (`AppTokens.compactMaxWidth`); the skill's example uses 600
    as well, so no conflict. Do not adopt the skill's 800px example
    max-width — the project cap stays **720dp**
    (`AppTokens.contentMaxWidth`), centred.
  - Large-screen dashboard treatment: `GridView.builder` with
    `SliverGridDelegateWithMaxCrossAxisExtent` for stat cards above 600dp
    instead of stretching single-column cards.
  - Never lock orientation; support both portrait and landscape (foldables
    letterbox otherwise). Keyboard/mouse/trackpad input stays supported.
  - `Expanded`/`Flexible` for space distribution; `ConstrainedBox` for
    forms and text blocks.
- **Screens / components influenced:** `ResponsiveBody`, all four role
  dashboards (grid above 600dp), schedule/tasks lists, onboarding,
  settings forms.

### 11. `flutter-fix-layout-issues` — SELECTED (supporting)

- **Source path:**
  `~/workspace/custom-skills/flutter-fix-layout-issues/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (constraint-violation
  diagnostics, resolution workflow, worked examples).
- **Why selected:** Supporting skill, not a design driver. Phase 1.5's
  larger type, hero headers and grid layouts will create overflow errors;
  this is the diagnostic checklist for fixing them instead of guessing.
- **How it will be applied:**
  - On any `RenderFlex overflowed`, unbounded-height, unbounded-width or
    `ParentDataWidget` error: identify the primary error (ignore cascading
    "RenderBox was not laid out"), apply the skill's conditional fix
    (`Expanded` for scrollables in `Column` / `TextField` in `Row`;
    `Expanded`/`Flexible` for overflowing children; move `ParentData`
    widgets to be direct children of their required parent), hot-reload,
    re-verify at 360×640.
  - Treat overflow at 360×640 as a phase-gate failure, not a polish item.
- **Screens / components influenced:** Any screen touched in Phase 1.5;
  in practice the dashboards (hero + grid), schedule (long text rows) and
  onboarding (large type).

---

## Rejected skills

### `interaction-design` — REJECTED (redundant overlap, web/React code)

- **Source path:** `~/workspace/custom-skills/interaction-design/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (principles, timing table,
  easing values, Framer Motion / React patterns, CSS keyframes, a11y notes).
- **Why rejected:** Everything usable in it is already covered better by a
  selected skill: its timing table (100–150ms micro, 200–300ms small,
  300–500ms medium) agrees with `motion-design`'s fuller duration table;
  its loading-state/skeleton guidance duplicates the existing
  `LoadingSkeleton` widget; its press/ripple patterns duplicate M3's native
  `InkWell`; its reduced-motion guard duplicates `micro-interaction` §7
  and `motion-design`. Its code is React/Framer Motion/CSS — nothing in it
  is Flutter. Adding it as a fourth motion voice would create conflicting
  numbers with no new guidance. Revisit only if a genuinely new pattern
  (e.g. drag-and-drop reordering, swipe-to-dismiss) is specced — those
  sections exist here but are not in Phase 1.5 scope.

### `mobile-android-design` — REJECTED as an implementation skill (Jetpack Compose, not Flutter)

- **Source path:** `~/workspace/custom-skills/mobile-android-design/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (when-to-use, Compose card
  example, best practices, common issues). Its `references/details.md`
  was not read.
- **Why rejected:** This is a Jetpack Compose skill — `MaterialTheme`,
  `LazyColumn`, `@Preview`, `rememberSaveable`. Student OS is Flutter;
  none of its code transfers. Its *design* guidance (M3 theming via
  colour scheme, 48dp targets, content descriptions, adaptive layouts,
  state hoisting) is already covered by `material-design`,
  `m3-expressive`, `mobile-design` and `flutter-dev`. Keep as
  **consult-only** for Android-native behaviour questions (system back,
  predictive back, edge-to-edge) — do not cite it as an applied skill.
- **One explicit non-adoption recorded:** it recommends dynamic colour on
  Android 12+. Phase 1.5 does **not** adopt dynamic colour — the explicit
  light/dark schemes in `app_theme.dart` are a deliberate brand decision
  (midnight navy / indigo identity) and stay.

### `flutter-apply-architecture-best-practices` — REJECTED for Phase 1.5 (restructure skill, not a UI skill)

- **Source path:**
  `~/workspace/custom-skills/flutter-apply-architecture-best-practices/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (architectural layers,
  project structure, 8-step feature workflow, service/repository and
  ViewModel/View examples).
- **Why rejected:** It prescribes MVVM + `ChangeNotifier` ViewModels and a
  Repository/Service/Use-Case data layer with a `lib/data`, `lib/domain`,
  `lib/ui` structure. Student OS is built on Riverpod + GoRouter with a
  feature-based structure, and Phase 1.5 is a UI/UX transformation — no
  new data layer, no backend, no restructure. Adopting it would mean
  rewriting working state management for zero UI benefit and would
  conflict with `flutter-dev`'s Riverpod guidance. Its one transferable
  idea — "views stay lean, logic lives outside the widget" — is already
  the project's Riverpod practice. Revisit at Phase 2 (backend/data layer)
  if a layered architecture is wanted then; do not apply its structure now.

---

## Not selected (other candidates considered)

- **iOS / Cupertino / Human Interface Guidelines skills:** Android-only
  app. iOS typography (SF Pro), navigation (edge swipe) and 44pt targets
  do not apply; Android uses Roboto, system back, 48dp. Not read — out of
  scope by platform, not by merit.
- **Web-only design skills (CSS/Framer Motion implementations):** the
  *principles* of `micro-interaction` were taken, but no web-implementation
  skill is applied to a Flutter codebase. Same reasoning as the
  `interaction-design` rejection.
- **Backend / API / database skills (FastAPI, PostgreSQL, Drift/SQLite):**
  deferred to Phases 2–3 — no backend exists yet; same as the Phase 1
  audit. Listing them here would be false.
- **AI/LLM skills:** deferred to Phase 8 — the assistant is a canned local
  placeholder. Same as the Phase 1 audit.

---

## Conflicts found between selected skills (and how Phase 1.5 resolves them)

| # | Conflict | Resolution (project rule) |
|---|---|---|
| C1 | `material-design` shows `Card(elevation: 2)` + shadows; `DESIGN_SYSTEM.md` mandates flat elevation-0 cards with hairline borders | Project rule wins: no elevation shadows. Premium via type, colour roles, shape, motion. |
| C2 | `material-design` radii 4–16px vs `m3-expressive` 10-step scale incl. 32/48/full | Base tokens (12/16/20/28) stay; 32/48/full added only for hero/pill elements. |
| C3 | `material-design` Flutter example uses `colorSchemeSeed`; project uses explicit `ColorScheme`s | Explicit schemes stay — light/dark independently controllable. |
| C4 | Duration numbers differ: `material-design` 280ms; `micro-interaction` 100–250ms; `motion-design` table; `interaction-design` table | Single reconciled palette in §8 (quick 100–150ms / standard 200–350ms / slow 400–600ms; modal 300–400ms; entrances 30–50% longer than exits). Specs cite the palette, not the source skill. |
| C5 | `mobile-android-design` recommends dynamic colour; project uses fixed brand schemes | Not adopted (see rejection above). |
| C6 | `flutter-dev` breakpoints mobile <650 vs project 600dp | Project 600dp stays (`AppTokens.compactMaxWidth`); do not change mid-phase. |
| C7 | `m3-expressive` springs vs Flutter 3.35.7 support | Verify before speccing; fallback is standard M3 motion tokens. |
| C8 | `accessibility-compliance-accessibility-audit` tooling is web (axe-core); app is Flutter | Method adopted, tooling not. Evidence = contrast computations + semantics assertions + manual TalkBack checks + widget tests. No axe scores claimed. |

## Gaps in the current code this audit found (to close in Phase 1.5)

1. **No `Semantics`/`semanticLabel` usage anywhere in `lib/`** — every
   icon-only control restyled in Phase 1.5 needs one (§9).
2. **No reduced-motion handling** — no `disableAnimations` check in
   `lib/`; add the gate before shipping new motion (§5, §7).
3. **No Hero transitions yet** — first use needs the §5 rules (unique
   stable tags, similar trees) from day one.
4. **`m3-expressive` local `references/` folder is missing** — exact
   component dp values must be verified externally before speccing (§3).
5. **Golden-test policy undecided** — `matchesGoldenFile` not adopted
   without a CI-vs-local font-rendering decision (§6).

## Rules for Phase 1.5 (carried from Phase 1, extended)

1. Read the `SKILL.md` before applying a skill; record it here the same day.
2. Never claim a skill was used unless its guidance visibly shaped code,
   tests or docs.
3. Re-audit at each phase gate; drop skills that stop fitting.
4. A new token goes in `tokens.dart` before a new value appears anywhere;
   new colours need a light AND dark value.
5. Every number in a Phase 1.5 spec is either from M3 (with source) or
   labelled as our design decision — never a plausible-sounding invention.
6. No skill's example code is copied across platforms (no Framer Motion /
   CSS / Compose code in Flutter; no web audit tooling claimed for a
   Flutter app).
