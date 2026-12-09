# Phase 1.7 Report — Android Release Integration + GitHub Publication

**Date:** 2026-12-09 · **Version:** 0.1.0+1 (unchanged) · **Branch:** `master`
· **Code HEAD:** `f5831f9` · **Status: complete — see acceptance table in §10**

## 1. Phase objective

Publish the completed Phase 1.6 glassmorphic milestone to GitHub, generate
and verify a fresh cloud-built Android APK, prepare real-device quality
assurance as far as the connected environment permits, and improve genuine
GitHub discoverability. UI-only phase: no Phase 2, no backend, no redesign
unless a real defect was found (none was).

## 2. Source HEAD and git state

- **Branch:** `master` (default branch, confirmed via `gh repo view`).
  Remote: `origin` → https://github.com/roventis/student-os (public).
- **Code HEAD:** `f5831f9` — "test: un-skip institution admin screenshot
  (stale skip)". Previous HEAD `07d6466` (Phase 1.6 complete).
- **Working tree:** clean at the end of this phase (all work committed;
  `dist/` APKs git-ignored, never committed).
- **Important correction to the brief:** the brief claimed Phase 1.6 was
  "committed locally but not pushed". That was wrong — verified with `git
  log origin/master..HEAD` (empty) and `git log HEAD..origin/master`
  (empty) after `git fetch`: local and remote were already identical at
  `07d6466` before this phase started. Stage 2 therefore became
  verification of the published 1.6 work plus publishing the new 1.7
  work, not a first push.

### Commits in this phase

| Commit | Subject |
|---|---|
| `e0fa07c` | ci: enforce formatting in debug APK workflow |
| `f5831f9` | test: un-skip institution admin screenshot (stale skip) |
| _(docs commit)_ | docs: Phase 1.7 reports, TESTING.md, README/CHANGELOG/roadmap, discoverability |

No force-push, no reset, no history rewrite. All prior Student OS commits
preserved.

## 3. Changes made (per stage)

### Stage 1 — Source and git audit: PASSED
Branch, HEAD, remote, working-tree status, recent commits, remote history,
default branch, workflow, Flutter/Dart versions, package/version all
verified (see §2). No divergence found; nothing to reconcile.

### Stage 2 — Phase 1.6 GitHub publication: PASSED
Verified on GitHub (web/API) that HEAD `07d6466` and its full history were
already present, README renders with the glassmorphic sections, docs and
screenshots load, and the v0.1.0 release is live. This phase's commits
(`e0fa07c`, `f5831f9`, docs) were pushed to `master` and verified the same
way. Nothing was committed that should not be: no build caches,
`.dart_tool/`, temp screenshots, failed test artifacts, APKs, local user
data, or credentials.

### Stage 3 — Test audit: PASSED (with one real improvement)
Full suite run for real, in order: `flutter pub get` OK,
`dart format --set-exit-if-changed lib test`, `flutter analyze` clean,
`flutter test` green. Exact counts: **214 tests — 213 passed, 1 skipped,
0 failed** (see §6 for the full breakdown). Two findings:

1. **The tree was not format-clean.** Two files (`profile_screen.dart`,
   `tasks_screen.dart`) needed mechanical reformatting (line-joins only,
   no behaviour change). Fixed and committed; CI now enforces formatting
   (Stage 4).
2. **Institution-admin skip was stale — removed.** Phase 1.6 replaced the
   overflowing buttons with `GlassQuickActionTile`s; the dashboard pumps
   with zero exceptions in both font modes (verified by verbatim
   replication in a scratch test outside the repo). The skip was removed
   and its golden generated fresh. The faculty-320 skip stays (still a
   justified test-font artifact — see §6).

The Phase 1.5 baseline discrepancy is resolved: **94 tests — 92 passed, 2
skipped, 0 failed** (its report's §6 table summed to 91/3 because it still
counted the parent-dashboard skip fixed mid-phase). A dated correction
note was appended to the Phase 1.6 report; the Phase 1.5 report itself
was left untouched as history. Stale counts in README/CHANGELOG were
corrected in place with a dated note (living docs, not historical
reports).

### Stage 4 — Android cloud build: PASSED
Workflow inspected (`.github/workflows/android-debug-apk.yml`): push to
`master`, Temurin Java 17, Flutter 3.35.7, `pub get`, analyze, full tests,
debug APK build, artifact upload (30 days). **One real deficiency found
and fixed:** the format-check step was missing — `dart format
--set-exit-if-changed lib test` added (commit `e0fa07c`). No duplicate
workflow created. CI run **#48278877715** on HEAD `f5831f9` is green
(6m28s-equivalent; all steps incl. the new format check pass). Artifact
downloaded and verified — see §7.

