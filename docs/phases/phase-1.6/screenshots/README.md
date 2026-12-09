# Screenshots — Phase 1.6

**Read this first: these are NOT screenshots from a running build on a
device.** They are golden-test renders of the actual widgets, produced by
`test/phase16_goldens_test.dart` and `test/phase16_screenshots_test.dart`
(`matchesGoldenFile`, stored under `test/goldens/` with a `phase16_`
prefix and copied here). Each image is a real render of the real screen
at phone size — 360×800 logical, devicePixelRatio 3.0 — with the Roboto
device font loaded from `test/fixtures/`. No emulator or device exists on
this VM, so on-device screenshots from the APK remain an open item for
the user to capture.

## What is here (23 images + 7 comparisons)

| File | Screen |
|---|---|
| `onboarding_page_1.png` | Onboarding page 1 (Learn) |
| `role_picker.png` | Role picker (all 7 roles) |
| `student_dashboard_light.png` | Student dashboard, light theme |
| `student_dashboard_dark.png` | Student dashboard, dark theme |
| `faculty_dashboard_light.png` | Faculty dashboard, light theme |
| `faculty_dashboard_dark.png` | Faculty dashboard, dark theme |
| `institution_admin_dashboard_light.png` | Institution Admin dashboard, light theme |
| `institution_admin_dashboard_dark.png` | Institution Admin dashboard, dark theme |
| `principal_dashboard_light.png` | Principal dashboard, light theme |
| `principal_dashboard_dark.png` | Principal dashboard, dark theme |
| `hod_dashboard_light.png` | HOD dashboard, light theme |
| `hod_dashboard_dark.png` | HOD dashboard, dark theme |
| `super_admin_dashboard_light.png` | Super Admin dashboard, light theme |
| `super_admin_dashboard_dark.png` | Super Admin dashboard, dark theme |
| `parent_dashboard_light.png` | Parent dashboard, light theme |
| `parent_dashboard_dark.png` | Parent dashboard, dark theme |
| `schedule_light.png` | Schedule, light theme — one-time capture, see note below |
| `tasks_light.png` | Tasks, light theme |
| `attendance_light.png` | Attendance marking (class selected, student list), light theme — 480×800, see note below |
| `ai_assistant_light.png` | AI assistant, light theme |
| `notifications_light.png` | Notifications, light theme |
| `profile_light.png` | Profile, light theme |
| `settings_light.png` | Settings, light theme |

Before/after comparisons against the Phase 1.5 renders (left: Phase 1.5,
right: Phase 1.6, labels baked into the image):

| File | Screens |
|---|---|
| `comparison_student_dashboard_light.png` | Student dashboard, light |
| `comparison_student_dashboard_dark.png` | Student dashboard, dark |
| `comparison_faculty_dashboard_light.png` | Faculty dashboard, light |
| `comparison_onboarding_page_1.png` | Onboarding page 1 |
| `comparison_role_picker.png` | Role picker |
| `comparison_schedule_light.png` | Schedule, light |
| `comparison_tasks_light.png` | Tasks, light |

## Three renders that differ from the standard setup

- **Schedule is a one-time capture, not a pinned golden.** The schedule
  screen marks the class "in session" from the wall clock
  (`DateTime.now`), so a pixel golden passes outside class hours and
  fails during them (09:00–10:00, 10:15–11:15, 11:30–12:30). This file
  was captured 2026-12-09 ~09:00 UTC with Data Structures in session
  (the "Now" badge and "Class in session" header badge are visible);
  no test pins it, and the Phase 1.5 schedule golden
  (`test/goldens/schedule_light.png`, regenerated 2026-12-09 08:33 UTC
  in the no-class state) has the same flake — see the Phase 1.6 report
  §9. The `comparison_schedule_light.png` therefore shows the redesign
  differences *plus* the time-of-day "Now" difference between the two
  captures; that part is not a redesign change. Do not re-add a schedule
  pixel golden without first making the "now" state injectable (a lib
  change, needs a phase decision).
- **Institution Admin is included this time.** In Phase 1.5 its screenshot
  test was skipped: the two quick-action buttons overflowed by 85px/20px
  in the engine test font. The 1.6 redesign rebuilt the dashboard on
  glass panels and the overflow is gone — both renders pass cleanly at
  360×800 and the fix is pinned by a regression test in
  `test/phase16_test.dart`. (No old Phase 1.5 PNG existed in
  `test/goldens/` to regenerate; the 1.6 renders are new files.)
- **Attendance is captured at 480×800, not 360×800.** At 360 the
  "Mark all" row and the Present/Absent segmented buttons overflow by
  44px/48px in the engine test font (TextButton/SegmentedButton labels
  use the theme text style, which the Roboto test wrapper cannot reach).
  Measured in Roboto the same row is ~247px against 328px available, so
  it fits on a real device with ~80px slack — a test-environment
  artifact, not a layout bug. At 480 the test font fits and the render
  is stripe-free. The student names still wrap ("Aarav S…",
  "RIT-2024-01" split over two lines) for the same reason; on a device
  they render on one line.

## Test-rasterizer quirks (same as Phase 1.5)

- Material icons render as hollow squares (the icon font is not loaded
  in the test environment); on a real device they render normally.
- Button labels, `SegmentedButton` segment labels, `AppBar` titles and
  `RadioListTile`/`SwitchListTile` titles and subtitles render as solid
  blocks: those widgets install their own `DefaultTextStyle` from the
  theme, which the Roboto test wrapper cannot reach, so the engine test
  font draws each glyph as a solid rectangle. The blocks have the right
  widths for their labels (compare Phase 1.5's `settings_light.png` —
  identical blocks). On a real device these are normal Roboto labels.
- The frosted-glass blur itself renders in these captures (the
  `BackdropFilter` runs in the test rasterizer), so the frost, gradient
  background and ambient orbs are visible as they would be on a device,
  minus the icon/label quirks above.
- `Aarav Sharma` shows as "Aarav S…" and the admission number wraps in
  the attendance capture (test-font width, see above).
- The "Today's classes" header carries a solid block on its right in
  both the 1.5 and 1.6 student renders — the header action label
  rendered as a block (same quirk).
