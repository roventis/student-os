# Changelog — Student OS

All notable changes to this project. Format follows Keep a Changelog.
Versions are `0.1.0+1` (Phase 1) until the first backend-backed release.

> **Corrections (2026-12-09, Phase 1.7):** the Phase 1.5 entry below
> said 91 passed / 3 skipped — the true numbers are **92 passed, 2
> skipped** (its report's §6 table was stale; see the Phase 1.6 report
> §1). The Phase 1.6 entry said 211 passed / 2 skipped / 1 known
> time-dependent failure — the true numbers are **212 passed, 2 skipped,
> 0 failed**; the schedule-golden flake was fixed properly in `07d6466`
> (injectable `scheduleNowProvider`), so it is not a known failure. Both
> lines are corrected in place; the phase reports themselves are left
> untouched as history.

## [Unreleased]

### Changed — Phase 1.8 wave 4: visual QA, responsive audit, publication (2026-12-09, version unchanged)

Final QA wave for the Phase 1.8 redesign. Full report:
`docs/phases/phase-1.8-ui-redesign-report.md`; visual review log:
`docs/design/phase-1.8-review.md`.

- Responsive audit at 320dp / 1.5× text found and fixed 7 defects:
  AI assistant column overflow (demo strip + disclaimer shortened,
  redundant DemoBanner removed from that screen only); weekly schedule
  rows (time stacks above the subject when narrow + scaled); faculty
  "High priority" badges shortened to High/Medium and `StatusBadge`
  hardened with ellipsis; attendance "Mark all" row (Row → Wrap);
  Present/Absent control goes vertical when narrow or text > 1.2×;
  "No class selected" empty state no longer forced into a 240px box;
  faculty class-average metric shrinks instead of overflowing.
- 12 new tests (`test/wave4_test.dart`): 320dp/1.5× for settings,
  profile, notifications (dark), AI, schedule weekly, tasks,
  attendance, onboarding, role picker; 411dp student dashboard;
  393dp/1.3× dark faculty dashboard; reduced-motion render. Suite is
  now **302 tests: 302 passed, 0 skipped, 0 failed**.
- Emulator-QA workflow APK renamed from `*-glassmorphic-debug` to
  `StudentOS-0.1.0-surface-debug` (the glassmorphic name must not be
  reused for the surface build).
- Physical-device acceptance is still pending the owner's re-test
  (the Phase 1.7 device verdict on visual quality is what this
  redesign answers); TalkBack and real-device performance are
  NOT TESTED — no device on the build VM.

### Changed — Phase 1.8 wave 3b: all remaining screens + advanced features (2026-12-09, version unchanged)

All non-dashboard screens redesigned on the wave-2 surface system
plus the brief-§7 advanced features (brief §7/§8). Full report:
`docs/phases/phase-1.8/wave-3b-report.md`.

- Global search (`/search`, from the dashboard header): local demo
  content only — classes, tasks, announcements, faculty roster —
  grouped by category, persisted recent searches, suggestion chips,
  useful empty states; result taps navigate (class → schedule, task
  → tasks, announcement → detail, person → attendance marking).
- Dashboard personalization (Student + Faculty only): show/hide and
  button-reorder sections, density choice, reset — all persisted
  locally per role, applied from a "Customise dashboard" sheet.
- Advanced filters: tasks (status + priority + due date, active
  filter chips, clear completed), schedule (subject chips, both
  views), attendance (name search + present/absent chips),
  notifications (category chips).
- Settings rebuilt: Appearance, Display (density + text size),
  Accessibility (reduced motion + TalkBack info), Notifications
  (per-category), Account, Connectivity, About. All preferences
  local-only; nothing claims a backend sync.
- Screens rebuilt: schedule, tasks, attendance, notifications (+
  detail route, opening marks read), AI assistant (clear chat,
  reduced-motion-aware typing), profile (fee balance card, two
  initials), onboarding (scrollable pages, Back button). Role picker
  verified, unchanged.
- Legacy `dialogs.dart` deleted (`ConfirmDialog` /
  `FilterBottomSheet` had zero call sites). Root `DESIGN_SYSTEM.md`
  was verified NOT stale (Wave 2 had rewritten it); only its dialogs
  rows were updated.
