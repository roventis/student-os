# Skill Audit — Student OS

Only skills whose `SKILL.md` was actually read are listed as used.
No skill is claimed as installed or applied unless it was inspected.

## Skills read and applied (Phase 0–1)

| Skill | File read | What it contributed |
|---|---|---|
| `flutter-dev` | `~/workspace/custom-skills/flutter-dev/SKILL.md` | Riverpod (`NotifierProvider`, immutable state) + GoRouter patterns, `const` constructors, `ListView.builder`, 8pt spacing, breakpoints (<650 mobile), widget/unit/integration testing checklist |
| `mobile-design` | `~/workspace/custom-skills/mobile-design/SKILL.md` | Touch-first rules: 48dp minimum targets, `ListView.builder` (never ScrollView for long lists), tokens in secure storage (not plain prefs), offline-capable design, platform-respectful Android patterns (Roboto, system back) |
| `material-design` | `~/workspace/custom-skills/material-design/SKILL.md` | Material 3 in Flutter: `useMaterial3: true`, explicit `ColorScheme`, M3 type scale (display/headline/title/body/label), 8dp grid, 12–16dp radii, 280ms easing |
| `flutter-add-widget-test` | `~/workspace/custom-skills/flutter-add-widget-test/SKILL.md` | Widget-test workflow: `testWidgets` → `pumpWidget` → finders → `tap`/`enterText` → `pump`/`pumpAndSettle` → `expect`; `scrollUntilVisible` for long lists |
| `flutter-build-responsive-layout` | `~/workspace/custom-skills/flutter-build-responsive-layout/SKILL.md` | `LayoutBuilder` + `constraints.maxWidth` breakpoints, `ConstrainedBox(maxWidth: 720)` centred content, `Expanded`/`Flexible` distribution, never lock orientation, lazy lists |

## Skills consulted for environment precedent (read-only)

| Source | What was read | Use |
|---|---|---|
| `~/workspace/roventis-retail/apps/retail_app/pubspec.yaml` | Dependency versions + Gradle config | Confirmed `flutter_riverpod ^2.6.1`, `go_router ^14.8.1`, `intl ^0.20.0`, `flutter_lints ^5.0.0` resolve on Flutter 3.35.7 / Dart ^3.9.0; Android Gradle shape. **No retail source code was copied.** |

## Skills considered but NOT used in Phase 1

- Backend/API skills (FastAPI, PostgreSQL, Drift/SQLite): deferred to
  Phases 2–3/11 — no backend exists yet; listing them as "used" would be
  false.
- AI/LLM skills: deferred to Phase 8 — the assistant is a canned local
  placeholder in Phase 1.
- Animation/motion skills: not needed — Phase 1 uses only M3 defaults
  (page transitions, 200–300ms indicator animation); no custom motion
  system was built.

## Rules for future phases

1. Read the `SKILL.md` before applying a skill; record it here the same day.
2. Never claim a skill was used unless its guidance visibly shaped code,
   tests or docs.
3. Re-audit at each phase gate; drop skills that stop fitting.
