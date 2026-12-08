# Phase 1 Report — Mobile Foundation & Design System (2026-12-08)

## 1. Outcome

**Phase 1 is functionally complete except for one blocked item: the debug
APK could not be built.** All code, themes, screens, tests and docs are
done and verified; `flutter analyze` is clean and all 43 tests pass. The
APK build fails at the Gradle wrapper download step (see §8) and no APK
exists. Nothing in this report fabricates a build success, size or hash.

## 2. Project location

- **Root:** `~/workspace/student-os`
- **Git:** new repo inside `student-os` only (3 commits so far; see §9).
- **Package:** `com.roventis.student_os`, version `0.1.0+1`, Android only.
- **No unrelated files touched; no retail source code copied.**

## 3. Skills read and used

Per `docs/skills/skill-audit.md`: `flutter-dev`, `mobile-design`,
`material-design`, `flutter-add-widget-test`,
`flutter-build-responsive-layout` (all `SKILL.md` files read before use).
Retail `pubspec.yaml`/Gradle read for version precedent only.

## 4. Architecture decisions

- Flutter 3.35.7 / Dart 3.9.2; Riverpod `NotifierProvider`; GoRouter
  `StatefulShellRoute` bottom nav; feature-first, Clean Architecture-lite
  (full detail in `ARCHITECTURE.md`).
- Explicit light/dark `ColorScheme`s; system font (Roboto); no downloaded
  fonts.
- Persistence in Phase 1: SharedPreferences (theme/role/onboarding) +
  in-memory demo data. No Drift/SQLite, no backend, no AI provider.
- All demo data in one file (`lib/core/demo_data.dart`); every dashboard
  shows a "DEMO DATA — not real records" chip.

## 5. Files and modules created (4,016 lines of Dart in `lib/`)

```
lib/main.dart
lib/app/{app.dart, router.dart}
lib/core/theme/{tokens.dart, app_theme.dart}
lib/core/providers/{theme,role,onboarding,tasks,router_refresh}_provider.dart
  (+ tasks_provider.dart also holds the offline simulation provider)
lib/core/services/prefs_service.dart
lib/core/models/{user_role.dart, demo_models.dart}
lib/core/utils/academic_calc.dart
lib/core/demo_data.dart
lib/shared/widgets/{app_card.dart (AppCard, StatCard, SectionHeader),
  states.dart, demo_banner.dart (DemoBanner, OfflineBanner, ResponsiveBody)}
lib/features/onboarding/{onboarding_screen.dart, role_picker_screen.dart}
lib/features/dashboards/{home_screen.dart, student_dashboard.dart,
  faculty_dashboard.dart, admin_dashboard.dart, parent_dashboard.dart}
lib/features/schedule/schedule_screen.dart
lib/features/tasks/tasks_screen.dart
lib/features/ai_assistant/ai_screen.dart
lib/features/attendance/attendance_marking_screen.dart
lib/features/profile/{profile_screen.dart, settings_screen.dart}
lib/features/notifications/notifications_screen.dart
test/{academic_calc_test.dart, theme_demo_data_test.dart, app_test.dart,
  test_helpers.dart}
```

## 6. Dependencies added (resolved versions from `pubspec.lock`)

| Package | Constraint | Resolved |
|---|---|---|
| flutter_riverpod | ^2.6.1 | 2.6.1 |
| go_router | ^14.8.1 | 14.8.1 |
| intl | ^0.20.0 | 0.20.3 |
| shared_preferences | ^2.3.0 | 2.5.5 |
| flutter_secure_storage | ^9.2.0 | 9.2.4 (declared, not yet called) |
| flutter_lints (dev) | ^5.0.0 | 5.0.0 |
| flutter_test (dev) | sdk | sdk |

## 7. Screens implemented

Onboarding (3 pages + Skip/Get started); role picker (7 roles); Student,
Faculty, Institution Admin, Principal/HOD/Super Admin (admin shell with own
header/stats variant — documented honestly, not a separate build),
Parent dashboards; Schedule (daily/weekly); Tasks (add/toggle/delete);
AI assistant (canned local replies + "backend not connected" notice);
attendance marking (Present/Absent toggles, local save); Profile;
Settings (theme, offline simulation, about); Notifications (skeleton,
error + Retry, list). Loading skeletons, empty states, error states and an
offline banner are all exercised. Responsive: single column <600dp,
720dp centred max width above; tested at 360×640 and 411×914.

