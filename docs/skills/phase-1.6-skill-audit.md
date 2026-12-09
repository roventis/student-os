# Skill Audit — Student OS Phase 1.6 (Complete Glassmorphic UI/UX Redesign)

Only skills whose `SKILL.md` was actually read are listed as used or
rejected. No skill is claimed as applied unless it was inspected. Five
candidate `SKILL.md` files were read in full on 2026-12-09 for this
phase (see §§1–5), plus the Phase 1.5 audit
(`docs/skills/phase-1.5-skill-audit.md`) for the carried skills (§6),
`DESIGN_SYSTEM.md`, `lib/core/theme/tokens.dart` and
`lib/core/theme/app_theme.dart`.

Project context for this phase: Flutter 3.35.7 / Dart 3.9.2,
Android-only, Flutter + Riverpod + GoRouter, Material 3, light + dark
themes, 7 roles, 94 passing tests, 15 golden renders. Phase 1.6 is the
foundation slice of the glassmorphic redesign: the skill audit, the new
glass design system, the glass component library, and the app-level
theme wiring. Individual screens and dashboards are redesigned by other
workers on top of this library — this audit covers foundation work
only. No backend, no new dependencies.

## Decisions at a glance

| Skill | Verdict |
|---|---|
| `glassmorphism` | SELECTED (the glass recipe — read in full, applied directly) |
| `design-token-contrast` | SELECTED (contrast method for the new tokens) |
| `design-system` | SELECTED — token architecture only (its slide system rejected) |
| `accessibility-wcag` | SELECTED — WCAG 2.2 targets (method only; its tooling is web) |
| `liquid-glass` | REJECTED as an implementation skill (SwiftUI/iOS 26, not Flutter) |
| `mobile-design` | CARRIED from Phase 1.5 (constraints, not re-read) |
| `material-design` | CARRIED from Phase 1.5 (M3 baseline, not re-read) |
| `m3-expressive` | CARRIED from Phase 1.5 (premium rules, not re-read) |
| `flutter-dev` | CARRIED from Phase 1.5 (implementation discipline, not re-read) |
| `flutter-animations` | CARRIED from Phase 1.5 (motion vehicle, not re-read) |
| `flutter-add-widget-test` | CARRIED from Phase 1.5 (testing, not re-read) |
| `micro-interaction` | CARRIED from Phase 1.5 (principles only, not re-read) |
| `motion-design` | CARRIED from Phase 1.5 (motion strategy, not re-read) |
| `accessibility-compliance-accessibility-audit` | CARRIED from Phase 1.5 (audit method, not re-read) |
| `flutter-build-responsive-layout` | CARRIED from Phase 1.5 (not re-read) |
| `flutter-fix-layout-issues` | CARRIED from Phase 1.5 (not re-read) |

---

## Selected skills (read in full on 2026-12-09)

### 1. `glassmorphism` — SELECTED (the glass recipe)

