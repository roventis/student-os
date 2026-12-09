# Phase 1.6 Report — Complete Glassmorphic UI/UX Redesign

**Date:** 2026-12-09 · **Version:** 0.1.0+1 (unchanged) · **Status: complete — full suite green (212 passed, 2 skipped, 0 failed); the pre-existing schedule time flake from §9 was fixed by making the schedule clock injectable (see §9)**

Phase 1.6 rebuilt the whole app surface on frosted glass: every screen and
dashboard now renders on `GlassSurface` panels with scoped backdrop blur,
while keeping every flow, string, and behaviour from Phase 1.5. UI only —
no backend, no new dependencies, no `lib/` redesign in the test/docs work
(this report covers the final build step: regression tests, screenshots,
documentation). The design and screen work landed in commits `b81cf06`
through `e062ecb`; this report covers the verification work on top of them.

## 1. Resolved test baseline (Phase 1.5 numbers, corrected)

Phase 1.5's true numbers were **94 tests — 92 passed, 2 skipped, 0 failed**.
The Phase 1.5 report's §6 table summed to 91/3 because it still counted the
parent-dashboard skip that was fixed mid-phase; its summary (92/2) was
correct. The Phase 1.5 report itself is **not edited** — this section is the
record of the resolution.

Two other stale counts were found and corrected while writing this phase's
docs (not the 1.5 report):

- `README.md`'s status block and Phase 1.5 table said "91 passed, 3 skipped".
  Corrected to 92/2 in the same edit that adds the Phase 1.6 section.
- The coordinator brief for this phase said the baseline suite was "125 passed,
  2 skipped, 0 failed (126 total)". The per-file counts sum to **127 total**
  (125 + 2), so 126 was an arithmetic slip in the brief; 127 is the true
  baseline total, verified by the full-suite run at the start of this work.
- `CHANGELOG.md`'s Phase 1.5 entry still says "91 passed, 3 skipped" — left
  untouched as a historical record; the correction is recorded here and in
  the Phase 1.6 entry.

## 2. What changed per role / screen

The whole app was rebuilt on the glass system (`lib/shared/widgets/glass/`,
`DESIGN_SYSTEM.md` §2). Nothing moved: same screens, same navigation, same
flows, same strings. What changed is the surface treatment:

| Area | Phase 1.5 | Phase 1.6 |
|---|---|---|
| Cards, panels, tiles | Flat solid cards | Frosted `GlassSurface` panels (blur + tint + hairline border + soft shadow) over a gradient background with decorative orbs |
| Dashboards (all 7) | Flat metric cards, plain section headers | `GlassMetricCard` with animated progress rings, `GlassChartContainer`, glass section headers; each role keeps its own distinct sections (see below) |
| Navigation | Standard bottom nav | `GlassNavigationBar` (floating variant) |
| App bars | Standard app bar | `GlassAppBar` |
| Dialogs & sheets | Material dialogs / bottom sheet | `GlassDialog`, `GlassBottomSheet` (floating variant) |
| Inputs | Material fields | `GlassSearchField`, `GlassInputField` |
| FAB | Standard FAB | `GlassFloatingActionButton` (floating variant) |
| Badges, notifications, profile | Flat chips/cards | `GlassStatusBadge`, `GlassNotificationTile`, `GlassProfileCard` |
| Settings | Theme + offline controls | Same controls plus a **Glass effect** switcher (Full glass / Reduced blur) |
| Reduced mode | — (did not exist) | `GlassMode.reduced`: identical layout, opaque fills, **zero** `BackdropFilter` anywhere — a rendering-cost choice, independent of reduced motion |

Role dashboards keep their distinct sections (all pinned by tests):

| Role | Distinct section |
|---|---|
| Student | Today's classes |
| Faculty | Today's teaching schedule |
| Institution Admin | Institution overview |
| Principal | Pending institutional actions |
| HOD | Faculty assignments |
| Super Admin | Platform health |
| Parent | Recent marks |

## 3. Glass tokens, components, motion

Source of truth: `DESIGN_SYSTEM.md` §1–2. Three variants, and only three —
no screen invents a fourth blur/alpha combination.

| Variant | Use | Dark fill | Light fill | Blur σ | Border (dark / light) | Shadow |
|---|---|---|---|---|---|---|
| `primary` | Prominent dashboard panels, hero cards | `#141D38` @ 0.62 | white @ 0.62 | 20 | white 0.20 / white 0.75 | 24 blur, y 8 |
| `secondary` | Smaller info cards, tiles, list rows | `#141D38` @ 0.45 | white @ 0.45 | 12 | white 0.14 / white 0.60 | 16 blur, y 4 |
| `floating` | Navigation, dialogs, sheets, FABs | `#182242` @ 0.72 | white @ 0.78 | 24 | white 0.26 / white 0.90 | 32 blur, y 12 |