### Stage 5 — Android device QA: NOT TESTED (no device on this VM)
`adb devices -l` returns an empty list (daemon starts, no devices). No
emulator can boot here (verified 2026-12-08: emulator 37.x requires KVM,
absent; 0 vmx/svm flags; ~689 MB RAM free vs 2560 MB floor; ARM guests
refused) and no physical device is connected. No install, launch, or
screen test was performed or claimed. Instead, an owner checklist was
prepared: `docs/phases/phase-1.7/device-verification.md` — all 20 brief
checks (fresh install, startup, onboarding, role picker, all 7
dashboards, light/dark, full glass, reduced blur, schedule, tasks,
completed-task deletion, attendance, AI demo, notifications, profile,
settings, theme persistence, navigation, system back) + TalkBack smoke
test, screen-width matrix 320/360/393/412/480dp, text scaling 1.0× /
1.3× / largest-accessibility, with special attention to faculty buttons
at narrow widths, institution-admin quick actions below the fold,
attendance controls, parent fee balance, glass panels, bottom nav, blur
rendering, and scroll smoothness. Every check has what-to-do,
what-to-look-for, and PASS/FAIL/NOTES columns.

### Stage 6 — Glass performance and accessibility: PASSED (code/test level); NOT TESTED (device level)
Verified from code and tests (not measured on a device):
- Full glass renders: `GlassSurface` has exactly one scoped
  `BackdropFilter` (inside `ClipRRect` + `RepaintBoundary`, never nested);
  sigmas secondary 12 / primary 20 / floating 24. Enforced by
  `test/glass_test.dart` and `test/phase16_test.dart`.
- Reduced-blur mode: `GlassMode.full/reduced` + `GlassModeScope`,
  persisted as `student_os.glass_mode`; reduced mode **skips the
  `BackdropFilter` branch entirely** (not a zero-sigma blur) and uses
  opaque fills. Enforced by tests asserting `find.byType(BackdropFilter),
  findsNothing` in reduced mode (×3 variants + all 7 dashboards).
- Reduced motion: `motionEnabled() = !MediaQuery.disableAnimations`;
  entrances and progress rings respect it. No widget test asserts
  reduced-motion behaviour — flagged as device-only verification.
- Theme + glass persistence: keys `student_os.theme_mode` /
  `student_os.glass_mode` via `PrefsService`; persistence tests exist.
- Accessibility (widget-level): semantics labels/tooltips asserted in
  tests; contrast computed numerically (WCAG 2.2 AA,
  `test/glass_contrast_test.dart`, 8 tests); touch targets 48dp (token
  asserted, no per-widget size assertion). **Live TalkBack: NOT TESTED**
  — no screen-reader session has ever run; widget-level results are
  explicitly not screen-reader results.
- **No performance numbers exist and none are invented.** No frame times,
  FPS, or blur timings have ever been measured. Blur cost is governed by
  the one-blur-per-surface contract, not by measurement.

### Stage 7 — Documentation: PASSED
- New `TESTING.md` (suite layout, golden policy, Roboto-fixture mechanism
  corrected, skips, resolved baselines, rules).
- New `docs/phases/phase-1.7-report.md` (this file).
- New `docs/release/android-debug-build.md` (pipeline, latest verified
  build, previous builds, release-APK notes, verification commands).
- New `docs/phases/phase-1.7/device-verification.md` (owner checklist).
- New `docs/skills/phase-1.7-skill-audit.md`.
- README updated: corrected Phase 1.6 test numbers (212/2/0; schedule
  flake fixed), added Phase 1.7 status, glass UI gallery (student dark /
  light + before/after, linked to the full folders), corrected test counts
  (214, not 43), project layout, doc links, roadmap.
- CHANGELOG updated: Phase 1.7 entry + dated correction note fixing the
  stale 1.5 (91/3 → 92/2) and 1.6 (211/2/1-flake → 212/2/0) numbers.
- DEVELOPMENT_ROADMAP updated: Phases 1.5/1.6/1.7 marked complete; the
  Stage 10 mandatory GitHub-update rule recorded as a permanent project
  rule.
- Phase 1.6 report: dated correction note appended (institution-admin
  skip removal); original text untouched.

### Stage 8 — Discoverability: PASSED (preparation only; nothing published)
- Repo verified via `gh api`: public, `master`, description set, all 7
  topics present, MIT license, issues enabled, wiki disabled,
  `good first issue` + `help wanted` labels exist, v0.1.0 release live.
  Stars/forks/watchers: **0/0/0**.
