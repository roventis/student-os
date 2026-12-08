# Phase 0 Report — Discovery & Architecture (2026-12-08)

## 1. Outcome

Phase 0 complete. Environment verified, skills selected, architecture
defined, project root chosen. No code was written in Phase 0 beyond the
scaffold (which belongs to Phase 1).

## 2. Project root

- **Location:** `~/workspace/student-os` (new directory; did not exist
  before this work).
- **Git:** new repository initialised inside `student-os` only.
  `~/workspace` itself is not a git repo; nothing outside the project
  directory was touched.
- **No reuse:** no source code copied from `~/workspace/roventis-retail`
  (only its `pubspec.yaml` and Gradle files were read for version
  precedent).

## 3. Toolchain (verified, exact versions)

| Component | Version | Source |
|---|---|---|
| Flutter (stable) | 3.35.7, revision `adc9010625`, 2025-10-21 | `~/flutter/bin/flutter` (not on PATH) |
| Dart | 3.9.2 | bundled with Flutter |
| DevTools | 2.48.0 | bundled |
| OpenJDK | 17.0.21.1+2-1~24.04.1 (`openjdk-17-jdk`) | `apt`, candidate verified before install |
| Android SDK | 34.0.0 (`platforms;android-34`, `build-tools;34.0.0`, `platform-tools` 37.0.4) | manual install (see §4) |
| Android cmdline-tools | 11076708_latest | dl.google.com |
| OS | Ubuntu 24.04.5 LTS | — |

### `flutter --version` (verbatim, 2026-12-08)

```
Flutter 3.35.7 • channel stable • https://github.com/flutter/flutter.git
Framework • revision adc9010625 (1 year, 2 months ago) • 2025-10-21 14:16:03 -0400
Engine • hash 6b24e1b529bc46df7ff397667502719a2a8b6b72 (revision 035316565a) (13 months ago) • 2025-10-21 14:28:01.000Z
Tools • Dart 3.9.2 • DevTools 2.48.0
```

### `flutter doctor` (verbatim summary, 2026-12-08)

```
[✓] Flutter (Channel stable, 3.35.7, on Ubuntu 24.04.5 LTS 7.0.0-44-generic, locale en_US)
[✓] Android toolchain - develop for Android devices (Android SDK version 34.0.0)
[✗] Chrome - develop for the web (Cannot find Chrome executable at google-chrome)
[✓] Linux toolchain - develop for Linux desktop
[!] Android Studio (not installed)
[✓] Proxy Configuration
[✓] Connected device (1 available)
[✓] Network resources
! Doctor found issues in 2 categories.
```

Chrome and Android Studio are **not required**: the product is Android-only
and is built with the command-line toolchain. Both are recorded here as
known, accepted gaps.

## 4. Toolchain problems found and fixed

1. **No Java/JDK, no Android SDK** at start (`java: command not found`,
   `~/Android` absent). Fixed: `apt-get install -y openjdk-17-jdk`.
2. **`apt-get update` stalled** (~15 min, fetch methods idle behind the
   egress proxy). Killed once; retried without update — package lists were
   already current (`openjdk-17-jdk` candidate 17.0.21.1+2 known to apt),
   so the JDK installed directly in ~66 s.
3. **`sdkmanager` could not fetch manifests** ("IO exception while
   downloading manifest", "Failed to find package 'platform-tools'").
   Root cause: the sdkmanager JVM ignores shell proxy env vars, and
   `JDK_JAVA_OPTIONS` proxy properties did not fix it either. Fix: bypassed
   sdkmanager — downloaded the three package zips with `curl` (which honours
   the proxy) from the repository manifest
   (`repository2-1.xml`) and extracted them into `~/Android/Sdk`
   (platform-tools 37.0.4, platform-34-ext7_r03, build-tools_r34-linux
   renamed `android-14` → `34.0.0`), plus the standard license hashes.
   `flutter doctor` then reported the Android toolchain green.
4. **`/tmp` is a 512 MB tmpfs and filled to 100%** during the first
   download attempt, causing `curl: (23) Failure writing output to
   destination` at exactly ~2.35 MB. Fix: download to `~/workspace`
   instead; never use `/tmp` for files larger than a few MB on this VM.
5. **Flutter warns about running as root** ("We strongly recommend running
   the flutter tool without superuser privileges"). Cosmetic on this VM;
   no functional impact.

## 5. Skills selected (see `docs/skills/skill-audit.md`)

Read and applied: `flutter-dev`, `mobile-design`, `material-design`,
`flutter-add-widget-test`, `flutter-build-responsive-layout`. Backend/AI
skills deferred to their phases.

## 6. Architecture decisions (Phase 0)

- Flutter + Riverpod + GoRouter, feature-first, Clean Architecture-lite
  (details in `ARCHITECTURE.md`).
- Material 3 with explicit light/dark `ColorScheme`s; system font.
- Phase 1 persistence: SharedPreferences (theme/role/onboarding) +
  in-memory demo data. Drift/SQLite deferred to Phase 2/11.
- No backend in Phase 1; API/DB contracts drafted as planning docs only.
- Permission matrix documented per role; enforcement is a Phase 2 backend
  requirement, stated explicitly in `SECURITY.md`.

## 7. Risks & dependencies

- Gradle downloads on first APK build go through the egress proxy; if the
  proxy blocks a Maven host, the build fails (mitigation: Gradle cache
  persists in `~/.gradle` after the first success).
- `/tmp` tmpfs limit (512 MB) — avoid for large downloads.
- No physical Android device on this VM; verification is build + widget
  tests, not on-device runs.

## 8. Phase 0 acceptance

- [x] SDKs inspected and recorded
- [x] Skills inspected and recorded
- [x] Project root selected, git repo created (inside the project only)
- [x] Architecture, entities, permission matrix defined
- [x] `flutter doctor` Android toolchain green