Glass library (`lib/shared/widgets/glass/glass.dart`): `GlassSurface` /
variants, `GlassCard` / `GlassPanel`, `GlassMetricCard`, `GlassChartContainer`,
`GlassStatusBadge`, `GlassProgressIndicator` (linear + circular ring),
`GlassNotificationTile`, `GlassProfileCard`, `GlassAppBar`,
`GlassNavigationBar`, `GlassDialog` / `GlassBottomSheet`, `GlassSearchField` /
`GlassInputField`, `GlassFloatingActionButton`. Glass mode is
`GlassMode.full | reduced` via `lib/core/providers/glass_provider.dart`,
persisted in SharedPreferences under `student_os.glass_mode` and read by the
app root, which installs a `GlassModeScope` above the router.

Motion is unchanged from Phase 1.5 (`AppMotion`): micro 140ms, press 160ms,
card 240ms, screen 280ms, onboarding 350ms, hero 400ms, stagger step 40ms,
stagger total budget 480ms (< 500ms ceiling). Reduced motion
(`MediaQuery.disableAnimations`, via `motionEnabled`) is separate from
reduced blur: motion gates entrance animation, blur gates rendering cost.
Every entrance checks `motionEnabled` and skips to its final state when false.

## 4. Performance notes

- **BackdropFilter contract** (`DESIGN_SYSTEM.md` §2): one scoped blur per
  glass surface — the filter applies to that surface only, never full-screen,
  never leaking. The filter sits inside a `RepaintBoundary`, so repaints of
  the blurred content do not repaint the background. Glass surfaces are
  **never nested**: a glass widget that needs an inner glass element uses a
  flat tint instead. The contract is enforced by tests
  (`test/glass_test.dart`, `test/phase16_test.dart`: reduced mode asserts
  zero `BackdropFilter` in the tree; full mode asserts blur is present).
- **Unmeasured on device — honest caveat.** There is no emulator or device
  on this VM and no Gradle build can run here (JVM loopback broken), so no
  frame times, no jank measurement, and no blur-cost measurement on a real
  phone exist for this phase. The contract above is a design rule verified
  statically and by widget tests, not a measured performance result. The
  first on-device run (Phase 2 or a device pass) should measure scroll and
  transition frame times on a low-end phone and revisit the blur radii if
  they regress.
- No new dependencies were added. No backend, no network calls, no new
  assets beyond the test font loader already in use.

## 5. Accessibility

Contrast is verified numerically, not by eye: `test/glass_contrast_test.dart`
computes every ratio below from the theme tokens (`DESIGN_SYSTEM.md` §1e,
WCAG 2.2 AA — 4.5:1 normal text, 3:1 large text and non-text). Headline
numbers:

| Pair | Ratio |
|---|---|
| Primary text, light: slate 900 on white / on ivory | 17.85:1 / 16.10:1 |
| Primary text, dark: `#F4F6FF` on `#101A35` / on `#080D20` | 15.95:1 / 17.89:1 |
| Secondary text, light: slate 600 on white / on ivory | 7.58:1 / 6.83:1 |
| Secondary text, dark: `#A5B0CB` on `#101A35` / on `#080D20` | 7.92:1 / 8.88:1 |
| Disabled text, light / dark on surface | 4.76:1 / 6.71:1 |
| `outlineStrong` boundary, light / dark on surface | 4.76:1 / 6.71:1 |

Effective glass-surface contrast (fill after blur over the gradient, primary
text / secondary text / primary accent):

| Surface | Primary | Secondary | Accent |
|---|---|---|---|
| Dark primary `#222656` | 13.16:1 | 6.54:1 | 4.12:1 |
| Dark secondary `#282B63` | 12.05:1 | 5.99:1 | 3.77:1 |
| Dark floating `#212855` | 12.99:1 | 6.45:1 | 4.07:1 |
| Dark fallback (reduced) `#141D38` | 15.42:1 | 7.66:1 | 4.83:1 |
| Light primary `#F0EFF8` | 15.65:1 | 6.64:1 | 5.72:1 |
| Light secondary `#EAE7F5` | 14.66:1 | 6.22:1 | 5.36:1 |
| Light floating `#F6F6FB` | 16.57:1 | 7.03:1 | 6.06:1 |
| Light fallback (reduced) `#FFFFFF` | 17.85:1 | 7.58:1 | 6.53:1 |

