# Student OS

**Complete education management & student productivity ecosystem — by Roventis Technologies.**

Student OS is one Android application for a student's entire academic life:
institution and student management, attendance, timetable, examinations,
fees, personal productivity and an AI study assistant — with a different
experience per role (Super Admin, Institution Admin, Principal, HOD,
Faculty, Student, Parent).

> **Status: Phase 1 (Mobile Foundation & Design System) — complete.**
> The app builds and runs with clearly-labelled **demo data**. There is no
> backend yet: no login, no real records, no sync. See
> [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) for what each phase adds.

## Platform

- **Android smartphones only.** No iOS, web, Windows, Linux or macOS targets.
- Flutter 3.35.7 / Dart 3.9.2, package `com.roventis.student_os`, version 0.1.0+1.

## Quick start

Prerequisites (see [docs/phases/phase-0-report.md](docs/phases/phase-0-report.md)):

- Flutter 3.35.7 at `~/flutter/bin/flutter`
- OpenJDK 17 (`openjdk-17-jdk`)
- Android SDK 34.0.0 at `~/Android/Sdk` (`ANDROID_HOME`), with
  `platform-tools`, `platforms;android-34`, `build-tools;34.0.0`

```bash
export PATH=$HOME/flutter/bin:$PATH
export ANDROID_HOME=$HOME/Android/Sdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

flutter pub get
flutter analyze        # must report: No issues found
flutter test           # 43 tests, all passing
flutter build apk --debug
```

The debug APK is copied to `dist/android/StudentOS-0.1.0-debug.apk`.

## What is in Phase 1

- Premium Material 3 design system (light + dark themes, design tokens)
- Onboarding (3 pages) + 7-role picker
- Role dashboards: Student, Faculty, Institution Admin (Principal / HOD /
  Super Admin reuse the admin shell with their own header/stats variant),
  Parent
- Schedule (daily/weekly), Tasks (add/toggle/delete, local only),
  AI assistant placeholder (canned local replies only),
  Profile, Settings (theme, offline demo toggle), Notifications
- Attendance-marking UI for faculty (local state only)
- Loading skeletons, error state with Retry, empty states, offline banner
- Responsive layout: single column < 600dp, centred 720dp max width above

## Project layout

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
test/                       # academic_calc, theme/demo-data, app widget tests
docs/
  skills/skill-audit.md
  phases/phase-0-report.md
  phases/phase-1-report.md
```

## Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — architecture, decisions, data flow
- [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) — tokens, themes, components
- [SECURITY.md](SECURITY.md) — Phase 1 posture + Phase 2 plan
- [DATABASE_DESIGN.md](DATABASE_DESIGN.md) — planned Phase 3 schema
- [API_CONTRACTS.md](API_CONTRACTS.md) — planned `/api/v1` endpoints
- [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md) — Phases 0–12
- [CHANGELOG.md](CHANGELOG.md)

## Demo data — read this

Every dashboard shows a visible **"DEMO DATA — not real records"** chip.
All demo values live in `lib/core/demo_data.dart` and nowhere else. No demo
value is ever presented as a real attendance record, mark, fee or notice.
The AI assistant refuses questions about official records and states that
its answers are local demo responses.