- **Real traffic (GitHub API, first data ever):** views 29 total / 1
  unique — all on 2026-12-08; clones 21 total / 13 unique — all on
  2026-12-08. Referrers: `github.com` (10), `l.meta.ai` (5). Top pages:
  repo overview (18), `/releases/tag/v0.1.0` (3), `/tags` (2). Honest
  reading: day-one activity only (going public + release + owner
  verification). No outside audience yet; recorded as the baseline, not
  traction.
- Social-preview artwork built and verified: `docs/project-growth/
  social-preview.png`, 1280×640, 205,631 bytes (under GitHub's 1 MB
  limit), composed from the Phase 1.6 student renders. **Setting it is a
  manual owner step — no API exists** (verified against GitHub docs;
  GraphQL `usesCustomOpenGraphImage: false`): Settings → General →
  Social preview → Upload image.
- Showcase clip built: `docs/project-growth/showcase-clip.mp4`, 1920×1080
  H.264, 30 fps, 17.53 s, 705,768 bytes — 6 slides with crossfades, built
  with ffmpeg from the golden renders. Source renders show placeholder
  square glyphs for icons (documented test-font artifact).
- Release announcement draft + share copy drafted for owner approval
  (`docs/project-growth/release-announcement-v0.1.0-glass.md`,
  `docs/project-growth/share-copy.md`) — **nothing posted anywhere**.
- Strategy doc: `docs/project-growth/github-discoverability.md`
  (realistic organic strategy, Insights → Traffic instructions, weekly
  snapshot practice, baseline metrics, social-preview manual step, clip
  status).
- **No fake growth of any kind:** no bots, fake stars, artificial views,
  multiple accounts, paid exchanges, or spam. Nothing was posted to any
  community or social account.

### Stage 9 — Release artifact management: PASSED
The debug APK stays a CI artifact (30-day retention, expires 2027-01-08),
clearly not production-ready. Full build record in §7 and in
`docs/release/android-debug-build.md`. No APK committed to source history.
No production release created; no signing credentials involved. A
longer-lived prerelease can be cut later via the existing release workflow
(`git tag vX.Y.Z && git push origin vX.Y.Z`) when the owner wants one.

### Stage 10 — Mandatory GitHub-update rule: PASSED (recorded as permanent)
Recorded in DEVELOPMENT_ROADMAP.md (new "Permanent rule" section) and
applied in this phase: source + docs + README/CHANGELOG + roadmap +
screenshots + tests + phase report updated; formatting/analysis/tests run;
APK built through CI; work committed and pushed; pushed HEAD, GitHub
Actions, and artifact verified; remaining issues reported below. No phase
is fully published if its changes exist only locally.

