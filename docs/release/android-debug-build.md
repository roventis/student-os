# Android debug build — Student OS

How the debug APK is built, where it lives, and how to verify it. Updated
every phase the build changes.

## The pipeline

- **Host:** GitHub Actions (`ubuntu-latest`). The debug APK **cannot** be
  built on the dev VM — JVM processes there cannot complete loopback TCP
  connections, so Gradle's daemon protocol fails (see
  `docs/phases/phase-1-report.md` §9). `flutter analyze` and `flutter test`
  do run locally.
- **Workflow:** `.github/workflows/android-debug-apk.yml` — triggers on
  push to `master` and manual dispatch. Steps: checkout, Temurin Java 17,
  Flutter 3.35.7, `flutter pub get`, `dart format --set-exit-if-changed
  lib test`, `flutter analyze`, `flutter test`, `flutter build apk
  --debug`, upload artifact.
- **Artifact:** name `StudentOS-0.1.0-debug`, 30-day retention. The APK
  inside is a **debug** build (debug-signed, no release signing) — a
  development artifact, **not production-ready**. It is never committed to
  source history; the local copy lives in `dist/android/` (git-ignored).

## Latest verified build (Phase 1.7, 2026-12-09)

| Field | Value |
|---|---|
| Source commit | `f5831f9` — "test: un-skip institution admin screenshot (stale skip)" |
| Branch | `master` |
| CI run | [#48278877715](https://github.com/roventis/student-os/actions/runs/48278877715) — **success** |
| Workflow | Android debug APK (push event) |
| Build timestamp | 2026-12-09T10:19:31Z (artifact created) |
| Build environment | GitHub Actions `ubuntu-latest`, Temurin JDK 17, Flutter 3.35.7 |
| Filename | `StudentOS-0.1.0-glassmorphic-debug.apk` (local copy in `dist/android/`) |
| Package | `com.roventis.student_os` |
| Version | 0.1.0 (versionCode 1) |
| Size | 150,346,765 bytes |
| SHA-256 | `1fcec1aa3ceafc9c5c8cef2a82c0f59767aa298d35a83d9e497b9c9c615f081e` |
| Artifact | `StudentOS-0.1.0-debug`, 74,383,764 bytes zipped, expires 2027-01-08 |
| Artifact URL | https://github.com/roventis/student-os/actions/runs/48278877715 (Artifacts section) |

Verification (this file's values were checked, not copied from CI logs):
the artifact was downloaded with `gh run download`, its SHA-256 matches
the local copy above, and `aapt2 dump badging` confirms package,
versionCode 1 / versionName 0.1.0, and launchable `MainActivity`.

Note: this APK is 44 bytes smaller than the Phase 1.6 build
(150,346,809 bytes, SHA-256 `91f67038…f07d0`) — the only `lib/` changes
since 1.6 are two whitespace-only formatting fixes, so the binary is
near-identical by construction.

## Final docs build (same code, rebuilt after the docs commit)

| Field | Value |
|---|---|
| CI run | [#48280224995](https://github.com/roventis/student-os/actions/runs/48280224995) — **success** |
| Source commit | `38dac10` — docs only (no code change vs `f5831f9`) |
| Size | 150,346,765 bytes (same as above) |
| SHA-256 | `31e9e1dfc9d948c5c5e54ef8ac8eceef846870964aa7130308ea8b2400aa984d` |
| Artifact | `StudentOS-0.1.0-debug`, 74,383,761 bytes zipped, expires 2027-01-08T10:27:07Z |

The two SHA-256 values differ only because of zip metadata (embedded
build timestamps): the APKs were unpacked and compared — identical file
lists and identical SHA-256 for every inner file. Same app, same code;
the local `dist/android/` copy is this final build.

## Final verified build (emulator QA era, 2026-12-09)

| Field | Value |
|---|---|
| CI run | [#48330511203](https://github.com/roventis/student-os/actions/runs/48330511203) — **success** |
| Source commit | `16b4fe7` — "docs: emulator QA report + first green run (#48326381633)" |
| Branch | `master` |
| Workflow | Android debug APK (push event) |
| Build timestamp | 2026-12-09T14:58:53Z (run created) |
| Build environment | GitHub Actions `ubuntu-latest`, Temurin JDK 17, Flutter 3.35.7 |
| Filename | `app-debug.apk` inside artifact `StudentOS-0.1.0-debug` (local copy `dist/android/StudentOS-0.1.0-final-debug.apk`) |
| Package | `com.roventis.student_os` |
| Version | 0.1.0 (versionCode 1) |
| Size | 151,845,412 bytes |
| SHA-256 | `27757bb212a64e15fa59030412cbea5440c73c986a5edcf5bf8a606a7c58c438` |
| Artifact | `StudentOS-0.1.0-debug`, 75,876,253 bytes zipped, expires 2027-01-08T15:04:42Z |
| Artifact URL | https://github.com/roventis/student-os/actions/runs/48330511203 (Artifacts section) |

Verification: the artifact was downloaded with `gh run download`, its
SHA-256 was calculated over the extracted `.apk` (not copied from any
report), and `aapt2 dump badging` confirms package, versionCode 1 /
versionName 0.1.0, and launchable `MainActivity`.

Note: this build is 1,498,647 bytes larger than the Phase 1.7 build
(150,346,765 bytes) although `lib/`, assets, and Android configuration
are unchanged since `6cc0e76` (verified by `git diff`). The growth is
explained in `docs/phases/emulator-qa-report.md` §5: adding the
`integration_test` dev dependency registers it as an Android plugin, so
its Android-side code is compiled into the debug APK's dex
(`classes10.dex` grew 3,940,192 → 7,644,004 bytes); the Dart app itself
(`kernel_blob.bin`, `libflutter.so`) is unchanged. The emulator-QA run
#48326381633 on commit `bce54a4` produced a build of exactly the same
size (151,845,412 bytes, SHA-256 `66e79fa5…5445`); the two APKs were
unpacked and compared — identical file lists and identical SHA-256 for
every inner file, so the APK-level hash difference is embedded build
timestamps only. Caution: the local `dist/android/` copy of the Phase 1.7
APK (`StudentOS-0.1.0-glassmorphic-debug.apk`) was overwritten during
emulator QA verification and now holds the emulator-run build (SHA-256
`66e79fa5…5445`) — the 1.7 build itself remains available only as CI
artifact #48280224995.

## Previous builds

| Phase | Run | Commit | Size | SHA-256 |
|---|---|---|---|---|
| 1.6 glassmorphic | [#48270283387](https://github.com/roventis/student-os/actions/runs/48270283387) | `07d6466` | 150,346,809 | `91f67038f8b4039d505b5a2064bfd47be677a129ac96ac116d1f8846ec3f07d0` |
| 1.5 UI-refined | [#48181991004](https://github.com/roventis/student-os/actions/runs/48181991004) | `0132f71` | 150,292,693 | `7545b05ac3c3b4ad70a097ef41a5f184f13b4924d4a9e990610c69df19c754e6` |
| 1.0 debug | [#48158676245](https://github.com/roventis/student-os/actions/runs/48158676245) | `8a73ef9` | 150,173,461 | `b3fbe0ebe66a7d8266719ebbfe485ffae07c39cf5f0e31c10c353757b6f118db` |
| Emulator QA era (final) | [#48330511203](https://github.com/roventis/student-os/actions/runs/48330511203) | `16b4fe7` | 151,845,412 | `27757bb212a64e15fa59030412cbea5440c73c986a5edcf5bf8a606a7c58c438` |

## Release APKs (separate workflow)

Version tags (`v*`) trigger `.github/workflows/release-apk.yml`, which
builds a **release** APK and publishes it to GitHub Releases. The only
release so far is **v0.1.0** (Phase 1 code, 50,177,855 bytes, SHA-256
`76c9f087…cec97`). No release was cut for Phases 1.5–1.7 — the debug
artifact is the device-testing vehicle for those phases. A longer-lived
prerelease can be cut later with `git tag vX.Y.Z && git push origin vX.Y.Z`
when the owner wants one; the release APK is signed with the debug
keystore (Flutter fallback — proper release signing is a Phase 12 task).

## How to verify a new build

```bash
gh run download <RUN_ID> --repo roventis/student-os --name StudentOS-0.1.0-debug --dir /tmp/apk-check
sha256sum /tmp/apk-check/app-debug.apk
~/Android/Sdk/build-tools/34.0.0/aapt2 dump badging /tmp/apk-check/app-debug.apk | grep -E '^package:|launchable-activity'
```

Compare the hash against this file and the phase report. Never report an
APK as built until it exists on CI and has been checked this way.