All pairs clear AA; the "Now" / status accents are icon + text, never colour
alone. Beyond contrast, this phase's tests pin: text scaling at 1.3× without
overflow (faculty, tasks, settings); small screens 320/360/393/412/480dp;
semantics labels on icon-only controls (FAB "Add task", delete tooltips,
section headers exposed as semantics headers, role-picker labels); reduced
blur and reduced motion as independent settings. **Not verified:** no live
TalkBack pass exists (no device on this VM) — the semantics assertions are
widget-level only.

## 6. Tests — exact counts

Full suite, run 2026-12-09 ~09:20 UTC (inside the former demo class-hours
failure window — see §9): **212 passed, 2 skipped, 0 failed, 214 total.**
Baseline at the start of this work was 125 passed, 2 skipped, 0 failed
(127 total); this phase adds **87 tests**.

| File | Passed | Skipped | Failed | Total |
|---|---|---|---|---|
| `test/academic_calc_test.dart` | 9 | 0 | 0 | 9 |
| `test/app_test.dart` | 24 | 0 | 0 | 24 |
| `test/glass_contrast_test.dart` | 7 | 0 | 0 | 7 |
| `test/glass_test.dart` | 25 | 0 | 0 | 25 |
| `test/phase15_goldens_test.dart` | 5 | 0 | 0 | 5 |
| `test/phase15_screenshots_test.dart` | 10 | 1 | 0 | 11 |
| `test/phase15_test.dart` | 35 | 1 | 0 | 36 |
| `test/phase16_goldens_test.dart` | 7 | 0 | 0 | 7 |
| `test/phase16_screenshots_test.dart` | 22 | 0 | 0 | 22 |
| `test/phase16_test.dart` | 58 | 0 | 0 | 58 |
| `test/theme_demo_data_test.dart` | 10 | 0 | 0 | 10 |
| **Total** | **212** | **2** | **0** | **214** |

The 2 skips are the pre-existing test-font artifacts (faculty
320×568, institution-admin screenshot in Phase 1.5 — the latter is now
resolved, see §7).

New in this phase (87 tests):

- **`test/phase16_test.dart` — 58 widget tests.** Glass variants (all 3 ×
  full/reduced, material recipes, per-variant cards, `GlassScaffold` alone
  paints no blur); glass in the app (full-mode blur present; reduced-mode
  zero blur with all sections; all 7 dashboards in reduced mode; dark theme
  for the 5 roles Phase 1.5 didn't cover in dark; system theme; Settings
  glass toggle changes the render; institution-admin 360×800 regression
  test); navigation across all 5 tabs; onboarding flow (incl. Skip);
  schedule daily/weekly switching both ways; tasks (add, toggle, delete
  with confirmation, filter sheet, **All-done regression test** — see §7,
  empty-name validation, High-priority filter, filter Reset,
  swipe-to-delete); attendance (partial save 5/6, toggle-twice restores 6);
  settings (all controls, theme→Light immediate, offline toggle shows/hides
  banner); text scaling 1.3×; responsive sizes; dialogs/sheets; semantics;
  loading/empty/error states (AI greeting, offline banner, notifications
  load online).
- **`test/phase16_goldens_test.dart` — 7 component goldens.**
  `phase16_glass_card_primary/secondary/floating`,
  `phase16_glass_metric_card`, `phase16_glass_status_badges`,
  `phase16_glass_progress_ring`, `phase16_glass_dialog` — all at 360×800
  DPR 3.0 with the Roboto test font.
- **`test/phase16_screenshots_test.dart` — 22 screen captures.** All 17
  brief items except schedule (see §9 — deliberately not pinned) plus dark
  variants for the other six dashboards. All pass, with and without
  `--update-goldens`.

`flutter analyze` is clean (0 issues). `dart format` clean on all changed
files. No existing test was weakened, deleted, or skipped; the only test
removed from the plan is the new schedule golden, which was never committed
(§9).

Probe findings recorded for future test work (all fixed in the tests, no
`lib/` change):

- A second `pumpWidget` in the same test does **not** swap a `ProviderScope`
  override — the first override instance persists. Role/theme loops are one
  `testWidgets` per role. (This also explains why the Phase 1.5
  theme-persistence test passes on re-pump: the mutated notifier instance
  persists, not because the override was re-read.)
