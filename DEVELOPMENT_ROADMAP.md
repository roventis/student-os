# DEVELOPMENT_ROADMAP.md — Student OS

Phases are sequential gates: a phase starts only when the previous one
meets its acceptance criteria (build + tests + docs + review).

## Phase 0 — Discovery & Architecture ✅ COMPLETE (2026-12-08)

- Toolchain verified: Flutter 3.35.7 / Dart 3.9.2, OpenJDK 17.0.21.1,
  Android SDK 34.0.0.
- Skills inspected and selected (see `docs/skills/skill-audit.md`).
- Architecture, entities, permission matrix, plan, risks documented.
- Report: `docs/phases/phase-0-report.md`.

## Phase 1 — Mobile Foundation & Design System ✅ COMPLETE (2026-12-08)

- Android-only Flutter scaffold, premium M3 design system (light/dark),
  reusable components, GoRouter navigation, onboarding, 7-role picker,
  role dashboards (demo data), schedule, tasks, AI placeholder, profile,
  settings, notifications, attendance-marking UI.
- 43 tests passing, `flutter analyze` clean, debug APK built.
- Report: `docs/phases/phase-1-report.md`.

## Phase 1.5 — Premium Mobile UI/UX ✅ COMPLETE (2026-12-08)

- Whole UI rebuilt on a shared component system (tokens, typography,
  spacing, radii, motion); 7 genuinely distinct role dashboards; all
  screens redesigned; reduced-motion support; contrast verified (WCAG 2.2
  AA).
- 94 tests — 92 passed, 2 skipped (documented test-font artifacts),
  0 failed; `flutter analyze` clean; debug APK built via CI.
- Report: `docs/phases/phase-1.5-report.md`. Skill audit:
  `docs/skills/phase-1.5-skill-audit.md`.

## Phase 1.6 — Glassmorphic UI/UX Redesign ✅ COMPLETE (2026-12-09)

- Whole UI rebuilt on frosted glass (3 variants, σ20/σ12/σ24); dark glass
  showcase + separately designed light glass; reduced-blur/opaque fallback
  with persisted `GlassMode`; Flutter-native charts; All-done task quirk
  fixed; schedule-golden flake fixed via injectable `scheduleNowProvider`.
- 214 tests — 212 passed, 2 skipped, 0 failed; `flutter analyze` clean;
  debug APK built via CI.
- Report: `docs/phases/phase-1.6-report.md`. Skill audit:
  `docs/skills/phase-1.6-skill-audit.md`.

## Phase 1.7 — Android Release Integration + GitHub Publication ✅ COMPLETE (2026-12-09)

- Phase 1.6 verified published (local == remote at `07d6466`); CI now
  enforces `dart format`; stale institution-admin test skip removed
  (suite 214 tests — 213 passed, 1 skipped, 0 failed); test audit with
  resolved baselines; owner device-verification checklist (device QA NOT
  TESTED — no device on the build VM); discoverability baseline + prepared
  assets (social preview, showcase clip, announcement, share copy).
- Report: `docs/phases/phase-1.7-report.md`. Skill audit:
  `docs/skills/phase-1.7-skill-audit.md`.

### Emulator QA — verification capability supporting Phase 1.7 acceptance (added 2026-12-09)

Cloud emulator QA is QA infrastructure for the Phase 1.7 acceptance
gate, **not** a new phase and **not** Phase 2 work. It adds a third
evidence stream alongside the widget/golden suite and the owner's
physical-phone checklist: `.github/workflows/android-emulator-qa.yml`
runs the 28 integration tests in `integration_test/app_test.dart` and
the 12-stop screenshot walk in `integration_test/screenshots_test.dart`
on a cloud emulator (API 36 x86_64, Pixel 6), installs and launches the
exact debug APK built in the same run, checks `logcat` for a startup
crash, and uploads the APK, screenshots, and `logcat` as artifacts.
First green run #48326381633 (2026-12-09) — results in
`docs/phases/emulator-qa-report.md`.
Local emulator runs remain impossible (no KVM on the dev VM), and cloud
emulator QA does **not** replace real-phone testing, TalkBack, or
real-device performance measurement — the owner's checklist in
`docs/phases/phase-1.7/device-verification.md` stays open. See
`TESTING.md` for the integration-test section and the screenshot
mechanism caveat.

