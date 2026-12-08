# Phase 1 Report — Mobile Foundation & Design System (2026-12-08)

## 1. Outcome

**Phase 1 is COMPLETE and the acceptance gate is MET.** All code, themes,
screens, tests and docs are done and verified, and the debug APK was
built successfully by GitHub Actions (see §9) after the dev VM proved
unable to run Gradle. `flutter analyze` is clean, all 43 tests pass,
and the APK is verified (package, version, size, SHA-256).

## 2. Project location

- **Root:** `~/workspace/student-os`
- **Git:** new repo inside `student-os` only (4 commits; see §10).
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

- `flutter test`: **43 tests, all passing** (verified on the original run
  and re-verified on each of the three retry runs on 2026-12-08).
  Breakdown: 9 unit tests (`academic_calc`), 10 theme/demo-data
  tests, 24 widget/navigation/responsive tests.
- `flutter analyze`: **No issues found** (re-verified on each retry run).
- `dart format`: clean (36 files formatted in the final pass).
- Bugs found and fixed by the tests (see CHANGELOG): infinite-width button
  `minimumSize`, DemoBanner overflow at 360dp, add-task dialog disposing
  its controller mid-animation, deprecated Radio APIs.

## 9. Android APK — ✅ BUILT (GitHub Actions; blocked on the dev VM)

### 9a. Cloud build — SUCCESS (2026-12-08 13:01 PST)

- **Host:** GitHub Actions, `ubuntu-latest`, Temurin JDK 17, Flutter
  3.35.7. Repo: `roventis/student-os` (private). Workflow:
  `.github/workflows/android-debug-apk.yml` (runs on push to `master`
  + manual dispatch; steps: `pub get`, `analyze`, `test`,
  `build apk --debug`, upload artifact).
