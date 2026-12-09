# Android Cloud Emulator QA — Report

**Date:** 2026-12-09
**Repository:** https://github.com/roventis/student-os
**Branch:** `master`
**App version:** 0.1.0+1 (unchanged — QA infrastructure only, no `lib/` change)
**Status:** PASSED — first green run 2026-12-09 14:38 PST (run #48326381633)

This report covers the GitHub Actions cloud-emulator QA capability: the
`.github/workflows/android-emulator-qa.yml` workflow, the
`integration_test/` suite, and the exact-APK install/launch verification.
It supplements — it does **not** replace — real-phone testing, TalkBack
verification, or real-device performance measurement (see §9).

## 1. What was built

| Piece | Location |
|---|---|
| Emulator QA workflow | `.github/workflows/android-emulator-qa.yml` |
| QA shell script (run inside the emulator step) | `scripts/emulator-qa.sh` |
| Integration tests (28) | `integration_test/app_test.dart` (+ `helpers.dart`) |
| Screenshot walk (12 stops) | `integration_test/screenshots_test.dart` |
| Flutter-drive screenshot driver | `test_driver/integration_driver.dart` |
| Docs | `README.md` (§ Emulator QA), `TESTING.md` (§ Integration tests), `CHANGELOG.md`, `DEVELOPMENT_ROADMAP.md`, `docs/phases/phase-1.7/device-verification.md` |

No Phase 2 work. No backend, no auth, no login. No app-design change:
the one test fix and the two workflow fixes below touched test code and
CI only; `lib/` is byte-identical to Phase 1.7 HEAD `6cc0e76`.

## 2. Emulator configuration (green run #48326381633)

- **Runner:** `ubuntu-latest` (GitHub-hosted)
- **Action:** ReactiveCircus/android-emulator-runner v2.38.0, pinned to
  commit `a421e43855164a8197daf9d8d40fe71c6996bb0d` (latest release
  2026-07-05; latest commit 2026-08-26; not archived — maintained on a
  slow cadence, hence the SHA pin). All five third-party actions in the
  workflow are pinned to verified immutable SHAs; see the workflow header.
- **KVM:** PRESENT — `crw-rw-rw- 1 root kvm 10, 232` on the standard
  free runner (verified in the run log). Hardware acceleration worked;
  the README's "larger runners" caveat did not apply here.
- **System image:** API 36 (Android 16 "Baklava"), x86_64, target
  `default`. API 36, not the brief's preferred 35, because the app
  declares `targetSdk = compileSdk = 36` under Flutter 3.35.7 — 36 tests
  the exact declared target; 35 would test one level below it.
- **Profile:** Pixel 6 — 1080×2400, 420 dpi, `sw411dp` (from `qa-info.txt`).
  Android 16, SDK 36.
- **Graphics:** `-gpu swiftshader_indirect` (software GL — no GPU on a
  runner), animations disabled, boot timeout 600 s, job timeout 45 min.
- **Java 17 (Temurin), Flutter 3.35.7 (stable).**
- **Run duration:** 16 min 57 s (green run). The parallel
  `Android debug APK` job on the same push took 6 min 39 s, also green.

## 3. The three runs (honest history — the first two failed)

| Run | Result | Duration | What happened |
|---|---|---|---|
| #48320169908 | FAILED | 11 min 22 s | 27/28 integration tests passed. One failure: `role dashboards / institution admin quick actions are visible` — `Bad state: Too many elements` at `app_test.dart:549`. `scrollUntilVisible(find.text('Notifications'))` matched two widgets ('Notifications' also labels a bottom-nav destination). **Test bug, not an app defect.** The script's `set -e` stopped it before the screenshot walk / APK launch, so no QA evidence artifact was produced. |
| #48323431770 | FAILED | 12 min 53 s | The finder fix worked — **28/28 integration tests passed** and the 12-stop screenshot walk passed (12 real 1080×2400 PNGs uploaded). Then the script died at the `pidof` check: `/usr/bin/sh: Syntax error: end of file unexpected (expecting "fi")`. Root cause: the emulator-runner action executes its `script` **line by line, each as its own `sh -c` invocation**, so multi-line `if/fi` blocks cannot work inline. Fixed by moving the sequence to `scripts/emulator-qa.sh` and calling it with one line. The parallel `Android debug APK` job on the same push also failed — Gradle got HTTP 429 from repo.maven.apache.org (Maven Central rate-limiting the runner's shared IP). Transient infrastructure, not a code problem; it passed on the next push. |
| #48326381633 | **PASSED** | 16 min 57 s | Full green run. Everything below is from this run. |

## 4. Results — green run #48326381633

### 4a. Integration-test harness (evidence stream 1)

**28 / 28 PASSED** (`flutter test integration_test/app_test.dart` on the
emulator; `🎉 28 tests passed.` in the log):

| Group | Tests | Result |
|---|---|---|
| Onboarding | 3 pages + progress, Skip, Next-through + Get started | PASSED |
| Role picker | All 7 roles listed; one test per role with distinct dashboard heading + section | PASSED |
| Glass / theme | Full glass renders BackdropFilters; reduced-blur mode (zero blur, persists); dark / light / system switching; theme persists across a fresh pump | PASSED |
| Schedule | Daily/weekly switching | PASSED |
| Tasks | Create, complete, delete a completed task, filter by status | PASSED |
| AI assistant | Demo interface renders; canned reply answers a concept question | PASSED |
| Notifications | Announcement list loads | PASSED |
| Profile / settings | Profile identity + actions; settings all sections | PASSED |
| Attendance | Present/absent toggles, mark-all, save confirmation (`6/6 present`) | PASSED |
| Role dashboards | Institution Admin quick actions; Parent fee balance (`₹18,500`, due 15 Dec 2026) | PASSED |

### 4b. Screenshot walk (evidence stream 1b)

**12 / 12 PASSED** via `flutter drive` with the extended driver
(`test_driver/integration_driver.dart`), which writes one PNG per
screenshot name into `screenshots/`. Plain `flutter test` does **not**
write screenshot files — verified against Flutter 3.35.7's
`integration_test` package (see `TESTING.md`, "Screenshot mechanism
caveat").

### 4c. Exact-APK install / launch (evidence stream 2)

| Check | Result |
|---|---|
| `adb install -r StudentOS-0.1.0-glassmorphic-debug.apk` | PASSED |
| `adb shell am start -n com.roventis.student_os/.MainActivity` | PASSED |
| Process alive after launch (`pidof`) | PASSED |
| `logcat` startup-crash check (`FATAL EXCEPTION`) | PASSED — **0 occurrences** in the full 4.6 MB logcat |
| Launch screenshot (`screenshots/launch.png`) | PASSED — real device frame: status bar, onboarding page 1 ("Learn", Step 1 of 3, Next), Android nav bar |

### 4d. Widget / golden tests (evidence stream 3)

**214 total — 213 passed, 1 skipped, 0 failed** (unchanged baseline
from Phase 1.7; the 1 skip is the known faculty-320dp test-font
artifact). `dart format` clean, `flutter analyze`: no issues.

## 5. APK (green run)

- **File:** `StudentOS-0.1.0-glassmorphic-debug.apk`
- **Package:** `com.roventis.student_os`, versionCode 1, versionName 0.1.0
- **Launchable activity:** `com.roventis.student_os.MainActivity`
- **Size:** 151,845,412 bytes
- **SHA-256:** `66e79fa5ca54e0c37f7b57c74443b5385db0b42fdabd67dfa9ce4ba20f1b5445`
- **Verified:** `aapt2 dump badging` on the downloaded artifact; hash
  matches the downloaded copy.
- **Workflow:** https://github.com/roventis/student-os/actions/runs/48326381633
- **Artifact:** `StudentOS-0.1.0-glassmorphic-debug`, expires 2027-01-08.
  Debug build — not production-ready.

**Why the APK is ~1.5 MB bigger than the Phase 1.7 build
(150,346,765 bytes):** the Dart app itself is unchanged —
`assets/flutter_assets/kernel_blob.bin` is the identical size
(61,729,000) and `libflutter.so` is identical. The growth is entirely
in `classes10.dex` (3,940,192 → 7,644,004 bytes uncompressed): adding
the `integration_test` dev dependency registers it as an Android
plugin (verified in `.flutter-plugins-dependencies`), so its
Android-side code (`IntegrationTestPlugin` + flutter-driver support)
is now compiled into the debug APK's dex. No app-code change, no new
runtime dependency for the app itself.

## 6. Screenshots (verified real, not golden renders)

13 PNGs, all 1080×2400, in the `emulator-qa-evidence` artifact
(expires 2027-01-08; 8,399,737 bytes zipped). Local copies:
`dist/emulator-qa/screenshots/` (git-ignored).

| File | Verified |
|---|---|
| `launch.png` | Viewed — real device frame, onboarding p.1, status + nav bars |
| `onboarding.png` | Listed, 1080×2400 |
| `role_picker.png` | Listed, 1080×2400 |
| `student_dashboard_dark.png` | **Viewed** — real glassmorphic dark render, live icons (not placeholder boxes), "Good morning, Aarav", DEMO DATA banner, bottom nav |
| `student_dashboard_light.png` | Listed, 1080×2400 |
| `faculty_dashboard.png` | Listed, 1080×2400 |
| `institution_admin_dashboard.png` | Listed, 1080×2400 |
| `attendance.png` | Listed, 1080×2400 |
| `schedule.png` | Listed, 1080×2400 |
| `tasks.png` | Listed, 1080×2400 |
| `ai_assistant.png` | Listed, 1080×2400 |
| `settings.png` | Listed, 1080×2400 |
| `reduced_blur_mode.png` | **Viewed** — light theme, opaque white panels, no blur — visibly distinct from full glass |

Three screenshots were opened and inspected directly (launch,
student dark, reduced-blur); the other ten were verified by format,
resolution, and file size (458–732 KB each — full device frames, not
the test rasterizer's output). All are genuine emulator captures.

## 7. Device facts (`qa-info.txt`, green run)

- Physical size: 1080×2400; physical density: 420 dpi
- Android 16, SDK 36; `sw411dp`, portrait, fullscreen
- Focused app at capture: `com.roventis.student_os/.MainActivity`
  (the app was in the foreground when the device facts were recorded)

## 8. Defects found

- **App defects: none.** No crash, no overflow, no missing content in
  any of the 28 integration tests, the 12 screenshot stops, or the
  launch check. The two failures were a test finder bug and a
  workflow-script bug (both fixed, both documented in §3); the Maven
  429 was transient runner infrastructure.
- **Known non-blocking annotation:** the run log carries a GitHub
  deprecation notice — `actions/checkout` and `actions/upload-artifact`
  (pinned v4 SHAs) target Node.js 20 and were forced onto Node.js 24.
  Cosmetic for now; the pinned SHAs still work. Revisit when those
  actions ship Node 24 builds.

## 9. What this does NOT prove (explicit separation)

- **Real-phone verification: NOT TESTED.** The owner's physical-phone
  checklist in `docs/phases/phase-1.7/device-verification.md` is
  **still open**. A Pixel 6 emulator is not the owner's phone.
- **TalkBack / screen-reader: NOT TESTED.** No live screen-reader
  session has ever run.
- **Real-device performance: NOT TESTED.** No frame times, FPS, or blur
  timings were measured or invented. SwiftShader software rendering on
  a cloud runner says nothing about GPU blur cost on a real phone.
- **Widths:** only the Pixel 6 profile (411dp wide) ran on the
  emulator. The 320–480dp widths remain covered by widget tests only.
- **Text scaling:** not exercised on the emulator in this run.

## 10. Commits

- `cfda644` — test: integration tests + flutter-drive screenshot driver
- `c1060fb` — ci: Android emulator QA workflow
- `7d84fbd` — docs: emulator QA in README/CHANGELOG/roadmap/TESTING/device-verification
- `16bb200` — test: scope institution-admin quick-action finders to `GlassQuickActionTile`
- `bce54a4` — ci: run emulator QA from `scripts/emulator-qa.sh`, not an inline script
- (this report) — docs: emulator QA report + first green run

All pushed to `master`; no force-push, no history rewrite. The two
untracked Phase 2 planning drafts (`docs/phases/phase-2-plan.md`,
`docs/skills/phase-2-skill-audit.md`) were left untouched throughout.

## 11. Remaining work

1. **PENDING OWNER ACTION** — run the physical-phone checklist
   (`docs/phases/phase-1.7/device-verification.md`) and report results.
2. **PENDING OWNER ACTION** — TalkBack pass on a real device.
3. Consider a second emulator profile (e.g. a narrow 360dp device)
   if a width-specific issue ever appears — not needed now.
4. Watch the Node 20 deprecation notice on the pinned actions;
   re-pin when Node 24 builds ship.
5. Phase 2 remains **not started** — awaiting separate authorization.