- `AnimatedTheme` lerps theme changes: a test must `pumpAndSettle()` after
  each `pumpWidget` or brightness still reads light.
- Onboarding flow: after tapping a role, flush the async navigation with a
  bare `pump()` first, then `pump(1500ms)` + settle — a single long pump
  advances the clock before the navigation's microtasks run, leaving the
  fresh HomeScreen's 600ms skeleton timer pending.
- `GlassFloatingActionButton` exposes its tooltip as the Semantics **label**
  on the inner `GlassSurface` node, not as a tooltip property — assert via
  `find.bySemanticsLabel('Add task')`.
- Priority filter 'High' is ambiguous with the t1 badge in the list behind
  the sheet — use `find.text('High').last`.
- The offline toggle and role-picker 'Student' card sit below the fold at
  the default 800×600 test surface — `ensureVisible` before tapping.
- The daily schedule view always shows the fixed demo timetable
  (`DemoData.todaysClasses` is a const list), so 'Today' renders on any
  day; the 'No classes today' empty state cannot occur with the current
  demo data.

## 7. Defects found and fixed — and artifacts resolved

**No genuine defect was found in `lib/` during this phase's test work, and
no `lib/` file was changed by the test/docs worker.** Three items from Phase
1.5 were resolved or re-classified:

- **All-done tasks regression (pre-existing fix, now pinned).** The brief
  asked for a regression test: when all tasks are done, completed tasks must
  remain visible, toggleable, and deletable. The fix was already in
  `lib/features/tasks/tasks_screen.dart` (celebration header above the list;
  completed tasks stay visible, toggleable, deletable) — the new test in
  `phase16_test.dart` is a pure regression test, no `lib/` change.
- **Institution Admin — test-font artifact RESOLVED by the redesign.** In
  Phase 1.5 its screenshot test was skipped: two quick-action buttons
  overflowed by 85px/20px in the engine test font, and no golden existed.
  The brief assumed the old Phase 1.5 PNG was still in `test/goldens/` and
  asked for a temporary test file to generate the renders. Reality found
  2026-12-09: no old institution-admin PNG existed, and a probe test showed
  the redesigned dashboard renders **cleanly at 360×800 light + dark, zero
  overflow** — the artifact is gone. Deviation from the brief (documented
  here, not hidden): the renders are kept as **permanent, un-skipped**
  screenshot tests in `phase16_screenshots_test.dart`
  (`phase16_institution_admin_dashboard_light/dark.png`, both visually
  inspected) plus a permanent regression test in `phase16_test.dart`. The
  probe test file was deleted; no temp files remain.
- **Attendance — test-font artifact, NOT a genuine defect (no `lib/`
  change).** The screenshot test caught a 44px overflow (Mark-all row) and
  48px overflows (Present/Absent segmented rows) at 360×800. Measured: the
  on-screen test-font widths are 'All present' 143px / 'All absent' 130px
  vs Roboto 68.4px / 63.6px; the Roboto row total is ~247px against 328px
  available (~80px slack). Cause: `TextButton` / `SegmentedButton` labels
  use the theme text style, which the Roboto test wrapper cannot reach.
  Verified clean at 480×800, so the attendance capture is at **480×800 DPR
  3.0** (documented in the screenshots README and in a comment in the
  screenshots test). The probe file was deleted.
- **Parent fee-balance overflow — RESOLVED (was "still open").** The README
  and CHANGELOG said the Parent dashboard "Fee balance" card overflowed by
  ~18px at 360dp on a real device and a `lib/` fix was still open. Both are
  stale: the fix landed during Phase 1.5 integration (StatCard scale-down
  `FittedBox`, per the `phase15_screenshots_test.dart` comment) and is
  verified fixed in 1.6 — `parent_dashboard_light.png` renders "₹18,500.00"
  in full at 360×800 light + dark, no overflow. The README status line is
  corrected; the CHANGELOG 1.5 entry is left as history and the resolution
  is noted in the 1.6 entry.

## 8. Goldens and screenshots inventory

**29 new goldens in `test/goldens/`** (7 component + 22 screens), all
passing:

- Components (`phase16_goldens_test.dart`): `phase16_glass_card_primary.png`,
  `phase16_glass_card_secondary.png`, `phase16_glass_card_floating.png`,
  `phase16_glass_metric_card.png`, `phase16_glass_status_badges.png`,
  `phase16_glass_progress_ring.png`, `phase16_glass_dialog.png`.
