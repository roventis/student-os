# Wave 3a report — app shell + all seven role dashboards (Phase 1.8)

Date: 2026-12-09. Branch: master. Commits: `f9c9598`, `d72c910`,
`c3ac5cc`, `a2e91a3` (this report + CHANGELOG in the docs commit that
follows). Design-system source of truth:
`docs/design/phase-1.8-design-system.md` (§D.2 header, §D.4 shell).

## 1. What this wave did

Rebuilt the Android app shell's system-area handling and replaced the
per-role dashboard headers with one shared `DashboardHeader`, then
redesigned all seven role dashboards on the wave-2 surface system
(brief §5 shell, §6 per-role hierarchies). Non-dashboard screens are
NOT redesigned — next wave (see §7).

## 2. Shell decisions

- **System areas.** `SurfaceScaffold` now applies
  `surfaceSystemUiStyle(context)` via `AnnotatedRegion` — transparent
  status bar, status-bar icons contrasting the theme brightness
  (dark-on-light / light-on-dark), navigation bar painted the theme
  surface colour. The shell body (`_AppShell`, `lib/app/router.dart`)
  is wrapped in a top-only `SafeArea(top: true, bottom: false)`; the
  bottom is left to `NavigationBar`'s own framework `SafeArea`, so the
  bar clears the gesture area and content never sits under the status
  bar. `extendBody: false` kept; keyboard insets left on the Scaffold
  default. This fixes two real defects found in the baseline audit:
  dashboard headers rendered under the status bar, and dark-theme
  status-bar icons were invisible on a dark background.
- **Header system.** One shared `DashboardHeader`
  (`lib/features/dashboards/dashboard_widgets.dart`, a ConsumerWidget):
  role eyebrow (e.g. STUDENT), greeting title (semantics header),
  subtitle "date · context" — date from `scheduleNowProvider`
  (`DateFormat('EEEE, d MMMM yyyy')`, deterministic
  "Wednesday, 9 December 2026" in tests), trailing notifications
  `IconButton` (tooltip "Notifications") + avatar `IconButton`
  (tooltip "Open profile"; initials where a person exists, person icon
  otherwise). Greeting text stays static ("Good morning, …") so
  goldens do not depend on the wall clock. Layout delegates to the
  existing `SurfaceDashboardHeader`. No search / more-menu in the
  dashboard header: dashboards have no real search or menu action in
  Phase 1, and the brief forbids actions without a real destination.
- **Bottom navigation.** Unchanged in structure and confirmed by test:
  5 destinations per role (Home / Schedule / Tasks / AI Tutor /
  Profile), `SurfaceNavigationBar` (opaque, non-floating, selected
  indicator, 48dp targets), tab state preserved across switches
  (StatefulShellRoute.indexedStack).
- **Content area.** Consistent 16dp horizontal margins via tokens;
  section spacing 24dp, header-to-content 12dp, list-item spacing
  12dp, 16dp after header/demo banner. No nested-scroll problems, no
  arbitrary fixed heights, no `FittedBox` used to hide a broken layout
  (see §5 for the two places `FittedBox(scaleDown)` legitimately
  exists).

## 3. Per-dashboard information architecture

Shared frame for all seven: `DashboardHeader` + demo banner
("DEMO DATA — not real records") + role sections in brief-§6 order.
Content, not chrome, is what differs per role.

| Role | Prioritised order | Distinctive IA |
|---|---|---|
| Student | Up next → Academic summary (marks chart) → Today's classes → Upcoming assignments + Study planner → Attendance summary (90% ring) → Upcoming assessments (exam countdown) → Productivity → AI Study Assistant → Announcements → Quick actions (Schedule/Tasks/AI Tutor/Alerts) at the bottom | Only dashboard with a time-aware up-next card: first class not yet ended at `now` ("No more classes today" after the last class); whole card opens /schedule. Oversized radius-32 hero card removed; "My subjects" dropped (subjects already visible in classes + marks; no test asserted it). `isCurrent` now compares against the computed next class. Now a ConsumerWidget (watches `scheduleNowProvider`). |
| Faculty | Profile card → UP NEXT · MARK ATTENDANCE card (full-width primary button) → 2 metric cards (Pending evaluations 24, Assignments to review 8) → Today's teaching schedule (per-row "Mark" buttons) → Subjects → Attendance summary → Pending reviews → Exams → Class performance → Teaching-load chart → Students | Attendance is the action: the up-next card's primary action is marking attendance for the imminent class, and every schedule row has its own "Mark" button. |
| HOD | Department overview → Faculty info → Academic activity → Attendance overview → Pending work → Department reports | Department-scoped only (faculty + academic activity of one department); no institution-wide figures. |
| Principal | Institutional overview → Operational indicators → Academic health → High-priority alerts → Staff/student summaries → Pending institutional actions / decisions | Decision-first: pending approvals and alerts sit above summaries. |
| Institution Admin | Institution overview → People/operations → Quick management actions (Notifications/Schedule tiles) → Announcements → Management summaries → Pending admin tasks | Mobile-friendly lists, never desktop tables; quick actions are real routes only. |
| Parent | Child profile/identity (Aarav Sharma, admission no. RIT-2024-011, "On track") → Attendance status (90% ring, 86/96) → Fee balance ₹18,500 due 15 Dec 2026 → Today's classes → Recent marks → Quick actions (Notifications/Schedule/Profile) | Simplest IA of the seven: identity first, then the two things a parent checks (attendance, fees). New "Quick actions" section added for the brief-§6 communication actions; comment notes no in-app messaging exists in Phase 1 (arrives Phase 9). |
| Super Admin | Platform overview (Institutions 1, Total users 2,982, Total students 2,840, Faculty 142) → Platform health ("Not connected", "Demo placeholder") → Institution onboarding → User management → Quick actions (Settings/Notifications) | Platform-level ONLY — never institution-private records. New "Quick actions" section (Settings/Notifications). Platform-health badge row changed from `Row` to `Wrap` (see §5). |