- Five real defects found by the new tests and fixed: search →
  shell-branch navigation crashed the Navigator (now `go` for shell
  destinations), notification detail mutated a provider during build
  (deferred to post-frame), text-size floor crashed NavigationBar
  via `TextScaler.clamp` (floor now swaps in a linear scaler only
  below the floor), assignment-row overflow up to 106px at 320dp/1.5×
  (short labels + badges stack below 300dp), profile action-row
  overflow up to 42px at 1.3× (padding-driven rows).
- Tests: 290 total (290 passed, 0 skipped, 0 failed; was 246). +44
  new tests in `test/wave3b_test.dart`. 32 goldens regenerated and
  visually inspected. Integration: notification detail + search
  tests, 12th screenshot stop (search).

### Changed — Phase 1.8 wave 3a: app shell + all seven role dashboards redesigned (2026-12-09, version unchanged)

Visual redesign of the shell and dashboards on the wave-2 surface
system (brief §5/§6). Full report: `docs/phases/phase-1.8/wave-3a-report.md`.

- Shell: transparent status bar with theme-contrasting icons
  (`surfaceSystemUiStyle`, applied in `SurfaceScaffold`), top-only
  SafeArea so content never sits under the status bar, bottom nav
  keeps the framework's own gesture clearance. Fixes two real
  defects: headers under the status bar, invisible dark-theme
  status-bar icons.
- One shared `DashboardHeader` for all seven roles: role eyebrow,
  greeting, "date · context" line, notifications + avatar actions.
  Student hero card removed; student up-next card is now time-aware.
- Per-role IA (not one template): student up-next → academic summary
  → classes → assignments → attendance → assessments → productivity →
  AI → announcements → quick actions; faculty attendance-first;
  HOD department-scoped; principal decision-first; institution admin
  management actions; parent identity → attendance → fees; super
  admin platform-level only.
- Tests: 246 total (246 passed, 0 skipped, 0 failed; was 209/208/1).
  +37 new shell/dashboard tests; the pre-existing faculty 320×568
  skip is removed — fixed for real (flexible button labels +
  scale-down metric values, verified in Roboto). 22 dashboard goldens
  regenerated and visually inspected; all other goldens byte-identical.

### Changed — Phase 1.8 wave 2: surface design system, glass removed (2026-12-09, version unchanged)

Mechanical migration only — same screens, sections, order, demo data
and navigation; the visual redesign of dashboards/screens follows in
the next wave. Full spec: `docs/design/phase-1.8-design-system.md`.

- New `lib/shared/widgets/surface/` library (opaque fills, hairline
  borders, restrained shadow scale; zero `BackdropFilter` anywhere,
  enforced by test). `GlassVariant`/`GlassTokens` replaced by
  `SurfaceVariant`/`SurfaceTokens`; brand + semantic colours unchanged
  (already WCAG AA-verified on opaque fills).
- Deleted the glass library (8 files), `glass_provider.dart`
  (`GlassMode`/`GlassNotifier`/`glassModeProvider`/`GlassModeScope`)
  and dead `metric_card.dart` / `page_header.dart` (0 importers).
- Settings: the "Glass effect" section is removed outright (the
  surface system has no glass mode); the orphaned
  `student_os.glass_mode` key is removed once in `PrefsService.init()`.
- Tests: 209 total (208 passed, 1 skipped, 0 failed; was 214/213/1).
  Glass tests deleted (25 + 7), surface tests added (27 + 7);
  integration suite 28 → 26, screenshot walk 12 → 11 stops. All 47
  goldens regenerated and visually inspected.

### Added — Android emulator QA (2026-12-09, version unchanged)

QA infrastructure supporting Phase 1.7 acceptance; no `lib/` change,
no backend, no new runtime dependency. First green run #48326381633
(2026-12-09): 28/28 integration tests, 12/12 screenshot stops, exact
APK installed and launched, logcat clean — see
`docs/phases/emulator-qa-report.md`.