- **Run:** [#48158676245](https://github.com/roventis/student-os/actions/runs/48158676245)
  — all steps green, job finished in 8m52s. Artifact
  `StudentOS-0.1.0-debug` (30-day retention).
- **Verification (artifact downloaded and checked locally):**
  - Package: `com.roventis.student_os` ✓
  - `versionCode='1' versionName='0.1.0'` (0.1.0+1) ✓
  - Launchable activity: `com.roventis.student_os.MainActivity` ✓
  - Size: **150,173,461 bytes** (~143.2 MiB — normal for a Flutter
    debug APK, which bundles the Dart VM and debug info)
  - SHA-256:
    `b3fbe0ebe66a7d8266719ebbfe485ffae07c39cf5f0e31c10c353757b6f118db`
  - Local copy: `dist/android/StudentOS-0.1.0-debug.apk` (same hash;
    `dist/` is git-ignored — APKs are distributed via the CI artifact,
    not committed).
- **CI warnings (non-blocking):** Node.js 20 deprecation notice on
  `actions/checkout@v4` / `setup-java@v4` / `upload-artifact@v4`, and
  `setup-java v4 is deprecated, migrate to v5`. Neither failed the
  build; bumping `setup-java` to v5 is a minor cleanup for later.
- **Not yet done:** install/launch on a real device — no
  emulator/device exists on the dev VM, so the APK has not been
  launched anywhere yet. Install it on an Android phone and check
  onboarding → role picker → dashboards → theme switching.

### 9b. Dev-VM builds — ❌ BLOCKED (environment defect, not the project)

- **Command:** `flutter build apk --debug` (plus direct
  `./gradlew assembleDebug --no-daemon --stacktrace/--debug` runs).
- **Toolchain used for the retries (all verified):**
  `android/gradle/wrapper/gradle-wrapper.properties` specifies Gradle
  8.12; JDK is Temurin 17.0.21.1+2 at
  `~/workspace/rea-tools/jdk-17.0.21.1+2` (the apt path
  `/usr/lib/jvm/java-17-openjdk-amd64` from the original instruction
  does not exist on this VM; a system OpenJDK 17 was later found at
  that path but was not used for the builds); Android SDK 34.0.0 at
  `~/Android/Sdk`. Project root is `~/workspace/student-os` (there is
  no `apps/student_os` subdirectory). No emulator/device is available
  (`flutter devices` shows Linux desktop only, no AVDs, no `/dev/kvm`),
  so install/launch checks were never possible here.
- **Retry 0 (original, 2026-12-08 ~11:19 PST):** FAILED after 601.1 s —
  Gradle wrapper could not download `gradle-8.12-all.zip` (JVM ignores
  shell proxy env vars; `curl` reaches `services.gradle.org` fine).
- **Pre-seed (approved 12:27 PST):** `gradle-8.12-all.zip`
  (229,762,718 bytes) downloaded with `curl` to
  `~/workspace/gradle-cache/` (outside `/tmp`, outside the repo);
  SHA-256 `7ebdac923867a3cec0098302416d1e3c6c0c729fc4e2e05c10637a8af33a76c5`
  matches the official `.sha256` exactly. Seeded into
  `~/.gradle/wrapper/dists/` — later found this was the WRONG home:
  the JVM runs as root with `user.home=/root`, so the wrapper used
  `/root/.gradle/wrapper/dists/gradle-8.12-all/ejduaidbjup3bmmkhw3rie4zb/`
  and downloaded the zip itself there (same size, `.ok` marker). The
  pre-seed was therefore unnecessary but harmless.
- **Retry 1 (12:33 PST):** `pub get` OK, `analyze` clean, tests 43/43.
  Gradle daemon started (pid 25513) and listened on 127.0.0.1:35761,
  but the client could not connect: `A new daemon was started but
  could not be connected to.` FAILED after 182.2 s. (Side issue in this
  run: `GRADLE_OPTS` contained `-Dhttp.nonProxyHosts=localhost|127.0.0.1`
  and the `|` broke `gradlew`'s shell `eval` — `gradlew: line 157:
  127.0.0.1: command not found`.)
- **Retry 2 (12:38 PST):** proxy moved to `JAVA_TOOL_OPTIONS` (no
  `|` in `GRADLE_OPTS`). Same failure, daemon pid 26291, port 34165,
  12.3 s. **Credential note:** the JVM prints `Picked up
  JAVA_TOOL_OPTIONS: ...` to stderr, which wrote the egress proxy
  password into two build logs and daemon logs. Those files were
  deleted and the directories re-checked — no proxy password remains
  on disk. `JAVA_TOOL_OPTIONS` was abandoned after this run.
- **Retry 3 (12:40 PST):** `org.gradle.daemon=false` added — first to
  the wrong home (`/home/hatch/.gradle/gradle.properties`), then to
  `/root/.gradle/gradle.properties`. Still failed, new error: `The
  first result from the daemon was empty.` (single-use daemon still
  forks and still needs the loopback connection).
- **Retry 4 (12:41 PST):** `./gradlew assembleDebug --no-daemon
  --debug`. Client log proves the TCP handshake completed
  (`Connected to address /127.0.0.1:35385`, `Dispatching request
  Build`), then 7 s later `EOFException`; the daemon's own log shows
  it sat idle for 10 s, never processed the request, then stopped
  when the client removed it from the registry.
- **Retries 5–6:** same `first result empty` failure with and without
  proxy properties — proxy is NOT the cause.
- **Isolation experiments (minimal Java programs, same VM):**
  - Python server + Python client over 127.0.0.1: WORKS.
  - Python client → Java server: WORKS (server accepts, echo replies).
  - Java client → Python server: FAILS (client reports connected,
    server never accepts; client times out / connection reset).
  - Java client → Java server: FAILS identically (both Temurin 17 and
    system OpenJDK 17, `-Xmx512m` and `-Xmx8G`, NIO and plain socket
    impl).
  - Blocking `new Socket(host, port)` (no timeout) Java client: reports
    connected, but `ss -tn` during the hang shows **no such TCP
    connection exists at all** — the JVM's `connect()` returns success
    without establishing any kernel connection.
- **Root cause (established, not a project bug):** on this VM, a JVM
  process's outgoing TCP `connect()` to loopback returns success while
  no connection is ever established, so the Gradle daemon client can
  never talk to its daemon. Native (non-JVM) loopback works fine. The
  Gradle daemon protocol requires JVM loopback TCP, so **no Gradle
  build can run on this VM as-is** — including `flutter build apk`.
  `flutter analyze`/`flutter test` work because they do not use Gradle.
- **APK on this VM:** none was ever produced here —
  `build/app/outputs/flutter-apk/` does not exist on the dev VM. The
  APK in §9a was built by GitHub Actions instead.
- **What was NOT changed:** no application source or dependency was
  modified for the retries. Host-only files touched:
  `/root/.gradle/gradle.properties` (`org.gradle.daemon=false`),
  `~/workspace/gradle-cache/` (Gradle zip + logs). Nothing committed
  from the retry work except this report.
- **Resolution:** the user chose cloud CI (§9a) — the APK now builds on
  every push to `master`.

## 10. Git state

```
56d3523 docs: README, CHANGELOG, ARCHITECTURE, DESIGN_SYSTEM, SECURITY,
  DATABASE_DESIGN, API_CONTRACTS, ROADMAP, skill audit, phase 0/1 reports
5ee902a test: 43 passing tests — unit, theme/demo-data, widget, navigation, responsive
d88e138 feat: design system, providers, router, onboarding, role dashboards and feature screens
6d71416 chore: scaffold Student OS Flutter project (Android only)
```

Working tree is clean. No history rewritten. The retry work changed no
tracked files except this report (to be committed separately below).

## 11. Known limitations

- The APK has not been installed/launched on a real device yet (no
  emulator/device on the dev VM). That check is still open — install
  `dist/android/StudentOS-0.1.0-debug.apk` on an Android phone and
  verify onboarding, role picker, navigation and theme switching.
- No backend, login, real data, or enforced permissions (documented only).
- Tasks/attendance are in-memory; offline mode is a manual toggle.
- Chrome/Android Studio absent from `flutter doctor` (accepted, Android-only).
- Flutter warns about running as root (cosmetic on this VM).
- CI uses `setup-java@v4` (deprecated warning, non-blocking); bump to v5
  as a minor cleanup.

## 12. Remaining tasks / Phase 2 recommendation

1. **Install the APK on an Android phone** and verify onboarding, role
   picker, navigation, theme switching and no startup crash (§9a).
2. **Phase 2 can now start** whenever the user authorizes it (auth +
   backend). It does not depend on the dev VM's Gradle defect (backend
   work is Dart/FastAPI, no Gradle daemon).
3. Phase 2 recommendation: FastAPI + PostgreSQL, JWT + refresh rotation,
   server-side RBAC (student role demonstrably 403 on admin endpoints),
   Dio client + secure token storage on mobile, auth screens replacing the
   role picker as the entry point.
