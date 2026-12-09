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

## Suite layout (Phase 1.8 wave 4, 2026-12-09)

**302 tests — 302 passed, 0 skipped, 0 failed.** `flutter analyze` clean.

| File | Tests | What it covers |
|---|---|---|
| `test/academic_calc_test.dart` | 9 | Pure academic calculations (unit) |
| `test/theme_demo_data_test.dart` | 10 | Theme tokens, demo-data invariants |
| `test/app_test.dart` | 24 | Phase 1 widget tests: navigation, dashboards, schedule, tasks, attendance, notifications, settings |
| `test/phase15_test.dart` | 35 | Phase 1.5 widget tests: themes, all 7 roles, responsive sizes, text scaling, dialogs/sheets, semantics, loading/error/empty states (glass-persistence test deleted in 1.8) |
| `test/phase15_goldens_test.dart` | 5 | Golden renders: student light/dark, faculty light, onboarding, role picker |
| `test/phase15_screenshots_test.dart` | 11 | Screenshot captures: all dashboards + screens at 360×800 |
| `test/surface_test.dart` | 27 | Surface components: variants, zero-blur contract, opaque fills, shadow scale |
| `test/surface_contrast_test.dart` | 7 | WCAG 2.2 AA contrast on opaque surfaces, computed numerically |
| `test/phase16_test.dart` | 52 | Phase 1.8 widget tests: surface dashboards, zero-blur contract, motion, settings (no glass section), accessibility |
| `test/phase16_goldens_test.dart` | 7 | Surface component goldens (`phase16_surface_*`) |
| `test/phase16_screenshots_test.dart` | 22 | Surface screenshot captures incl. dark variants |
| `test/shell_dashboards_test.dart` | 37 | Wave 3a: shell system areas, shared header, all 7 dashboards, 320/430dp, 1.3×/1.5× text, dark, reduced motion |
| `test/wave3b_test.dart` | 44 | Wave 3b: global search, dashboard personalization, advanced filters, rebuilt settings, responsive matrix |
| `test/wave4_test.dart` | 12 | Wave 4: 320dp/1.5×-text audit for settings, profile, notifications (dark), AI, schedule weekly, tasks, attendance, onboarding, role picker; 411dp student dashboard; 393dp/1.3× dark faculty dashboard; reduced-motion render |

## Integration tests (cloud emulator QA, added 2026-12-09)

A second suite lives in `integration_test/` and runs **on a device or
emulator**, not in the host test runner. It is separate from the 209
widget tests above — those counts do not include it. The tests cannot
run on the dev VM: there is no KVM there, so no local emulator exists
(`adb devices -l` is empty). They run in GitHub Actions via
`.github/workflows/android-emulator-qa.yml` (see below) or locally on
any machine with a connected device/emulator.

### How to run

```bash
# Functional suite (26 tests) — any connected device or emulator:
flutter test integration_test/app_test.dart

# Screenshot walk (11 stops) — must use flutter drive, NOT flutter test
# (see "Screenshot mechanism caveat" below):
flutter drive --driver=test_driver/integration_driver.dart \
  --target=integration_test/screenshots_test.dart
```

The driver (`test_driver/integration_driver.dart`) uses
`integrationDriver(onScreenshot: ...)` from `integration_test_driver_extended.dart` to write each
`<name>.png` into the `screenshots/` directory.

### What is covered

`integration_test/app_test.dart` (26 tests, grouped by area):

- **Onboarding** — paging through all pages, Get started.
- **Role picker** — all seven roles listed; picking a role lands on its
  dashboard.
- **Theme** — light/dark switching. (The two glass-mode tests were deleted in Phase 1.8: the glass system and its mode no longer exist.)
- **Schedule** — daily/weekly switching.
- **Tasks** — create, complete, delete a completed task, filter by status.
- **AI assistant** — greeting, sending a question, canned reply.
- **Notifications** — list renders, opening one.
- **Profile and settings** — profile renders, settings changes.
- **Attendance** — marking Present/Absent, Mark all, Save.
- **Role dashboards** — each role's dashboard renders its sections.

`integration_test/screenshots_test.dart` (12 stops): onboarding, role
picker, student dashboard dark, student dashboard light, faculty
dashboard, institution admin dashboard, attendance, schedule, tasks,
AI assistant, settings, reduced-blur mode. Shared setup lives in
`integration_test/helpers.dart`.

### Screenshot mechanism caveat — do not "fix" this back to `flutter test`

