# Changelog — Student OS

All notable changes to this project. Format follows Keep a Changelog.
Versions are `0.1.0+1` (Phase 1) until the first backend-backed release.

## [0.1.0+1] — 2026-12-08 — Phase 1: Mobile Foundation & Design System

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
  suite is now 94 tests — 91 passed, 3 skipped for documented reasons,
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
  captures); suite is now 214 tests — 211 passed, 2 skipped, 1 known
  time-dependent failure (the Phase 1.5 schedule golden fails while a demo
  class is in session, 09:00–12:30, and passes outside those hours — see
  `docs/phases/phase-1.6-report.md` §9). Golden renders at 360×800 in
  `docs/phases/phase-1.6/screenshots/` (test renders, not device
  screenshots), plus 7 before/after comparisons against Phase 1.5.
- Resolved: Parent dashboard "Fee balance" StatCard overflow — the fix
  landed during Phase 1.5 integration (scale-down `FittedBox`) and is
  verified fixed in 1.6 ("₹18,500.00" renders in full at 360×800).
  Institution Admin dashboard test-font artifact resolved by the redesign
  (renders clean at 360×800 light + dark, now covered by permanent
  screenshot tests).
- Known issues (open): schedule golden is time-dependent (report §9);
  no on-device verification, no TalkBack live check, no measured frame
  times; attendance capture is at 480×800 (test-font workaround).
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