- Screens (`phase16_screenshots_test.dart`): `phase16_onboarding_page_1.png`,
  `phase16_role_picker.png`, `phase16_student_dashboard_light.png`,
  `phase16_student_dashboard_dark.png`, `phase16_faculty_dashboard_light.png`,
  `phase16_faculty_dashboard_dark.png`,
  `phase16_institution_admin_dashboard_light.png`,
  `phase16_institution_admin_dashboard_dark.png`,
  `phase16_principal_dashboard_light.png`, `phase16_principal_dashboard_dark.png`,
  `phase16_hod_dashboard_light.png`, `phase16_hod_dashboard_dark.png`,
  `phase16_super_admin_dashboard_light.png`,
  `phase16_super_admin_dashboard_dark.png`,
  `phase16_parent_dashboard_light.png`, `phase16_parent_dashboard_dark.png`,
  `phase16_tasks_light.png`, `phase16_attendance_light.png` (480×800),
  `phase16_ai_assistant_light.png`, `phase16_notifications_light.png`,
  `phase16_profile_light.png`, `phase16_settings_light.png`.
- No new golden for schedule — see §9.

**23 screenshots in `docs/phases/phase-1.6/screenshots/`** (the 22 goldens
above, copied with the `phase16_` prefix stripped, plus `schedule_light.png`
as a one-time capture — §9). All 17 brief items are present, plus dark
variants for the other six dashboards. All are 1080×2400 (360×800 DPR 3.0)
except attendance at 1440×2400 (480×800 DPR 3.0). The folder's `README.md`
states plainly that these are golden-test renders of the actual widgets
with Roboto, **not device screenshots**, lists every file, and documents
the rasterizer quirks (hollow-square icons; button / ListTile / AppBar /
SegmentedButton labels as solid blocks — verified identical in Phase 1.5's
renders; the frost/blur itself renders).

**7 before/after comparisons** (`comparison_*.png`, 2168×2496, built with
Python PIL from the Phase 1.5 renders in `docs/phases/phase-1.5/screenshots/`
and the new 1.6 renders, labelled "Phase 1.5" / "Phase 1.6 — glass"):
`comparison_student_dashboard_light.png`,
`comparison_student_dashboard_dark.png`,
`comparison_faculty_dashboard_light.png`,
`comparison_onboarding_page_1.png`, `comparison_role_picker.png`,
`comparison_schedule_light.png`, `comparison_tasks_light.png`. No mockups
were used. Note: `comparison_schedule_light.png` pairs a no-class 1.5
capture with a 1.6 capture taken while Data Structures was in session, so it
shows the redesign differences *plus* the time-of-day "Now" difference;
that part is not a redesign change (see §9 and the screenshots README).

## 9. Known issue, FIXED: the schedule golden was time-dependent (pre-existing)

**The failure.** `test/phase15_screenshots_test.dart` — `screenshot:
schedule` — failed while a demo class was "in session" and passed
otherwise. The schedule screen marked the current class from the wall
clock (`lib/features/schedule/schedule_screen.dart`, `_isNow` read
`DateTime.now()` against the fixed demo timetable 09:00–10:00, 10:15–11:15,
11:30–12:30). When a class was in session the render gained the "Class in
session" header badge, the "Now" badge, and the current-class accent bar
(which shifts the time column) — a 9.65% pixel diff (250,216 px) against
the golden. The golden (`test/goldens/schedule_light.png`) was captured
2026-12-09 08:33 UTC, before 09:00, in the no-class state. The UI was
correct; the golden was a snapshot of a time-dependent screen.

**The fix (coordinator, 2026-12-09 ~09:20 UTC).** The "now" state is now
injectable instead of regenerating the golden (which would only have moved
the failure window): a new `scheduleNowProvider`
(`lib/core/providers/schedule_provider.dart`, defaults to the device clock
in production), `ScheduleScreen` reads it via `ConsumerState`, and both
test harnesses (`test/phase15_helpers.dart` `pumpApp15` and
`test/test_helpers.dart` `pumpApp`) override it with a fixed Wednesday
2026-12-09 08:33 — before the first demo class, matching the golden's
no-class state. No behaviour change in production; no test weakened,
deleted, or skipped. Full suite re-run inside the former failure window
(09:20 UTC, Data Structures in session by the wall clock): **212 passed,
2 skipped, 0 failed** — the schedule golden passes deterministically.