- **Source path:** `~/workspace/custom-skills/glassmorphism/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (core principles,
  visual DNA, web / SwiftUI / Flutter / React Native / Jetpack Compose
  implementations, do's and don'ts, limitations).
- **Why selected:** This is the skill that defines what glassmorphism
  *is*: background blur, semi-transparent panels, a subtle light
  border — and its Flutter section gives the exact construction
  (`ClipRRect` + `BackdropFilter` + translucent container + border).
  Phase 1.6 is that construction, systematised into three variants.
- **How it was applied:**
  - `GlassSurface` (`lib/shared/widgets/glass/glass_surface.dart`) is
    the skill's Flutter `GlassCard` generalised: `ClipRRect` bounds the
    blur to the surface ("without clipping, the blur applies to the
    entire screen"), `ImageFilter.blur` sigma 12/20/24 per variant,
    translucent fill, 1px light-catching border, soft shadow.
  - The skill's hard requirement — "glass only works if there is a
    vibrant background visible behind it" — became `GlassBackground`:
    a layered gradient with three ambient orbs (indigo / violet /
    cyan), painted once per route, never per card.
  - The skill's warning — "ensure there is enough contrast between
    text and the blurred background; accessibility is often a
    challenge with this style" — became the contrast gate (§2) and the
    rule that small text elements (badges) keep opaque fills.
  - The skill's Android note ("`BlurView` performance varies on
    Android. Test thoroughly.") became the performance contract:
    one scoped blur per surface, never nested, `RepaintBoundary`
    isolation, and the reduced-blur fallback.
- **Divergence (project rule wins):** the skill's Flutter example uses
  `Colors.white.withOpacity(0.15)` and blur sigma 16 for everything.
  The project uses per-variant recipes instead (primary 0.62/20,
  secondary 0.45/12, floating 0.72–0.78/24, dark fills navy-tinted,
  light fills white) because a single recipe cannot serve both a
  dashboard panel and a floating nav bar at AA contrast.
- **Components influenced:** `GlassSurface`, `GlassMaterial`,
  `GlassBackground`, `GlassScaffold`, all glass components
  (`GlassCard`/`GlassPanel`/chrome/overlays/fields/tiles).

### 2. `design-token-contrast` — SELECTED (contrast method)

- **Source path:**
  `~/workspace/custom-skills/design-token-contrast/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (overview, 3-step
  workflow, best practices, limitations). Its referenced Node checker
  (`references/contraste-checker.md`) was **not** read or run — it
  reads CSS custom properties; this project has Dart tokens, so the
  checker does not apply. The *method* was ported, not the script.
- **Why selected:** The palette changes in this phase (new primaries,
  new surfaces, translucent glass fills). The skill's core rule —
  "measure contrast on the tokens, not on screens: a problem fixed in
  a token is fixed everywhere" — is exactly what a foundation slice
  needs, and its "one value per token that passes against every
  background" rule drove the token choices.
- **How it was applied:**
  - `test/glass_contrast_test.dart` implements the skill's Step 1 in
    Dart: it pairs text tokens with background tokens in both themes
    and asserts WCAG 2.2 AA (4.5:1 normal, 3:1 large/non-text).
  - The skill's Step 2 ("text over images or gradients: check the
    worst spot"; "text with opacity needs its actual underlying
    composite") is implemented as the worst-case composite: every
    glass fill is measured as its effective colour — fill composited
    over two overlapping decorative orbs on the gradient base.
  - The skill's fix strategy ("offer options: darken the token, keep
    the color only for large text, or add a new token") was used
    twice: secondary dark text became `#A5B0CB` (darkened from
    `#94A3B8`) so it passes on glass, and primary-as-text on glass is
    restricted to large text/icons (3:1) while body text uses the
    `onSurface` roles.
  - The skill's warning ("don't report a theme as passing without
    checking dark mode too") is enforced structurally: the contrast
    test has a dark group and a light group, and both must pass.
- **Components influenced:** `AppTokens` (all new colour values),
  `GlassTokens` (fill alphas, orb alphas), `test/glass_contrast_test.dart`.

### 3. `design-system` — SELECTED, token architecture only

