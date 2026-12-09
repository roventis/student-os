# TESTING.md — Student OS

How the test suite works, what it covers, and the rules for changing it.

## Running the suite

From `~/workspace/student-os` (Flutter at `~/flutter/bin/flutter`):

```bash
flutter pub get
dart format --set-exit-if-changed lib test   # must exit 0 (enforced by CI)
flutter analyze                              # must report: No issues found
flutter test                                 # full suite, ~2 minutes
```

CI (`.github/workflows/android-debug-apk.yml`) runs exactly these steps
plus the debug APK build on every push to `master`. The debug APK cannot
be built on the dev VM (JVM loopback TCP is broken there — see
`docs/phases/phase-1-report.md` §9); GitHub Actions is the build host.

## Suite layout (Phase 1.7, 2026-12-09)

**214 tests — 213 passed, 1 skipped, 0 failed.** `flutter analyze` clean.

| File | Tests | What it covers |
|---|---|---|
| `test/academic_calc_test.dart` | 9 | Pure academic calculations (unit) |
| `test/theme_demo_data_test.dart` | 10 | Theme tokens, demo-data invariants |
| `test/app_test.dart` | 24 | Phase 1 widget tests: navigation, dashboards, schedule, tasks, attendance, notifications, settings |
| `test/phase15_test.dart` | 36 | Phase 1.5 widget tests: themes, all 7 roles, responsive sizes, text scaling, dialogs/sheets, semantics, loading/error/empty states |
| `test/phase15_goldens_test.dart` | 5 | Golden renders: student light/dark, faculty light, onboarding, role picker |
| `test/phase15_screenshots_test.dart` | 11 | Screenshot captures: all dashboards + screens at 360×800 |
| `test/glass_test.dart` | 25 | Glass components: variants, blur contract, reduced mode, persistence |
| `test/glass_contrast_test.dart` | 7 | WCAG 2.2 AA contrast, computed numerically |
| `test/phase16_test.dart` | 58 | Phase 1.6 widget tests: glass dashboards, motion, settings, accessibility |
| `test/phase16_goldens_test.dart` | 7 | Glass component goldens |
| `test/phase16_screenshots_test.dart` | 22 | Glass screenshot captures incl. dark variants |

## Golden policy

- Goldens live in `test/goldens/` (360×800 logical, DPR 3.0).
- **Never regenerate a golden to hide a regression.** If a golden fails,
  fix the UI or the test — not the golden.
- Generate a new golden only for a new or intentionally changed capture,
  with `--update-goldens` scoped to that test
  (`--plain-name "<test name>"`), and say why in the commit message.
- Golden renders are captures of the real widgets in the test
  rasterizer, **not device screenshots**. Icons render as placeholder
  boxes and some button labels as solid blocks in the test font; both
  render normally on a device.

## Roboto fixtures — how they actually work

`test/fixtures/` holds `Roboto-Regular/Medium/Bold.ttf` (from the Flutter
SDK, Apache 2.0 — see `Roboto_LICENSE.txt`). The helper
(`test/phase15_helpers.dart`, `pumpApp15(deviceFont: true)`) loads them
with an engine-side `FontLoader`.

Correction to an old assumption (verified in Phase 1.7): the app's text
styles **do** resolve to `fontFamily: 'Roboto'` at runtime, because
`ThemeData` merges the explicit `textTheme` over the default
`Typography.material2021` theme (whose styles are all Roboto). The
fixtures work because `FontLoader` gives the test engine the font file —
not because of the `DefaultTextStyle(fontFamily: 'Roboto')` wrapper in
`pumpApp15`, which is shadowed for in-app text. The **one exception** is
button labels: their style comes from `ButtonStyle` (raw
`AppTypography.label`, `fontFamily: null`), bypassing the theme merge, so
they still render in the wide engine test font even with fixtures loaded.
That is exactly the remaining skip below.

Synchronous file IO on purpose: async `dart:io` reads do not complete
inside a test body — the loader uses `readAsBytesSync()`/`existsSync()`.
Do not "fix" this back to async.

## Skips (1 remaining)

| Test | File | Reason |
|---|---|---|
| `phase 1.5 responsive layouts faculty dashboard renders at 320x568` | `test/phase15_test.dart` | Test-font artifact only. The engine test font advances ~1em/glyph (~2× Roboto), so the two quick-action buttons overflow by ~15px in tests. Measured in Roboto with `fontTools` the labels are 98.3px / 100.6px against a 206px button — ~82px / ~105px slack on a real device. The fixtures cannot reach button labels (see above). Un-skipping needs a `lib/` change (e.g. `Flexible`/`Expanded` in `buttons.dart`, or a `fontFamily` on the button theme) or an on-device pass at 320dp. |

**Resolved in Phase 1.7:** the institution-admin dashboard screenshot
skip was stale — Phase 1.6 replaced the overflowing `SecondaryButton`s
with `GlassQuickActionTile`s (caption + ellipsis), and the dashboard now
pumps with zero exceptions in both font modes. The skip was removed and
its golden (`test/goldens/institution_admin_dashboard_light.png`) was
generated fresh.

## Resolved baselines (the old discrepancy)

- **Phase 1.5:** 94 tests — **92 passed, 2 skipped, 0 failed.** Its
  report's §6 table summed to 91/3 because it still counted the
  parent-dashboard skip that was fixed mid-phase; the summary (92/2) was
  correct. (`phase15_screenshots_test.dart` was 10 passed / 1 skipped.)
- **Phase 1.6:** 214 tests — **212 passed, 2 skipped, 0 failed.**
- **Phase 1.7:** 214 tests — **213 passed, 1 skipped, 0 failed**
  (institution-admin skip removed; no test added, weakened, or deleted).

## What tests do NOT cover

- **On-device behaviour.** No emulator or physical device exists on the
  dev VM, so install/launch, real blur performance (frame times), scroll
  smoothness, and TalkBack have never been run here. The owner checklist
  is `docs/phases/phase-1.7/device-verification.md` — run it on a physical
  phone with the CI-built APK.
- **Backend.** There is none yet (Phase 2). All data is labelled demo
  data; the AI assistant is a canned demo placeholder.

## Rules

1. Never delete or weaken a test to make the suite pass.
2. Never skip a test without a dated in-code reason and a path to
   un-skipping it.
3. Every phase updates this file's counts when the suite changes.
4. `dart format`, `flutter analyze`, and the full suite must pass before
   any push; CI enforces the same.