- New workflow `.github/workflows/android-emulator-qa.yml` (Java 17,
  Flutter 3.35.7; ReactiveCircus/android-emulator-runner v2.38.0 pinned
  by SHA; API 36 x86_64, Pixel 6 profile, SwiftShader): format check,
  `flutter analyze`, widget tests, debug APK build, then on the cloud
  emulator — integration tests, `adb install` + launch of that exact
  APK, process-alive check, `logcat` startup-crash check
  (`FATAL EXCEPTION` fails the run), launch screenshot, and
  `wm size` / `wm density` / Android version recorded. Triggered by
  `workflow_dispatch` (Actions → Android emulator QA → Run workflow)
  and by pushes/PRs to `master` touching `lib/`, `test/`,
  `integration_test/`, `android/`, `pubspec.yaml`/`pubspec.lock`, or
  the workflow itself. Uploads the debug APK, the
  `emulator-qa-evidence` bundle (screenshots + `qa-info.txt`), and
  `logcat`.
- New integration tests (`integration_test/`, `integration_test: sdk:
  flutter` added to `dev_dependencies`): `app_test.dart` — 28 tests
  covering onboarding, role picker, glass/theme, schedule, tasks, AI
  assistant, notifications, profile/settings, attendance, and the role
  dashboards; `screenshots_test.dart` — 12 stops (onboarding, role
  picker, student dashboard dark/light, faculty, institution admin,
  attendance, schedule, tasks, AI assistant, settings, reduced-blur
  mode). Screenshot files come from `flutter drive` with
  `integrationDriver(onScreenshot: ...)` from `integration_test_driver_extended.dart` — plain `flutter test
  integration_test` does not write PNG files (see `TESTING.md`).
- Cloud emulator QA supplements, and does **not** replace, real-phone
  testing: no measured frame times, no TalkBack pass. The owner's
  physical-phone checklist
  (`docs/phases/phase-1.7/device-verification.md`) is still open.
  Results of the first run will be written up in
  `docs/phases/emulator-qa-report.md`.

## [0.1.0+1] — 2026-12-08 — Phase 1: Mobile Foundation & Design System

### Phase 1.7 — Android Release Integration + GitHub Publication (2026-12-09, version unchanged)

Publication/integration phase; no UI redesign, no backend, no new
dependencies. Corrects the brief's wrong premise: Phase 1.6 was already
fully pushed — local and remote were identical at `07d6466`, so this
phase verifies publication and publishes the new 1.7 work.

- CI now enforces formatting: `dart format --set-exit-if-changed lib test`
  added to `.github/workflows/android-debug-apk.yml` (was the one missing
  required step). Two files had drifted out of format (mechanical
  line-joins only, no behaviour change).
- Stale test skip removed: the institution-admin dashboard screenshot skip
  (Phase 1.5 test-font overflow) is obsolete — Phase 1.6 replaced the
  buttons with `GlassQuickActionTile`s; the dashboard pumps with zero
  exceptions in both font modes (verified by replication). Golden
  generated fresh. Suite is now **214 tests — 213 passed, 1 skipped,
  0 failed** (remaining skip: faculty dashboard at 320dp, test-font
  artifact only — see `TESTING.md`).
- Test audit: full suite run for real with per-file counts; Phase 1.5
  baseline discrepancy resolved (94 tests = 92 passed / 2 skipped);
  Roboto-fixture mechanism corrected (fixtures work via engine-side
  `FontLoader` + theme merge, not the `DefaultTextStyle` wrapper; button
  labels are the one exception).
- Docs: new `TESTING.md` (suite layout, golden policy, skips, baselines);
  `docs/phases/phase-1.7-report.md`; `docs/release/android-debug-build.md`;
  owner device-verification checklist
  (`docs/phases/phase-1.7/device-verification.md`) — device QA is NOT
  TESTED (no emulator/device on this VM) and TalkBack is NOT TESTED;
  `docs/skills/phase-1.7-skill-audit.md`; README gallery (glass
  screenshots + before/after) and corrected test counts; roadmap updated
  (Phases 1.5/1.6/1.7 marked complete; Stage 10 mandatory GitHub-update
  rule recorded as permanent).