Verified against `flutter_tools` for Flutter 3.35.7: plain
`flutter test integration_test` does **not** write screenshot files.
`binding.takeScreenshot(name)` only embeds the base64 PNG in the test's
`reportData` — no `<name>.png` ever appears on disk. Per-name PNG files
require `flutter drive` with a driver using
`integrationDriver(onScreenshot: ...)` from `integration_test_driver_extended.dart` that writes
`<name>.png` itself. That is why the screenshots test is driven with
`flutter drive` in the workflow; if a future run shows no screenshot
files, check the driver path first — do not revert to `flutter test`
and expect files.

### Three separate evidence streams

Cloud emulator QA (`.github/workflows/android-emulator-qa.yml`) gives
three independent kinds of evidence — a pass in one does not imply the
others:

1. **Integration harness** — `flutter test integration_test` runs the
   28 functional tests against the app on the emulator (API 36 x86_64,
   Pixel 6 profile, SwiftShader).
2. **Exact-APK install/launch** — the workflow installs the debug APK
   it built earlier in the same job (`adb install -r`), launches
   `com.roventis.student_os/.MainActivity`, proves the process is alive
   (`pidof`), greps `logcat` for `FATAL EXCEPTION` (fails the run if
   found), captures a launch screenshot (`adb screencap`), and records
   `wm size` / `wm density` / Android version in `qa-info.txt`.
3. **Widget/golden tests** — the existing `test/` suite (302 tests) plus
   `dart format` and `flutter analyze`, run in the same job before the
   emulator step.

Artifacts uploaded per run: the debug APK, the `emulator-qa-evidence`
bundle (screenshots + `qa-info.txt`), and `logcat` (always, even on
success). First green run #48326381633 (2026-12-09); results in
`docs/phases/emulator-qa-report.md`.

### What the emulator does NOT prove

Cloud emulator QA supplements — it does **not** replace — real-phone
testing. The emulator cannot measure real-device frame times or blur
performance, and it cannot do a TalkBack pass. The owner's
physical-phone checklist
(`docs/phases/phase-1.7/device-verification.md`) is still open. See
also "What tests do NOT cover" below.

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
with `SurfaceQuickActionTile`s (caption + ellipsis), and the dashboard now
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
- **Phase 1.8 wave 2:** 209 tests — **208 passed, 1 skipped, 0 failed.**
  Glass tests deleted (25 + 7), surface tests added (27 + 7); phase16
  58 → 52 (glass variant/mode groups deleted, surface variant +
  zero-blur groups added); phase15 36 → 35 (glass-persistence test
  deleted). Integration suite 28 → 26 (two glass-mode tests deleted);
  screenshot walk 12 → 11 stops (`reduced_blur_mode` removed). All 47
  goldens regenerated against the surface system (see
  `docs/design/phase-1.8-design-system.md` §G).
- **Phase 1.8 wave 3a:** 246 tests — **246 passed, 0 skipped, 0 failed**
  (+37 shell/dashboard tests; the 1 pre-existing skip now passes).
  22 dashboard goldens regenerated.
- **Phase 1.8 wave 3b:** 290 tests — **290 passed, 0 skipped, 0 failed**
  (+44 search/personalization/filter/settings tests). 32 goldens
  regenerated. Screenshot walk back to 12 stops (search added).
- **Phase 1.8 wave 4:** 302 tests — **302 passed, 0 skipped, 0 failed**
  (+12 responsive-audit tests at 320dp/1.5×). 3 goldens regenerated
  (AI ×2, attendance ×1 — the screens wave 4 changed). Full report:
  `docs/phases/phase-1.8-ui-redesign-report.md`.

## What tests do NOT cover

- **On-device behaviour.** No emulator or physical device exists on the
  dev VM, so install/launch, real blur performance (frame times), scroll
  smoothness, and TalkBack have never been run here. Cloud emulator QA
  (see "Integration tests" above) now covers install/launch, a startup
  crash check, and the functional suite on an API 36 emulator — but it
  still does **not** measure real-device frame times or blur
  performance, and it does **not** do a TalkBack pass. The owner
  checklist is `docs/phases/phase-1.7/device-verification.md` — run it
  on a physical phone with the CI-built APK.
- **Backend.** There is none yet (Phase 2). All data is labelled demo
  data; the AI assistant is a canned demo placeholder.

## Rules

1. Never delete or weaken a test to make the suite pass.
2. Never skip a test without a dated in-code reason and a path to
   un-skipping it.
3. Every phase updates this file's counts when the suite changes.
4. `dart format`, `flutter analyze`, and the full suite must pass before
   any push; CI enforces the same.