- **Source path:** `~/workspace/custom-skills/design-system/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (three-layer tokens,
  component spec pattern, scripts, slide system). Its `references/`
  files and `scripts/` were **not** read or run — the token
  architecture section was sufficient; the slide tooling is out of
  scope.
- **Why selected:** The three-layer structure
  (primitive → semantic → component) is the shape the glass tokens
  needed: raw hex primitives in `AppTokens`, purpose aliases in the
  `ColorScheme`, component recipes in `GlassTokens`/`GlassMaterial`.
- **How it was applied:**
  - `GlassTokens` is the primitive layer for glass (blur sigmas, fill
    alphas, border alphas, orb colours/alphas, gradient stops);
    `GlassMaterial.of(context, variant)` is the semantic layer
    (variant + brightness + mode → one resolved recipe); each glass
    widget is the component layer (it reads `GlassMaterial`, never
    raw values).
  - The skill's rule "never use raw hex in components — always
    reference tokens" is enforced by `flutter analyze` + the
    `DESIGN_SYSTEM.md` usage rules; no hex appears in any glass
    widget file.
  - The skill's "document every token's purpose" rule is followed in
    `tokens.dart` doc comments and in `DESIGN_SYSTEM.md` §1–§2.
- **Explicit non-adoption:** the skill's slide system (BM25 slide
  search, Chart.js decks, `design-tokens.css`) was not used — this
  project has no slides. Its `generate-tokens.cjs` / CSS-variable
  workflow was not used either; Dart `const` tokens are the source of
  truth here, not a JSON → CSS pipeline.
- **Components influenced:** `tokens.dart` structure (`GlassTokens`,
  `GlassVariant`), `glass_surface.dart` (`GlassMaterial`),
  `DESIGN_SYSTEM.md`.

### 4. `accessibility-wcag` — SELECTED (WCAG 2.2 targets, method only)

- **Source path:** `~/workspace/custom-skills/accessibility-wcag/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (POUR, semantic HTML,
  keyboard, focus, contrast table, ARIA, WCAG 2.2 new criteria, test
  tools, checklists). Its content is web-oriented (HTML/JSX/CSS);
  the *targets and checklist* were adapted to Flutter, the web
  tooling (axe-core, eslint-plugin-jsx-a11y, Lighthouse) was not
  used — there is no web build to scan.
- **Why selected:** Glass is the highest-contrast-risk change this
  app has made. The skill supplies the numbers (4.5:1 normal, 3:1
  large/non-text, 24×24px minimum target AA / 44×44 recommended)
  and the checklist the foundation had to pass.
- **How it was applied:**
  - Contrast targets from its §5 are the assertions in
    `test/glass_contrast_test.dart` (all pass — see DESIGN_SYSTEM.md
    §1e for the numbers).
  - Its §8 target-size rule is met by the existing 48dp minimum
    (`AppTokens.minTouchTarget`), which no glass widget shrinks.
  - Its "colour is never the sole means of conveying information"
    rule is kept: badges keep icon + text, unread keeps dot +
    semibold title, error fields keep error text + red border.
  - Its form-label rule is kept in `GlassInputField`/`GlassSearchField`
    (label/hint/error text, clear button with tooltip).
  - Focus: the skill's "never remove the focus outline" rule maps to
    Flutter's default focus indicators, which no glass widget
    overrides or hides.
- **Components influenced:** all glass components (semantics labels
  on tappable surfaces, tooltips on icon-only controls, contrast
  gate), `DESIGN_SYSTEM.md` §8.

### 5. `liquid-glass` — REJECTED as an implementation skill

- **Source path:** `~/workspace/custom-skills/liquid-glass/SKILL.md`
- **Documentation inspected:** Full `SKILL.md` (decision tree, core
  guidelines, review/implementation checklists, snippets, shape
  options, best practices).
- **Why rejected:** It is a SwiftUI skill for the iOS 26+ Liquid
  Glass API (`.glassEffect()`, `GlassEffectContainer`,
  `.buttonStyle(.glass)`). Student OS is Flutter/Android; none of its
  code transfers, and there is no Flutter equivalent of the native
  Liquid Glass API to call.
- **What was still taken (principles, not code):**
  - "Gate with `#available(iOS 26, *)` and provide non-glass
    fallback" → the `GlassMode.reduced` opaque fallback, which is the
    Flutter analogue of a platform-availability fallback.
  - "Use `GlassEffectContainer` when multiple glass elements
    coexist" → the performance contract: glass surfaces are never
    nested, and the shell paints one background, not one blur per
    card.
  - "Apply `.interactive()` only for elements that respond to
    touch/pointer" → `GlassSurface` only wraps in `InkWell` when
    `onTap` is non-null.
  - "Keep shapes consistent across related elements" → the three
    variants with fixed radii per component family.