## Phase 1.8 — Complete Professional UI/UX Redesign ("Calm Academic Premium") ✅ COMPLETE (2026-12-09)

- Wave 2: surface design system + glass removal (opaque surfaces,
  verified contrast, zero `BackdropFilter` enforced by test).
- Wave 3a: app shell + all seven role dashboards redesigned (246 tests).
- Wave 3b: all remaining screens rebuilt + global search + dashboard
  personalization (Student + Faculty) + advanced filters + rebuilt
  Settings; legacy dialogs deleted (290 tests).
- Wave 4 (final QA): 12 new 320dp/1.5×-text tests found and fixed 7
  responsive defects; emulator-QA APK renamed from `*-glassmorphic-*`
  to `StudentOS-0.1.0-surface-debug`; emulator QA re-run with a 12-stop
  screenshot walk; debug APK verified (302 tests: 302 passed, 0
  skipped, 0 failed; `flutter analyze` clean).
- Reports: `docs/phases/phase-1.8/wave-3a-report.md`,
  `docs/phases/phase-1.8/wave-3b-report.md`,
  `docs/phases/phase-1.8-ui-redesign-report.md`; visual review log
  `docs/design/phase-1.8-review.md`; design system
  `docs/design/phase-1.8-design-system.md`.
- Physical-device acceptance is **PENDING OWNER ACTION**: Phase 1.7
  device acceptance FAILED on visual quality (owner's phone verdict,
  2026-12-09) and this redesign is the response — the owner must
  confirm the new version on his phone
  (`docs/phases/phase-1.7/device-verification.md`). TalkBack and
  real-device performance remain NOT TESTED.

## Permanent rule — GitHub update at the end of every phase (Stage 10)

At the end of each phase: update source, docs, README/CHANGELOG where
necessary, DEVELOPMENT_ROADMAP, screenshots, tests, and the phase report;
run formatting, analysis and tests; build the APK through CI; commit;
push to GitHub; verify the pushed commit, GitHub Actions, and the
artifact/download link; report remaining issues. **No phase is fully
published if its changes exist only locally.** If a push or CI run fails:
diagnose, do not claim publication, preserve local work, report the exact
blocker. Never force-push. This rule is permanent for Student OS.

## Phase 2 — Authentication & User Management (NEXT — NOT STARTED)

- FastAPI + PostgreSQL backend, Alembic migrations, JWT + refresh rotation.
- Login, invitation/registration, forgot password, secure sessions.
- RBAC enforced server-side; tenant isolation; user profiles; institution
  joining workflow. Mobile: Dio client, secure token storage, auth screens.
- Acceptance: login flow end-to-end against the real backend; a student
  role demonstrably cannot call admin endpoints (403).

## Phase 3 — Institution & Student Management

- Institutions, departments, courses, classes, subjects, academic years.
- Student admission/enrollment, faculty records, documents, announcements.

## Phase 4 — Faculty, Timetable & Attendance

- Timetable with conflict detection; fast attendance marking (real API);
  leave workflow; low-attendance warnings.

## Phase 5 — Assignments, Examinations & Results

- Assignment creation/submission; marks entry; configurable grading
  scales; result publication; downloadable reports.

## Phase 6 — Fees & Financial Records

- Fee structures, installments, payment history, receipts, reminders,
  scholarships/concessions. Gateway behind an isolated interface; no card
  data stored.

## Phase 7 — Student Productivity

- Tasks, notes, study planner, flashcards, quizzes, Pomodoro, goals,
  analytics — device-first with sync.

## Phase 8 — AI Study Assistant

- Provider-independent server-side AI layer; explain/summarise/questions/
  flashcards/revision plans; verified-vs-generated labelling; usage limits.

## Phase 9 — Parent Access & Communication

- Parent linking + verification; linked-student-only views; messaging and
  notices.

## Phase 10 — Analytics & Reports

- Institution/faculty/student analytics; exportable reports.

## Phase 11 — Security, Offline Sync & Performance

- Audit pass, Drift/SQLite offline store, sync queue with explicit
  conflict resolution, performance profiling on low-end devices.

## Phase 12 — Final Android Release

- Release signing, R8, Play listing assets, release testing, staged rollout.