- Discoverability (organic only, nothing posted): traffic baseline via
  GitHub API (29 views / 1 unique, 21 clones / 13 unique, all 2026-12-08;
  0 stars/forks/watchers); social-preview artwork (1280×640) prepared —
  setting it is a manual owner step (no API exists); 17.5 s showcase clip
  built with ffmpeg from the golden renders; release announcement +
  share copy drafted for owner approval. See
  `docs/project-growth/github-discoverability.md`.
- Known open items: on-device verification, TalkBack live check, measured
  frame times — all pending owner action on a physical phone.

### Phase 1.5 — Premium mobile UI/UX (2026-12-08, version unchanged)

UI-only transformation; no backend, no new dependencies.

- Rebuilt all screens on a shared component system (`lib/shared/widgets/`):
  status badges, assignment/timetable/subject/faculty/announcement/
  notification cards, metric cards with animated progress rings, page
  headers, primary/secondary buttons, search + text fields, confirm
  dialogs, filter bottom sheet, motion wrappers, loading skeletons,
  error/empty states.
- All 7 role dashboards now render distinct sections (Principal leadership
  overview, HOD department overview, Super Admin platform overview).
- Motion system: micro 140ms / press 160ms / card 240ms / screen 280ms /
  onboarding 350ms, stagger 40ms, 480ms budget; reduced-motion respected.
- DESIGN_SYSTEM.md rewritten with full token tables (colour roles light +
  dark, typography scale, spacing, radii, motion), component inventory with
  file paths, and usage rules. Contrast ratios recomputed and verified
  (WCAG 2.2 AA).
- Tests: 51 new (35 widget tests + 5 goldens + 11 screenshot captures);
  suite is now 94 tests — 92 passed, 2 skipped for documented reasons,
  0 failed. Golden renders at 360×800 in
  `docs/phases/phase-1.5/screenshots/` (test renders, not device
  screenshots).
- Known issues (open): Parent dashboard "Fee balance" StatCard overflows
  by ~18px at 360dp on a real device (needs a lib/ fix); faculty
  dashboard at 320×568 and institution admin dashboard at 360×800 only
  overflow in the wide engine test font, not in Roboto — see
  `docs/phases/phase-1.5-report.md`.

### Phase 1.6 — Glassmorphic UI/UX redesign (2026-12-09, version unchanged)

UI-only transformation; no backend, no new dependencies.

- Whole app rebuilt on frosted glass (`lib/shared/widgets/glass/`): three
  variants only — primary (blur σ20), secondary (σ12), floating (σ24) —
  with `GlassMode` full/reduced persisted as `student_os.glass_mode`;
  reduced mode renders the same layout with opaque fills and zero
  `BackdropFilter`. Settings gains a Glass effect switcher.
- All 7 role dashboards rebuilt on glass with their distinct sections;
  glass app bar + navigation bar, dialogs/sheets, search/input fields,
  FAB, status badges, notification tiles, profile cards, metric cards
  with progress rings, chart containers.
- BackdropFilter contract (one scoped blur per surface, inside a
  `RepaintBoundary`, never nested, never full-screen) enforced by tests.
  Glass contrast verified numerically (WCAG 2.2 AA).
- Tests: 87 new (58 widget tests + 7 component goldens + 22 screenshot
  captures); suite is now 214 tests — 212 passed, 2 skipped for
  documented reasons, 0 failed. Golden renders at 360×800 in
  `docs/phases/phase-1.6/screenshots/` (test renders, not device
  screenshots), plus 7 before/after comparisons against Phase 1.5.
- Resolved: Parent dashboard "Fee balance" StatCard overflow — the fix
  landed during Phase 1.5 integration (scale-down `FittedBox`) and is
  verified fixed in 1.6 ("₹18,500.00" renders in full at 360×800).
  Institution Admin dashboard test-font artifact resolved by the redesign
  (renders clean at 360×800 light + dark, now covered by permanent
  screenshot tests).
- Known issues (open): no on-device verification, no TalkBack live check,
  no measured frame times; attendance capture is at 480×800 (test-font
  workaround). (The schedule-golden flake listed here before was fixed in
  `07d6466` via injectable `scheduleNowProvider` — see the correction note
  at the top of this file.)