## 8. Tests, analyze, format

- `flutter test`: **43 tests, all passing** (verified on two consecutive
  full runs). Breakdown: 9 unit tests (`academic_calc`), 10 theme/demo-data
  tests, 24 widget/navigation/responsive tests.
- `flutter analyze`: **No issues found.**
- `dart format`: clean (36 files formatted in the final pass).
- Bugs found and fixed by the tests (see CHANGELOG): infinite-width button
  `minimumSize`, DemoBanner overflow at 360dp, add-task dialog disposing
  its controller mid-animation, deprecated Radio APIs.

## 9. Android APK — ❌ BLOCKED (no APK produced)

- **Command:** `flutter build apk --debug`
- **Result:** FAILED — `Gradle task assembleDebug failed with exit code 1`
  after 601.1 s. Tail of output:
  `Gradle threw an error while downloading artifacts from the network.`
  with a `java.base/sun.net.www.protocol.https...HttpsURLConnection`
  stack trace from `org.gradle.wrapper.Download`.
- **Root cause (diagnosed):** the Gradle wrapper must download
  `gradle-8.12-all.zip` from `services.gradle.org` (see
  `android/gradle/wrapper/gradle-wrapper.properties`) and there is no
  Gradle cache on this VM (`~/.gradle` does not exist). The wrapper runs
  on the JVM, which ignores the shell proxy env vars — the same failure
  mode as `sdkmanager` in Phase 0. `curl` reaches
  `services.gradle.org` fine (HTTP 200), so the network path works; only
  JVM-based downloads fail.
- **APK path/size/SHA-256:** none — `dist/android/` and
  `build/app/outputs/flutter-apk/` do not exist. No values are reported
  because none exist.
- **Proposed fix (NOT attempted — retry needs approval, see §11):**
  pre-seed the Gradle distribution by downloading
  `gradle-8.12-all.zip` with `curl` into
  `~/.gradle/wrapper/dists/gradle-8.12-all/<sha256>/` (download to
  `~/workspace`, not `/tmp` — 512 MB tmpfs), then re-run the build; or set
  proxy system properties in `~/.gradle/gradle.properties` (user home, never
  in the repo — the proxy password must not be committed).
- **Approval status:** a retry of the build was not approved in time and
  was not performed. The build retry still needs explicit approval.

## 10. Git state

```
5ee902a test: 43 passing tests — unit, theme/demo-data, widget, navigation, responsive
d88e138 feat: design system, providers, router, onboarding, role dashboards and feature screens
6d71416 chore: scaffold Student OS Flutter project (Android only)
```

Working tree at report time: documentation files (README, CHANGELOG,
ARCHITECTURE, DESIGN_SYSTEM, SECURITY, DATABASE_DESIGN, API_CONTRACTS,
DEVELOPMENT_ROADMAP, docs/) uncommitted — to be committed as the docs
commit after this report is written. No history rewritten.

## 11. Known limitations

- No APK (blocked, §8). Phase 1's acceptance gate "successfully built
  Android debug APK" is **not met** until the retry succeeds.
- No backend, login, real data, or enforced permissions (documented only).
- Tasks/attendance are in-memory; offline mode is a manual toggle.
- Chrome/Android Studio absent from `flutter doctor` (accepted, Android-only).
- Flutter warns about running as root (cosmetic on this VM).

## 12. Remaining tasks / Phase 2 recommendation

1. **Approve and run the Gradle fix + build retry** (§8) to close Phase 1.
2. Then start Phase 2 (auth + backend) only after the APK exists and the
   Phase 1 gate is genuinely met.
3. Phase 2 recommendation: FastAPI + PostgreSQL, JWT + refresh rotation,
   server-side RBAC (student role demonstrably 403 on admin endpoints),
   Dio client + secure token storage on mobile, auth screens replacing the
   role picker as the entry point.