- **Not claimed as applied:** no Liquid Glass API, morphing
  transition, or `glassEffectID` behaviour exists in this codebase.

---

## Carried skills (from the Phase 1.5 audit — read 2026-12-08, not re-read)

These were read in full for Phase 1.5 and their guidance still
governs the foundation; they were not re-read for Phase 1.6 because
nothing in them changed. Each entry states what still applies.

| Skill | What still applies in Phase 1.6 |
|---|---|
| `mobile-design` | 48dp targets absolute; thumb-zone placement; `ListView.builder` for long lists; `const` constructors; targeted rebuilds. Glass adds nothing that may shrink a target. |
| `material-design` | M3 baseline: explicit `ColorScheme`s (no seed), 8dp grid, standard easing. Deliberate divergence stands: no elevation shadows — premium comes from glass material, type, colour roles, shape and motion. |
| `m3-expressive` | Role discipline (primary = most important action only), nested-radii rule, emphasized type for headlines/badges only, hero moments capped at 1–2 per product. Source-contract rule: M3 values labelled, design decisions labelled. |
| `flutter-dev` | `const` constructors, Riverpod immutable state + `select()`, no navigation changes, `RepaintBoundary` around complex/animated widgets, 8pt spacing, 600dp breakpoint. |
| `flutter-animations` | Implicit first; explicit controllers only where needed, always disposed; reduced motion via `motionEnabled` (`MediaQuery.disableAnimations`); `pumpAndSettle()` in animation tests. |
| `flutter-add-widget-test` | Widget-test workflow (`testWidgets` → pump → finders → interact → `pumpAndSettle`); 360×640 + 411×914 sizes; device-font fixtures for width-sensitive checks. |
| `micro-interaction` | Principles only (its code is web/React): 100–250ms micro-interactions, animate transform/opacity only, asymmetric enter/exit timing, instant press feedback via ripple. |
| `motion-design` | Motion personality (Premium for hero, Corporate for everyday), reconciled duration palette, stagger budgets (<500ms total), quality rules (never linear for spatial movement; never opacity-only for important state changes). |
| `accessibility-compliance-accessibility-audit` | Audit method adapted to Flutter: contrast as a gate, semantics labels on icon-only controls, colour never the sole signal, severity mapping. Its web tooling (axe-core) does not run against Flutter. |
| `flutter-build-responsive-layout` | Layout from `LayoutBuilder` + `constraints.maxWidth` only; 600dp breakpoint; 720dp content cap centred; no locked orientation. |
| `flutter-fix-layout-issues` | Overflow diagnostic checklist; 360×640 overflow is a gate failure. Used when the shell change broke FAB hit-testing (see Conflicts C3). |

---

## Not selected (other candidates considered)

- **iOS / Cupertino / Human Interface Guidelines skills:** Android-only
  app. Out of scope by platform, not by merit; not read.
- **Web-only glass/design skills (CSS `backdrop-filter`, Framer
  Motion):** principles taken from `glassmorphism` and
  `micro-interaction`; no web-implementation skill applied to Flutter.
  Same reasoning as the `liquid-glass` rejection.
- **Backend / API / database skills (FastAPI, PostgreSQL,
  Drift/SQLite):** deferred to Phase 2 — no backend exists yet; same
  as the Phase 1 audit.
- **AI/LLM skills:** deferred to Phase 8 — the assistant is a canned
  local placeholder. Same as the Phase 1 audit.
- **`flutter-apply-architecture-best-practices`:** rejected again for
  the same reason as Phase 1.5 — it prescribes MVVM + a layered data
  structure; this phase adds no data layer and does not restructure
  state management. Revisit at Phase 2.
- **`mobile-android-design`:** rejected again as an implementation
  skill (Jetpack Compose, not Flutter). Its Android-native behaviour
  guidance stays consult-only. Dynamic colour is still not adopted —
  the explicit glass schemes are a deliberate brand decision.