- Correction: Phase 1.5's true numbers are 94 tests — 92 passed, 2 skipped,
  0 failed (the Phase 1.5 report's §6 table says 91/3; the report itself
  is not edited — see the Phase 1.6 report §1).

### Added (release infrastructure — 2026-12-08)
- GitHub Actions release workflow (`.github/workflows/release-apk.yml`):
  version tags (`v*`) build a release APK and publish it to GitHub
  Releases with SHA-256 verification and install instructions.
- First release: **v0.1.0** — release APK downloadable from the Releases
  page (signed with the debug keystore; proper release signing is a
  later-phase task).
- Repo polish: README with badges, download section, tech stack and
  roadmap; MIT LICENSE; CONTRIBUTING.md; bug-report / feature-request
  issue templates; pull-request template; `setup-java` bumped v4 → v5.
- Debug APK builds automatically on every push to `master`
  (`.github/workflows/android-debug-apk.yml`).

### Added
- Flutter scaffold, Android only (`com.roventis.student_os`), version 0.1.0+1.
- Premium Material 3 design system: explicit light/dark `ColorScheme`s,
  design tokens (midnight navy, off-white, indigo/violet, slate, semantic
  colours), radii 12/16/20/28, 8pt spacing, 48dp touch targets.
- GoRouter navigation with `StatefulShellRoute` bottom nav (Home, Schedule,
  Tasks, AI Tutor, Profile) + pushed routes (Settings, Notifications,
  Attendance marking, Role picker).
- Onboarding (Learn / Organise / Achieve) with Skip and Get started.
- Role picker for all 7 roles; role + onboarding + theme persisted in
  SharedPreferences.
- Role dashboards: Student (attendance ring, classes, assignments, exam
  countdown, streak, AI card, announcements), Faculty (classes with
  attendance-marking shortcut, pending evaluations, class performance),
  Institution Admin (totals, attendance, fee collection, alerts),
  Principal / HOD / Super Admin (admin shell with own header/stats variant),
  Parent (linked student, attendance, fee balance, recent marks).
- Schedule screen with Daily/Weekly toggle over demo timetable.
- Tasks screen: add (validated), toggle, delete with confirmation, "All
  done!" and "No tasks yet" empty states (local state only).
- AI Study Assistant placeholder: canned local replies only, explicit
  "backend not connected" notice, refuses official-record questions.
- Attendance-marking screen: class pick + Present/Absent toggles, local save
  confirmation (no server yet).
- Profile + Settings (theme System/Light/Dark, offline simulation toggle,
  about) + Notifications (loading skeleton, error state with Retry when
  offline, announcement list).
- Shared widgets: AppCard, StatCard, SectionHeader, LoadingSkeleton,
  ErrorState, EmptyState, DemoBanner, OfflineBanner, ResponsiveBody.
- 43 automated tests (unit + widget + responsive), all passing.
- Documentation: README, ARCHITECTURE, DESIGN_SYSTEM, SECURITY,
  DATABASE_DESIGN (planned), API_CONTRACTS (planned),
  DEVELOPMENT_ROADMAP, skill audit, Phase 0/1 reports.

### Fixed during Phase 1
- `FilledButton`/`OutlinedButton` theme used `Size.fromHeight` as
  `minimumSize`, whose infinite width crashed any button placed in a `Row`
  ("BoxConstraints forces an infinite width"). Changed to `Size(0, 48)`.
- `DemoBanner` text overflowed on 360dp screens; label wrapped in `Flexible`.
- Add-task dialog disposed its `TextEditingController` while the pop
  animation was still running; dialog now owns its controller.
- Radio `groupValue`/`onChanged` deprecated after Flutter 3.32 — migrated to
  `RadioGroup`.

### Known limitations (Phase 1)
- No backend, no login, no real data — everything is labelled demo data.
- Role permissions are documented, not enforced (backend RBAC is Phase 2).
- Tasks and attendance marking are in-memory only; nothing persists or syncs.
- Offline mode is a manual simulation toggle; no real connectivity check.
- No Drift/SQLite yet (lands in Phase 2/11).
- Debug APK only; no release signing, no Play Store readiness.