**Remaining caveat.** The 1.6 schedule screenshot in
`docs/phases/phase-1.6/screenshots/schedule_light.png` is still the
one-time capture from ~09:00 UTC (Data Structures in session) — it shows
the redesign differences *plus* the time-of-day "Now" difference, and the
comparison image built from it carries the same caveat. A schedule pixel
golden may now safely be re-added for Phase 1.6 (the precondition the old
comment named — an injectable clock — is met); it was left out because
the 1.5 golden already pins the screen deterministically.

## 10. Honest limitations

- **No on-device verification.** No emulator or device on this VM; no APK
  build possible here. Every screenshot is a golden-test render, labelled
  as such everywhere it appears. Nothing in this report is a device
  screenshot and none was fabricated.
- **No TalkBack live check.** Semantics are asserted at widget level only.
- **No measured frame times.** Blur cost is governed by the BackdropFilter
  contract (§4), not measured. First on-device run should measure it.
- **Test-rasterizer quirks.** Icons render as hollow squares and some
  button labels as solid blocks in golden renders (same as Phase 1.5);
  layout and text are what the goldens actually verify.
- **Schedule golden flake** (§9) — **fixed**: the schedule clock is now
  injectable (`scheduleNowProvider`, fixed Wednesday 08:33 in tests); the
  suite is green at any hour.
- **Attendance capture at 480×800** (§7) — a test-font workaround, not a
  device-size claim.

## 11. Acceptance-gate checklist

| Gate | Result |
|---|---|
| UI only, no Phase 2 / backend | ✅ — no backend, no new dependencies, version unchanged |
| No `lib/` redesign by the test/docs worker | ✅ — zero `lib/` changes in this step |
| `flutter analyze` clean | ✅ — 0 issues (2 info-level unnecessary imports found and removed during verification) |
| `dart format` clean | ✅ |
| Full suite | ✅ — 212 passed / 2 skipped / 0 failed (214) at ~09:20 UTC, inside the former class-hours failure window; the schedule flake is fixed (§9) |
| No existing test weakened / deleted / skipped | ✅ — the only removal is a new schedule golden that was never committed |
| All-done tasks regression test | ✅ — `phase16_test.dart` |
| All 7 dashboards render with distinct sections | ✅ — light + dark, full + reduced |
| Screenshots: all 17 brief items + 6 extra dark dashboards | ✅ — 23 files + README |
| Before/after comparisons | ✅ — 7 composites, labelled, no mockups |
| Docs: report + README + CHANGELOG | ✅ — this file; README §Phase 1.6 + corrected 1.5 numbers; CHANGELOG 1.6 entry |
| No `test/failures/` artifacts committed | ✅ — deleted before committing (re-check at commit time) |
| Committed locally, **not pushed** | ✅ — see below |

## 12. Files changed

- `test/phase16_test.dart` (new, 58 tests)
- `test/phase16_goldens_test.dart` (new, 7 tests)
- `test/phase16_screenshots_test.dart` (new, 22 tests)
- `test/goldens/phase16_*.png` (new, 29 files)
- `docs/phases/phase-1.6/screenshots/` (new, 23 PNGs + `README.md`)
- `docs/phases/phase-1.6/screenshots/comparison_*.png` (new, 7 files)
- `docs/phases/phase-1.6-report.md` (new, this file)
- `README.md` (Phase 1.6 section + corrected Phase 1.5 numbers)
- `CHANGELOG.md` (Phase 1.6 entry)

## Correction (2026-12-09, Phase 1.7) — appended, original text untouched

- **Institution-admin screenshot skip removed.** The 2 skips recorded in
  this report (faculty dashboard at 320×568; institution-admin dashboard
  screenshot) are no longer both current. Phase 1.7 verified by
  replication that the institution-admin dashboard pumps with zero
  exceptions in both the engine test font and the Roboto fixtures (Phase
  1.6 replaced the overflowing `SecondaryButton`s with
  `GlassQuickActionTile`s), removed the skip, and generated the golden
  fresh (`test/goldens/institution_admin_dashboard_light.png`). Suite is
  now **214 tests — 213 passed, 1 skipped, 0 failed**. The remaining
  skip (faculty dashboard at 320×568) is still a justified test-font
  artifact — see `TESTING.md`.
- **CHANGELOG correction applied in Phase 1.7.** The note in §1 above
  saying the CHANGELOG's Phase 1.5 entry ("91 passed, 3 skipped") was
  left untouched is now superseded: Phase 1.7 corrected the CHANGELOG's
  stale counts in place with a dated note (living document, not a
  historical test report). The Phase 1.5 report itself remains unedited.