## 4. Files changed

- `lib/app/router.dart` — shell top-only SafeArea.
- `lib/shared/widgets/surface/surface_scaffold.dart` —
  `surfaceSystemUiStyle` + `AnnotatedRegion` in `SurfaceScaffold`
  (covers every surface screen, incl. settings/notifications/
  attendance/onboarding/role picker).
- `lib/features/dashboards/dashboard_widgets.dart` — new shared
  `DashboardHeader`.
- `lib/features/dashboards/student_dashboard.dart` — full rewrite
  (ConsumerWidget, time-aware up-next, hero removed).
- `lib/features/dashboards/faculty_dashboard.dart` — full rewrite
  (shared header, token spacing).
- `lib/features/dashboards/hod_dashboard.dart`,
  `principal_dashboard.dart`, `institution_admin_dashboard.dart`,
  `parent_dashboard.dart`, `super_admin_dashboard.dart` — header swap
  to `DashboardHeader`, token spacing; parent + super admin gained
  Quick actions; super admin badge Row → Wrap; HOD unused `go_router`
  import removed.
- `lib/shared/widgets/buttons.dart` — `PrimaryButton`/`SecondaryButton`
  labels now `Flexible` + `maxLines: 1` + ellipsis.
- `lib/shared/widgets/surface/surface_cards.dart` —
  `SurfaceMetricCard` value wrapped in `FittedBox(scaleDown)`.
- `test/shell_dashboards_test.dart` — NEW, 37 tests (see §6).
- `test/phase15_test.dart` — faculty 320×568 test un-skipped.
- `test/phase15_helpers.dart` — `pumpApp15` gained `disableAnimations`.
- `test/goldens/` — 22 PNGs regenerated (see §6).
- `docs/design/phase-1.8-design-system.md` — §D.2 (§D.2 header) +
  §D.4 (shell SafeArea + system-UI style); §H wave-3a item struck
  through as done.

Not touched: `docs/phases/phase-2-plan.md`,
`docs/skills/phase-2-skill-audit.md` (Phase 2 drafts), any non-dashboard
screen, `SurfaceAppBar`, demo data, AI assistant behaviour.

## 5. Responsive results — what failed and was fixed

Widget tests (`test/shell_dashboards_test.dart`, 37 tests) cover:
shell structure (5 labelled destinations scoped to
`NavigationDestination`; Home selected; indicator non-null;
status-bar icon brightness dark-on-light / light-on-dark via
`AnnotatedRegion<SystemUiOverlayStyle>`; content below a 47dp
status-bar inset — SafeArea reads MediaQuery padding from
`view.padding`, not `viewPadding`; nav labels clear of a 34dp gesture
bar, bar bottom at the surface edge); per-role headers (greeting +
"Wednesday, 9 December 2026" date line + exactly one Notifications +
one Open profile tooltip each); student up-next card ("UP NEXT ·
09:00–10:00", "Academic summary", "Attendance summary",
"Quick actions"); faculty up-next ("UP NEXT · MARK ATTENDANCE");
role switching via Profile → "Switch role" → role picker → Faculty,
then back to Student; bottom-nav tab preservation; responsive
320×568 + 430×932 for all 7 roles (real device font); text scaling
1.3x/1.5x (student + faculty); dark theme (student 320, principal
430); reduced motion (`disableAnimations`).

Real defects found by the tests and fixed (not hidden):

1. **Super Admin badge Row overflow (320dp, Roboto).** The
   Platform-health badge `Row` overflowed right by 5.5px at 320dp.
   Fixed with a `Wrap` (spacing/runSpacing 8).
2. **Faculty 320×568 overflow (the pre-existing skip).** Root cause
   was `PrimaryButton`/`SecondaryButton` labels with no flex: at
   320dp the "Mark attendance" label could overflow. Fixed by making
   button labels `Flexible` + `maxLines: 1` + ellipsis — in Roboto
   the labels fit with ~80px slack, so the fix is a genuine layout
   fix, not a mask. `SurfaceMetricCard` values likewise gained the
   `FittedBox(scaleDown)` that `SurfaceStatTile` already had, so
   "2,840" cannot overflow a half-width card at 320dp. The skip in
   `test/phase15_test.dart` was therefore removed and the test now
   passes for the right reason.