### Stage 11 — Skill audit: PASSED
`docs/skills/phase-1.7-skill-audit.md`. Skills actually read and applied:
`open-sourcing` (Stage 8 readiness checklist; Step 6 "enforce formatting
in CI" is the workflow fix) and `securing-github-actions-workflows`
(workflow edit reviewed: no new permissions, secrets, interpolated
expressions, or third-party actions). Deferred with reasons, not claimed:
SHA-pinning actions, least-privilege `permissions:` blocks, Dependabot for
`github-actions`, branch protection, coverage gate.

## 4. Files changed

| Area | Files |
|---|---|
| CI | `.github/workflows/android-debug-apk.yml` (format step added) |
| lib (format-only) | `lib/features/profile/profile_screen.dart`, `lib/features/tasks/tasks_screen.dart` (2 mechanical line-joins, no behaviour change) |
| Tests | `test/phase15_screenshots_test.dart` (skip removed + comment), `test/goldens/institution_admin_dashboard_light.png` (new golden, generated fresh) |
| Docs (new) | `TESTING.md`, `docs/phases/phase-1.7-report.md`, `docs/release/android-debug-build.md`, `docs/phases/phase-1.7/device-verification.md`, `docs/skills/phase-1.7-skill-audit.md`, `docs/project-growth/github-discoverability.md`, `docs/project-growth/release-announcement-v0.1.0-glass.md`, `docs/project-growth/share-copy.md` |
| Docs (updated) | `README.md`, `CHANGELOG.md`, `DEVELOPMENT_ROADMAP.md`, `docs/phases/phase-1.6-report.md` (dated correction note appended) |
| Assets (new) | `docs/project-growth/social-preview.png` (1280×640), `docs/project-growth/showcase-clip.mp4` (17.53 s) |

## 5. Skills used

See `docs/skills/phase-1.7-skill-audit.md`. In short: `open-sourcing`
and `securing-github-actions-workflows` were read and applied; Flutter
testing knowledge (project skill base) drove the Stage 3 audit; three
hardening recommendations were read and deliberately deferred with
reasons.

## 6. Tests performed — exact results

Run in order at HEAD `f5831f9` (after the un-skip; the pre-un-skip audit
at `07d6466` gave 212/2/0):

| Step | Command | Result |
|---|---|---|
| Deps | `flutter pub get` | OK |
| Format | `dart format --set-exit-if-changed lib test` | PASS — 67 files, 0 changed |
| Analyze | `flutter analyze` | PASS — "No issues found!" |
| Test | `flutter test` | PASS — "All tests passed!", ~1m45s |

**214 total — 213 passed, 1 skipped, 0 failed.**

| File | Total | Passed | Skipped |
|---|---|---|---|
| `test/academic_calc_test.dart` | 9 | 9 | 0 |
| `test/app_test.dart` | 24 | 24 | 0 |
| `test/glass_contrast_test.dart` | 7 | 7 | 0 |
| `test/glass_test.dart` | 25 | 25 | 0 |
| `test/phase15_goldens_test.dart` | 5 | 5 | 0 |
| `test/phase15_screenshots_test.dart` | 11 | 11 | 0 |
| `test/phase15_test.dart` | 36 | 35 | 1 |
| `test/phase16_goldens_test.dart` | 7 | 7 | 0 |
| `test/phase16_screenshots_test.dart` | 22 | 22 | 0 |
| `test/phase16_test.dart` | 58 | 58 | 0 |
| `test/theme_demo_data_test.dart` | 10 | 10 | 0 |

### The 1 remaining skip

- **`phase 1.5 responsive layouts faculty dashboard renders at 320x568`**
  (`test/phase15_test.dart`, `skip: size.width == 320`) — test-font
  artifact only. The engine test font advances ~1em/glyph (~2× Roboto),
  so the two quick-action buttons overflow by ~15px in tests. Measured in
  Roboto with `fontTools`: labels 98.3px / 100.6px against a 206px button
  — ~82px / ~105px slack on a real device. The Roboto fixtures cannot
  reach button labels (their style comes from `ButtonStyle`, bypassing
  the theme merge — verified against the Flutter SDK source). Un-skipping
  needs a `lib/` change or an on-device pass at 320dp. On-device check
  remains open.

### Resolved baselines

- **Phase 1.5:** 94 tests — 92 passed, 2 skipped, 0 failed.
- **Phase 1.6:** 214 tests — 212 passed, 2 skipped, 0 failed.
- **Phase 1.7:** 214 tests — 213 passed, 1 skipped, 0 failed.

No test was added, weakened, or deleted in this phase (one skip removed
with its golden generated fresh — see §3 Stage 3).

## 7. Build artifact details (verified)

| Field | Value |
|---|---|
| CI run | [#48278877715](https://github.com/roventis/student-os/actions/runs/48278877715) — **success** |
| Workflow | Android debug APK, push to `master` |
| Source commit | `f5831f9` |
| Filename | `StudentOS-0.1.0-glassmorphic-debug.apk` (local copy `dist/android/`, git-ignored) |
| Package | `com.roventis.student_os` |
| Version | 0.1.0 (versionCode 1) |
| Size | 150,346,765 bytes |
| SHA-256 | `1fcec1aa3ceafc9c5c8cef2a82c0f59767aa298d35a83d9e497b9c9c615f081e` |
| Artifact | `StudentOS-0.1.0-debug`, 74,383,764 bytes zipped, created 2026-12-09T10:19:31Z, expires 2027-01-08T10:19:26Z |
| Artifact URL | https://github.com/roventis/student-os/actions/runs/48278877715 (Artifacts section) |
| Build environment | GitHub Actions `ubuntu-latest`, Temurin JDK 17, Flutter 3.35.7 |

Verified by downloading the artifact with `gh run download` and
comparing its SHA-256 against the local copy, plus `aapt2 dump badging`
(package, versionCode 1 / versionName 0.1.0, launchable `MainActivity`).
44 bytes smaller than the Phase 1.6 build (150,346,809 bytes) — the only
`lib/` changes since 1.6 are two whitespace-only formatting fixes.
Only annotation on the run: the non-blocking Node.js 20 deprecation
warning.

The docs commit (`38dac10`) triggered a second green run,
[#48280224995](https://github.com/roventis/student-os/actions/runs/48280224995),
whose artifact is 150,346,765 bytes, SHA-256
`31e9e1dfc9d948c5c5e54ef8ac8eceef846870964aa7130308ea8b2400aa984d`
(expires 2027-01-08T10:27:07Z). The two hashes differ only by zip
metadata (embedded build timestamps): both APKs were unpacked and
compared — identical file lists and identical SHA-256 for every inner
file. The local `dist/android/` copy is the final build.

## 8. Screenshots

No new app screenshots in this phase (no UI changed). The gallery is the
Phase 1.6 set: 23 golden renders + 7 before/after comparisons in
`docs/phases/phase-1.6/screenshots/` (automated widget captures, not
device screenshots), plus the Phase 1.5 set in
`docs/phases/phase-1.5/screenshots/`. New visual assets in this phase:
social-preview artwork (`docs/project-growth/social-preview.png`) and the
showcase clip (`docs/project-growth/showcase-clip.mp4`) — both composed
from the Phase 1.6 renders. On-device screenshots remain open (owner).

## 9. Known issues

- **On-device verification: NOT TESTED.** No emulator/device on the build
  VM; the APK has never been installed or launched anywhere. Owner
  checklist prepared (`docs/phases/phase-1.7/device-verification.md`).
- **TalkBack / screen-reader: NOT TESTED.** Semantics asserted in widget
  tests only.
- **No measured frame times.** Blur cost is governed by the
  one-blur-per-surface contract, not measured on low-end Android.
- **Remaining skip:** faculty dashboard at 320dp (test-font artifact;
  on-device check open).
- **Workflow hardening deferred:** actions use mutable tags (not
  SHA-pinned); debug workflow has no least-privilege `permissions:`
  block; no Dependabot for `github-actions`; no branch protection. All
  recorded as future items in `docs/skills/phase-1.7-skill-audit.md`.
- **Social preview not set:** no API exists; manual owner step with the
  prepared artwork.
- **Traffic baseline is day-one only** (29 views / 1 unique, 21 clones /
  13 unique, all 2026-12-08; 0 stars). No outside audience yet.

## 10. Acceptance table (Stage 12 status labels)

| # | Item | Status |
|---|---|---|
| 1 | Phase 1.6 publication verified on GitHub | PASSED |
| 2 | Phase 1.7 work pushed to `master` | PASSED (see §2; docs commit hash in `git log`) |
| 3 | Full test suite green, exact counts | PASSED — 213 passed / 1 skipped / 0 failed (214) |
| 4 | Skips explained | PASSED — §6 (1 remaining, justified) |
| 5 | `flutter analyze` clean | PASSED |
| 6 | `dart format` enforced in CI + tree clean | PASSED |
| 7 | GitHub Actions green | PASSED — run #48278877715 |
| 8 | APK downloaded + verified (package/version/size/hash) | PASSED — §7 |
| 9 | Device verification | NOT TESTED — no device; checklist prepared |
| 10 | Glass rendering / performance | PASSED (code/test level); NOT TESTED (device frame times) |
| 11 | TalkBack | NOT TESTED |
| 12 | README / docs updated | PASSED |
| 13 | Screenshot gallery | PASSED (Phase 1.6 set linked; no new UI to capture) |
| 14 | Repository visibility | PASSED — public (unchanged, as required) |
| 15 | Discoverability | PASSED (preparation); PENDING OWNER ACTION (social preview upload, sharing) |
| 16 | Traffic metrics | PASSED — real baseline recorded (§3 Stage 8) |
| 17 | No fake growth | PASSED — none used, none prepared |
| 18 | No history rewrite / force-push | PASSED |
| 19 | Phase 2 not started | PASSED |

## 11. Remaining work

1. **Owner: run the device checklist** on a physical phone
   (`docs/phases/phase-1.7/device-verification.md`) and report results —
   especially faculty buttons at 320dp, institution-admin quick actions,
   attendance controls, parent fee balance, blur smoothness, TalkBack.
2. **Owner (optional):** upload `docs/project-growth/social-preview.png`
   (Settings → General → Social preview) and approve/share the release
   announcement + share copy.
3. **Follow-ups (not blocking):** SHA-pin CI actions + least-privilege
   `permissions:` + Dependabot for `github-actions`; consider branch
   protection; measure frame times on a real low-end device when one is
   available.
4. **Phase 2** awaits explicit owner authorization (FastAPI + PostgreSQL,
   JWT, RBAC, login replacing the role picker).

## 12. Next phase recommendation

Accept Phase 1.7 once the owner has run the device checklist (item 1
above) — the code/CI/docs side is fully verified. If device testing finds
no blocking defect, Phase 1.7 is accepted and Phase 2 can be authorized.
If device testing finds a real defect, fix it as a 1.7.x patch (no
redesign) before accepting.
