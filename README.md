# Student OS

**The complete education management & student productivity ecosystem — by Roventis Technologies.**

One Android app for a student's entire academic life: institution and
student management, attendance, timetable, examinations, fees, personal
productivity and an AI study assistant — with a different experience per
role (Super Admin, Institution Admin, Principal, HOD, Faculty, Student,
Parent).

[![Android debug APK](https://github.com/roventis/student-os/actions/workflows/android-debug-apk.yml/badge.svg)](https://github.com/roventis/student-os/actions/workflows/android-debug-apk.yml)
[![Release APK](https://github.com/roventis/student-os/actions/workflows/release-apk.yml/badge.svg)](https://github.com/roventis/student-os/actions/workflows/release-apk.yml)
[![GitHub release](https://img.shields.io/github/v/release/roventis/student-os)](https://github.com/roventis/student-os/releases)
[![Flutter 3.35.7](https://img.shields.io/badge/Flutter-3.35.7-02569B?logo=flutter)](https://flutter.dev)
[![Dart 3.9.2](https://img.shields.io/badge/Dart-3.9.2-0175C2?logo=dart)](https://dart.dev)
[![Platform: Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)](https://developer.android.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> **Status: Phase 1 (Mobile Foundation & Design System) — complete.**
> **Phase 1.5 (premium mobile UI/UX) — complete** (UI rebuilt, 94 tests:
> 92 passed, 2 skipped for documented reasons, 0 failed; `flutter
> analyze` clean).
> **Phase 1.6 (glassmorphic UI/UX) — complete** (whole UI rebuilt on
> frosted glass, 214 tests: 212 passed, 2 skipped for documented
> reasons, 0 failed; `flutter analyze` clean). The time-dependent
> schedule-golden flake noted in earlier docs was fixed properly in
> `07d6466` (injectable `scheduleNowProvider`).
> **Phase 1.7 (release integration + GitHub publication) — complete**
> (Phase 1.6 published to GitHub, CI now enforces formatting, stale
> institution-admin test skip removed — suite is now 214 tests: 213
> passed, 1 skipped, 0 failed; `flutter analyze` clean). The app builds
> and runs with clearly-labelled **demo data**. There is no backend yet:
> no login, no real records, no sync. See
> [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) for what each phase
> adds.
> **Phase 1.8 wave 2 (surface design system + glass removal) — complete**
> (glassmorphic system replaced by the opaque "Calm Academic Premium"
> surface system; Settings "Glass effect" removed; 209 tests: 208
> passed, 1 skipped, 0 failed; `flutter analyze` clean. Visual redesign
> of dashboards/screens follows in the next wave.)
> **Phase 1.8 wave 3a (app shell + all seven role dashboards) — complete**
> (shell system-area handling rebuilt, shared dashboard header, all
> seven dashboards redesigned with distinct per-role IA; 246 tests:
> 246 passed, 0 skipped, 0 failed; `flutter analyze` clean; 22
> dashboard goldens regenerated and inspected. Non-dashboard screens
> follow in the next wave.)
> **Phase 1.8 wave 3b (all remaining screens + advanced features) — complete**
> (schedule/tasks/attendance/notifications/AI/profile/settings/
> onboarding rebuilt; global search, dashboard personalization for
> Student + Faculty, advanced filters; legacy dialogs deleted; 290
> tests: 290 passed, 0 skipped, 0 failed; `flutter analyze` clean; 32
> goldens regenerated and inspected. Final QA wave follows.)
> **Phase 1.8 wave 4 (visual QA + responsive audit + publication) — complete**
> (12 new 320dp/1.5×-text tests found and fixed 7 real responsive
> defects — AI column overflow, weekly schedule rows, faculty priority
> badges, attendance Mark-all row, Present/Absent control, empty-state
> height, class-average metric — plus the stale glassmorphic APK name
> in the emulator-QA workflow; 302 tests: 302 passed, 0 skipped, 0
> failed; `flutter analyze` clean; emulator QA re-run on the cloud
> emulator with a 12-stop screenshot walk; new debug APK verified.
> Full report: `docs/phases/phase-1.8-ui-redesign-report.md`. Physical
> device acceptance is still the owner's to run — see
> `docs/phases/phase-1.7/device-verification.md`.)

## 📥 Download

Get the latest APK from [**GitHub Releases**](https://github.com/roventis/student-os/releases)
— each release attaches a verified APK with its SHA-256 checksum.

1. Download the `StudentOS-vX.Y.Z-release.apk` asset.
2. On your Android phone, allow installs from your browser/files app, then open the APK. Or: `adb install StudentOS-vX.Y.Z-release.apk`
3. Check the SHA-256 in the release notes against your download.

Every push to `master` also builds a debug APK automatically (Actions →
Android debug APK → Artifacts, 30-day retention). The debug APK is a
development artifact, not production-ready. Screenshots below are
golden-test renders of the actual widgets at 360×800 — not device
screenshots; true on-device screenshots are still to be captured (see
[docs/phases/phase-1.7/device-verification.md](docs/phases/phase-1.7/device-verification.md)).

## 🖼 Glass UI gallery (Phase 1.6)

Student dashboard, dark glass:

![Student dashboard — dark glass](docs/phases/phase-1.6/screenshots/student_dashboard_dark.png)

Student dashboard, light glass:

![Student dashboard — light glass](docs/phases/phase-1.6/screenshots/student_dashboard_light.png)

Before (Phase 1.5) vs after (Phase 1.6):

![Student dashboard — before/after](docs/phases/phase-1.6/screenshots/comparison_student_dashboard_light.png)

All 7 role dashboards in light and dark, plus all screens and 7
before/after comparisons:
[docs/phases/phase-1.6/screenshots/](docs/phases/phase-1.6/screenshots/).
Phase 1.5 renders:
[docs/phases/phase-1.5/screenshots/](docs/phases/phase-1.5/screenshots/).

## ✨ What's inside (Phase 1)

| Area | Details |
|---|---|
| **Onboarding** | 3 pages (Learn / Organise / Achieve) + Skip / Get started |
| **Roles** | 7-role picker: Super Admin, Institution Admin, Principal, HOD, Faculty, Student, Parent |
| **Dashboards** | Student (attendance ring, classes, assignments, exam countdown, streak), Faculty (classes, attendance-marking shortcut, evaluations), Institution Admin (totals, attendance, fees, alerts), Parent (linked student, attendance, fee balance, marks) |
| **Schedule** | Daily / weekly timetable views |
| **Tasks** | Add (validated), toggle, delete — local only |
| **AI assistant** | Canned local replies only, with an explicit "backend not connected" notice; refuses official-record questions |
| **Attendance** | Faculty marking UI with Present/Absent toggles (local state only) |
| **Profile & Settings** | Theme (System / Light / Dark), offline simulation toggle, about |
| **Notifications** | Loading skeleton, error state with Retry, announcement list |
| **Design** | Material 3, explicit light + dark themes, 8pt grid, 48dp touch targets, responsive (single column < 600dp, centred 720dp max width above) |
| **Quality** | 209 automated tests (208 passed, 1 skipped for a documented reason, 0 failed); `flutter analyze` clean; see [TESTING.md](TESTING.md) |

## ✨ What's new in Phase 1.5 (premium mobile UI/UX)

The whole UI was rebuilt on the Phase 1 base — same screens and flows,
new shared component system, motion, and states everywhere. No backend,
no new dependencies, version unchanged (`0.1.0+1`).

| Area | Details |
|---|---|
| **Design system** | Rewritten [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md): full token tables (colour roles light + dark, typography scale, spacing, radii, motion), component inventory with file paths, usage rules (no hardcoded values in screens, flat cards, semantic colours, reduced motion) |
| **Components** | Shared widgets under `lib/shared/widgets/`: status badges, assignment/timetable/subject/faculty/announcement/notification cards, metric cards with animated progress rings, page headers, primary/secondary buttons, search + text fields, confirm dialogs, filter bottom sheet, motion wrappers, loading skeletons, error/empty states |
| **Dashboards** | All 7 roles got distinct dashboards with their own sections (Principal leadership overview, HOD department overview, Super Admin platform overview — each now tested on its own strings) |
| **Motion & states** | Micro 140ms / press 160ms / card 240ms / screen 280ms / onboarding 350ms, stagger 40ms, 480ms budget; home skeleton → content, offline error + Retry, empty tasks state |
| **Responsive** | Student + faculty dashboards at 320×568 / 360×640 / 393×852 / 412×915 / 480×800; text scaling 1.3× without overflow |
| **Quality** | 94 automated tests (43 Phase 1 + 51 new): 92 passed, 2 skipped for documented reasons, 0 failed; `flutter analyze` clean |

Screenshots (golden-test renders of the actual widgets at 360×800, not
device screenshots): [docs/phases/phase-1.5/screenshots/](docs/phases/phase-1.5/screenshots/).
Full write-up: [docs/phases/phase-1.5-report.md](docs/phases/phase-1.5-report.md).
Note: the report's §6 table says 91 passed / 3 skipped; the true Phase 1.5
numbers are 92 passed / 2 skipped (see the Phase 1.6 report §1). The Parent
dashboard fee-balance overflow listed there as still open is resolved — the
fix landed during Phase 1.5 integration and is verified in Phase 1.6.

## ✨ What's new in Phase 1.6 (glassmorphic UI/UX)

The whole UI was rebuilt on frosted glass — same screens and flows, new
surface treatment everywhere. No backend, no new dependencies, version
unchanged (`0.1.0+1`).

| Area | Details |
|---|---|
| **Glass system** | Three variants only (primary σ20, secondary σ12, floating σ24) in `lib/shared/widgets/glass/`; `GlassMode` full/reduced persisted as `student_os.glass_mode`; reduced mode renders the same layout with opaque fills and zero `BackdropFilter` |
| **Components** | Glass cards/panels, metric cards with progress rings, chart containers, status badges, notification tiles, profile cards, glass app bar + navigation bar, glass dialogs/sheets, glass search/input fields, glass FAB |
| **Dashboards** | All 7 roles rebuilt on glass, keeping their distinct sections; institution-admin test-font artifact resolved (renders clean at 360×800 light + dark); parent fee-balance overflow fixed (₹18,500.00 renders in full) |
| **Performance** | BackdropFilter contract: one scoped blur per surface, inside a `RepaintBoundary`, never nested, never full-screen — enforced by tests; no frame times measured on device yet (no device on this VM) |
| **Accessibility** | Glass contrast verified numerically (WCAG 2.2 AA, see the report §5); text scaling 1.3× without overflow; semantics labels on icon-only controls; no live TalkBack pass yet |
| **Quality** | 214 automated tests: 212 passed, 2 skipped for documented reasons, 0 failed; `flutter analyze` clean. (The schedule-golden flake mentioned in earlier docs was fixed properly in `07d6466` — injectable `scheduleNowProvider` — it is not a known failure.) |

Screenshots (golden-test renders of the actual widgets at 360×800, not
device screenshots): [docs/phases/phase-1.6/screenshots/](docs/phases/phase-1.6/screenshots/).
Before/after comparisons against Phase 1.5 in the same folder. Full
write-up: [docs/phases/phase-1.6-report.md](docs/phases/phase-1.6-report.md).

## 🛠 Tech stack

- **Flutter 3.35.7 / Dart 3.9.2** — Android smartphones only (`com.roventis.student_os`, version 0.1.0+1). No iOS, web, Windows, Linux or macOS targets.
- **State:** Riverpod `NotifierProvider` · **Routing:** GoRouter `StatefulShellRoute` (bottom nav: Home, Schedule, Tasks, AI Tutor, Profile)
- **Persistence (Phase 1):** SharedPreferences (theme / role / onboarding) + in-memory demo data
- **CI:** GitHub Actions (debug APK on every push, release APK on version tags)

## 🚀 Quick start

Prerequisites: Flutter 3.35.7, OpenJDK 17, Android SDK 34.0.0
(full detail in [docs/phases/phase-0-report.md](docs/phases/phase-0-report.md)).

```bash
export PATH=$HOME/flutter/bin:$PATH
export ANDROID_HOME=$HOME/Android/Sdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

flutter pub get
flutter analyze        # must report: No issues found
flutter test           # 209 tests: 208 passed, 1 skipped, 0 failed
flutter build apk --debug   # works in GitHub Actions; see below
```

Prefer not to build locally? Every push to `master` produces a debug APK
in GitHub Actions, and version tags (`git tag v0.2.0 && git push origin v0.2.0`)
publish a release APK to the [Releases page](https://github.com/roventis/student-os/releases).

Note: `flutter build apk` does **not** run on the dev VM (JVM loopback TCP
is broken there — see [docs/phases/phase-1-report.md](docs/phases/phase-1-report.md)
§9). GitHub Actions is the build host; the workflow also enforces
`dart format`, `flutter analyze`, and the full test suite on every push.

## 🧪 Emulator QA (cloud)

The app now also runs on a real Android emulator in GitHub Actions —
`.github/workflows/android-emulator-qa.yml` (Java 17, Flutter 3.35.7,
API 36 x86_64, Pixel 6 profile, SwiftShader). It is QA infrastructure
supporting Phase 1.7 acceptance, not a new phase. First green run:
#48326381633 (2026-12-09) — 28/28 integration tests, 12/12 screenshot
stops, exact APK installed and launched with a clean logcat. Full
results in [docs/phases/emulator-qa-report.md](docs/phases/emulator-qa-report.md).

What one run does:

- `dart format` check, `flutter analyze`, and the widget-test suite.
- Builds the debug APK, then runs the integration tests
  (`integration_test/app_test.dart`, 28 tests) on the emulator.
- Installs that exact APK with `adb install`, launches it, proves the
  process is alive, checks `logcat` for a startup crash
  (`FATAL EXCEPTION` fails the run), takes a launch screenshot, and
  records `wm size` / `wm density` / Android version.
- Runs the screenshot walk (`integration_test/screenshots_test.dart`,
  12 stops) via `flutter drive`, which writes one PNG per stop.

How to trigger it: Actions → **Android emulator QA** → **Run workflow**
(`workflow_dispatch`); it also runs automatically on pushes and pull
requests to `master` that touch `lib/`, `test/`, `integration_test/`,
`android/`, `pubspec.yaml`/`pubspec.lock`, or the workflow itself.

What it uploads (Artifacts): the debug APK, the `emulator-qa-evidence`
bundle (screenshots + `qa-info.txt`), and `logcat` (always on success;
also uploaded on failure). Results are written up in
`docs/phases/emulator-qa-report.md` after the first real run.

**This supplements — it does not replace — real-phone testing.** The
emulator cannot measure real-device frame times or blur performance, and
it cannot do a TalkBack pass. The owner's physical-phone checklist in
[docs/phases/phase-1.7/device-verification.md](docs/phases/phase-1.7/device-verification.md)
is still open. See [TESTING.md](TESTING.md) for how to run the
integration tests locally and for the screenshot mechanism caveat.

## 🗂 Project layout

```
lib/
  main.dart                 # ProviderScope + PrefsService init
  app/                      # StudentOsApp + GoRouter (StatefulShellRoute)
  core/
    theme/                  # tokens.dart, app_theme.dart (light/dark)
    providers/              # theme, role, onboarding, tasks, offline
    models/                 # user_role.dart, demo_models.dart
    services/               # prefs_service.dart (SharedPreferences)
    utils/                  # academic_calc.dart (pure, unit-tested)
    demo_data.dart          # ALL demo data lives here, one file
  features/                 # onboarding, dashboards, schedule, tasks,
                            # ai_assistant, attendance, profile, notifications
  shared/widgets/           # AppCard, StatCard, SectionHeader, states,
                            # DemoBanner, OfflineBanner, ResponsiveBody
    glass/                  # GlassScaffold, GlassSurface, GlassCard,
                            # metric/chart/badge/tiles, dialogs, sheets
test/                       # academic_calc, theme/demo-data, app widget tests,
                            # phase15/phase16 widget + golden + screenshot tests,
                            # glass component + contrast tests (see TESTING.md)
integration_test/           # app_test.dart (28 tests) + screenshots_test.dart
                            # (12 stops) + helpers.dart — run on a device or
                            # the cloud emulator (see TESTING.md)
docs/
  skills/skill-audit.md
  skills/phase-1.5-skill-audit.md
  skills/phase-1.6-skill-audit.md
  skills/phase-1.7-skill-audit.md
  phases/phase-0-report.md
  phases/phase-1-report.md
  phases/phase-1.5-report.md
  phases/phase-1.6-report.md
  phases/phase-1.7-report.md
  phases/phase-1.7/device-verification.md
  project-growth/github-discoverability.md
  release/android-debug-build.md
.github/workflows/
  android-debug-apk.yml     # debug APK on every push to master
  android-emulator-qa.yml   # cloud emulator QA: integration tests, exact-APK
                            # install/launch, logcat crash check, screenshots
  release-apk.yml           # release APK attached to GitHub Releases on v* tags
```

## 📚 Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — architecture, decisions, data flow
- [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) — tokens, themes, components
- [SECURITY.md](SECURITY.md) — Phase 1 posture + Phase 2 plan
- [DATABASE_DESIGN.md](DATABASE_DESIGN.md) — planned Phase 3 schema
- [API_CONTRACTS.md](API_CONTRACTS.md) — planned `/api/v1` endpoints
- [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) — Phases 0–12
- [CHANGELOG.md](CHANGELOG.md) — what changed, per version
- [TESTING.md](TESTING.md) — how to run the suite, golden policy, skips
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to contribute
- [docs/phases/phase-1.7/device-verification.md](docs/phases/phase-1.7/device-verification.md) — owner checklist for physical-phone testing
- [docs/project-growth/github-discoverability.md](docs/project-growth/github-discoverability.md) — organic growth strategy + traffic baseline

## 🗺 Roadmap

- **Phase 1.7 (complete):** release integration + GitHub publication —
  Phase 1.6 published, CI enforces formatting, stale test skip removed,
  docs + discoverability prepared (see
  [docs/phases/phase-1.7-report.md](docs/phases/phase-1.7-report.md)).
- **Phase 2 (next):** FastAPI + PostgreSQL backend, JWT auth, server-side RBAC, real login replacing the role picker
- **Later phases:** local database + sync, fees & payments, exams & results, timetable management, AI tutor on a real model, notifications, Play Store readiness

See [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) for the full plan.

## ⚠️ Demo data — read this

Every dashboard shows a visible **"DEMO DATA — not real records"** chip.
All demo values live in `lib/core/demo_data.dart` and nowhere else. No demo
value is ever presented as a real attendance record, mark, fee or notice.
The AI assistant refuses questions about official records and states that
its answers are local demo responses.

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports and feature requests
are welcome via [Issues](https://github.com/roventis/student-os/issues).

## 📄 License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 Roventis Technologies.