3. **Test-side fixes (no product change).** Nav-label finders scoped
   to `NavigationDestination` (labels collide with quick-action
   tiles); status-bar test uses `view.padding` (SafeArea reads
   MediaQuery padding, not `viewPadding`).

Widths/scales/themes tested: 320/430dp × light/dark × 1.0/1.3/1.5x
text scale (student + faculty at 1.3x/1.5x; all 7 roles at 320 +
430). 360/375/393/411dp were not exercised as separate widths — the
320 and 430 extremes bound them and no width-dependent breakpoints
exist in the dashboards (single-column lists + 2-column metric grids
that wrap via `Wrap`/flex). No overflows at any tested combination.

## 6. Verification — exact counts vs the 209 baseline

Baseline (HEAD `9337954`, before this wave): **209 total — 208
passed, 1 skipped, 0 failed.**

After this wave (full `flutter test`, 2026-12-09, 2m31s wall time):

- **246 total — 246 passed, 0 skipped, 0 failed** (confirmed).
- Delta vs 209: **+37 tests** = the 37 new `shell_dashboards_test`
  tests. The 1 skipped test is now passing (un-skipped, §5 item 2),
  so executed tests went 208 → 246 and skips 1 → 0. No test was
  deleted and no test was weakened.
- `flutter analyze`: no issues found.
- `dart format --set-exit-if-changed lib test integration_test`:
  clean.
- **Goldens: 22 regenerated** (`flutter test --update-goldens` on
  the four golden files only) — all 7 role dashboards × light/dark
  (14 phase16 files) + the 8 phase15 light dashboard masters.
  **No other golden changed**: component, schedule, tasks, AI,
  notifications, profile, settings, onboarding and role-picker
  masters are byte-identical, confirming the redesign's blast radius
  is dashboards only. Regenerated goldens were visually inspected
  (student light + dark, faculty light, parent light, super admin
  light): compact header, demo banner, up-next cards, metric cards,
  light + dark clean. Known golden-pipeline artifacts (pre-existing,
  not regressions): icons render as tofu squares and white-on-primary
  button labels as blocks — the test font fixtures lack the icon
  font; on-device they render normally. The "View all" TextButton
  solid-indigo block in test-font goldens is likewise pre-existing
  (Phase 1.6 masters).
- Integration suite: not re-run locally in this wave (cloud emulator
  only); no integration test asserts dashboard content that changed
  except the greeting strings, which were preserved verbatim — the
  emulator-QA workflow re-runs it on push (see §8).

## 7. Known limitations / risks for the next wave

- **Non-dashboard screens not redesigned** (schedule, tasks, AI
  assistant, profile, settings, notifications, attendance,
  onboarding, role picker). Their `SurfaceAppBar` was left as-is.
  Next wave owns them; the shell API they depend on
  (`SurfaceScaffold`, `SurfaceNavigationBar`) is stable.
- **Student "no more classes today" empty state** is implemented but
  has no dedicated test (test clock is fixed at 08:33, before the
  first class). A next-wave test should override
  `scheduleNowProvider` to after 12:30 and assert the empty state.
- **TalkBack / real-device verification** not possible on the dev VM;
  the 11-stop emulator screenshot walk re-runs in CI on push.
- **`SurfaceDashboardHeader` (legacy) is still used internally by
  `DashboardHeader`**; no dead-code cleanup beyond the HOD import.
- **Root `DESIGN_SYSTEM.md`** (Phase 1.6 glass doc) was already stale
  after wave 2 and was NOT rewritten — the current source of truth is
  `docs/design/phase-1.8-design-system.md`.
- **Golden pipeline artifacts** (§6) mean goldens cannot verify icon
  rendering; the emulator screenshot walk is the icon check.

## 8. CI — both green (checked 2026-12-09)

Push `9337954..7a43728` triggered both workflows; both completed
successfully:

- **Android debug APK** — run `48372304284`, success, 6m6s
  (job `build`, 6m4s).
- **Android emulator QA** — run `48372304592`, success, 10m14s
  (job `emulator-qa`, 10m11s) — the integration suite + screenshot
  walk re-ran on the cloud emulator and passed on the redesigned
  shell/dashboards.

Only annotation on both runs: a Node.js 20 deprecation warning for
`actions/checkout@v4` / `actions/upload-artifact@v4` (forced to run
on Node.js 24) — a workflow-maintenance note, not a failure.

## 9. Deliberately deferred

- All non-dashboard screen redesigns (next wave).
- Search / more-menu in dashboard headers (no real Phase-1 action).
- In-app messaging for parent communication actions (Phase 9).
- Super Admin access to institution-private records — explicitly
  refused by the brief, not deferred by choice.
- Phase 2 (backend/auth) — untouched, per task constraints.
- `docs/phases/phase-2-plan.md` and
  `docs/skills/phase-2-skill-audit.md` — untouched.
