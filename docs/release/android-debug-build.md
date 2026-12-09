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

## Previous builds

| Phase | Run | Commit | Size | SHA-256 |
|---|---|---|---|---|
| 1.6 glassmorphic | [#48270283387](https://github.com/roventis/student-os/actions/runs/48270283387) | `07d6466` | 150,346,809 | `91f67038f8b4039d505b5a2064bfd47be677a129ac96ac116d1f8846ec3f07d0` |
| 1.5 UI-refined | [#48181991004](https://github.com/roventis/student-os/actions/runs/48181991004) | `0132f71` | 150,292,693 | `7545b05ac3c3b4ad70a097ef41a5f184f13b4924d4a9e990610c69df19c754e6` |
| 1.0 debug | [#48158676245](https://github.com/roventis/student-os/actions/runs/48158676245) | `8a73ef9` | 150,173,461 | `b3fbe0ebe66a7d8266719ebbfe485ffae07c39cf5f0e31c10c353757b6f118db` |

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