---

## Conflicts found between selected skills (and how Phase 1.6 resolves them)

| # | Conflict | Resolution (project rule) |
|---|---|---|
| C1 | `glassmorphism` example uses one recipe (white 0.15, blur 16) for everything; `design-token-contrast` demands 4.5:1 on every background | Project rule wins: three per-variant recipes with different fills/blurs, verified by the contrast test against the worst-case orb background. |
| C2 | `glassmorphism` says glass needs a vibrant background; `design-token-contrast` says text over gradients/images must be checked at the worst spot | Both kept: orbs are capped at low alpha (dark 0.22–0.32, light 0.10–0.12) so the worst spot still passes AA; the contrast test measures that worst spot. |
| C3 | `flutter-dev`/`mobile-design` require tappable controls to receive hits; a full-width glass nav bar with `extendBody: true` covered nested screens' FABs and bottom input rows (found by failing tasks/AI tests) | Project rule wins: the shell keeps `extendBody: false`. Glass chrome must never intercept another screen's input. Documented in `GlassScaffold` and `DESIGN_SYSTEM.md`. |
| C4 | `liquid-glass` wants native glass APIs + morphing; Flutter has no such API | Rejected as implementation skill; its fallback/grouping/interactivity principles were translated into `GlassMode`, the no-nesting rule and conditional `InkWell`. |
| C5 | `design-system`'s workflow is JSON → CSS variables; the project uses Dart `const` tokens | Dart tokens stay the source of truth; only the three-layer architecture was adopted. |
| C6 | `accessibility-wcag` tooling is web (axe-core, Lighthouse); app is Flutter | Method adopted, tooling not. Evidence = contrast computations (`test/glass_contrast_test.dart`) + semantics assertions + widget tests. No axe scores claimed. |
| C7 | `m3-expressive` springs vs Flutter 3.35.7 support (carried) | Unchanged from Phase 1.5: verify before speccing; fallback is standard M3 motion tokens. Glass entrances use the reconciled palette, not springs. |

## Gaps in the current code this audit found (to close in Phase 1.6 or later)

1. **No glass-mode setting in the Settings screen yet** — the
   provider (`glassModeProvider`, persisted) and the scope exist, but
   no UI exposes the choice. A later worker should add a
   System/Full/Reduced control next to the theme switcher.
2. **No TalkBack check has been run** (no device on the dev VM) —
   semantics are asserted in widget tests only. Same open item as
   Phase 1.5.
3. **No profile-mode frame-time measurement** (`flutter run
   --profile`) — `BackdropFilter` cost on low-end Android is
   budgeted by construction (one scoped blur per surface, never
   nested, `RepaintBoundary` isolation), not measured. Measure on a
   real device before the phase gate closes.
4. **Golden renders are test-rasterizer captures, not device
   screenshots** — same limitation as Phase 1.5 (Roboto fixture,
   no Material Icons font in the rasterizer).

## Rules for Phase 1.6 (carried from Phase 1.5, extended)

1. Read the `SKILL.md` before applying a skill; record it here the same day.
2. Never claim a skill was used unless its guidance visibly shaped code,
   tests or docs.
3. Re-audit at each phase gate; drop skills that stop fitting.
4. A new token goes in `tokens.dart` before a new value appears anywhere;
   new colours need a light AND dark value.
5. Every number in a Phase 1.6 spec is either from M3 (with source) or
   labelled as our design decision — never a plausible-sounding invention.
6. No skill's example code is copied across platforms (no SwiftUI /
   CSS / Compose code in Flutter; no web audit tooling claimed for a
   Flutter app).
7. **New (glass):** a new glass surface uses one of the three variants
   — never a bespoke blur/alpha. A new translucent fill must pass the
   contrast test against the worst-case orb background before merging.
8. **New (glass):** glass surfaces are never nested; a glass widget
   that needs an inner panel uses opaque container colours for the
   inner element.
