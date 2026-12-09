# Phase 1.8 Before/After Evidence — Screenshot Inventory

**What this is:** the inventory for the before/after evidence set
built in wave 4. Every image is labelled honestly: what it is
(golden render vs genuine emulator capture), which phase each side
is from, and what it does NOT cover. The review narrative lives in
`docs/design/phase-1.8-before-after-review.md`; the defect-level log
in `docs/design/phase-1.8-review.md`.

## Sources

| Side | Source | What it is | Size / profile |
|---|---|---|---|
| **Before** | `docs/phases/phase-1.6/screenshots/` | Phase 1.6 glassmorphic **golden-test renders** — real renders of the real screens, Roboto loaded, but NOT device captures. Golden font pipeline: icons render as hollow squares, some button/AppBar labels as solid blocks. | 1080×2400, except `attendance_light.png` 1440×2400 (captured at 480×800, per the 1.6 screenshots README) |
| **After** | Emulator-QA run 48403544702 (2026-12-09, commit `647338e`, success 9m11s) | Genuine **emulator captures** — real renders with live icons, Roboto, real pixels. Pixel 6, 1080×2400, 420dpi, API 36 (Android 16), x86_64, SwiftShader. Artifact `emulator-qa-evidence` (2,542,416 bytes ZIP, expires 2027-01-08T21:06:27Z). | 1080×2400 PNG |

## Side-by-side comparisons (11 pairs)

Location: `docs/phases/phase-1.8/screenshots/before-after/`.
Built by `/tmp/build_before_after.py`: no cropping, no fabricated
pixels — each panel scaled to the same height (1200px) preserving
aspect; only the label bars + 8px divider are added. The attendance
pair is wider (1268px) because the before image is 1440px wide.

| File | Pair | Size |
|---|---|---|
| `before_after_onboarding_page_1.png` | onboarding page 1 | 1088×1272 |
| `before_after_role_picker.png` | role picker | 1088×1272 |
| `before_after_student_dashboard_light.png` | student dashboard, light | 1088×1272 |
| `before_after_student_dashboard_dark.png` | student dashboard, dark | 1088×1272 |
| `before_after_faculty_dashboard_light.png` | faculty dashboard, light | 1088×1272 |
| `before_after_institution_admin_dashboard_light.png` | institution admin dashboard, light | 1088×1272 |
| `before_after_attendance_light.png` | attendance, light | 1268×1272 |
| `before_after_schedule_light.png` | schedule, light | 1088×1272 |
| `before_after_tasks_light.png` | tasks, light | 1088×1272 |
| `before_after_ai_assistant_light.png` | AI assistant, light | 1088×1272 |
| `before_after_settings_light.png` | settings, light | 1088×1272 |

**What each pair shows (one line each):**

- **Onboarding:** glass art card over orbs → surface art card; same flow, same copy.
- **Role picker:** glass role cards → surface role cards; same 7 roles, same disclaimer.
- **Student dashboard (light):** glass hero + 4 quick-action tiles + sections at equal weight → up-next card + "Academic summary" marks chart + "Today's classes".
- **Student dashboard (dark):** dark glass, orb-dependent contrast → midnight navy, soft-white text, violet accents.
- **Faculty dashboard (light):** glass header + 3 stat tiles → up-next Mark-attendance card with full-width button + profile strip + 2 metric cards.
- **Institution admin (light):** glass stat tiles + overview → 2×2 metric grid (2,840 / 142 / 91.2% / 68%) + "Attendance analytics".
- **Attendance (light):** glass class cards + `Row` Mark-all + fixed-height empty state → wrapped Mark-all row, vertical-capable control, search, chips, student row, pinned Save.
- **Schedule (light):** glass segmented + chips + rows → same structure on surfaces; the narrow/scaled stacking is now a designed state.
- **Tasks (light):** glass rows + FAB → same rows with badges, struck-through completed task, FAB clear of the nav bar.
- **AI assistant (light):** long strip + banner + long disclaimer (the V1-1 column) → short strip, greeting bubble, chips, input + send, one-line disclaimer.
- **Settings (light):** "Glass effect" section + theme + offline → Appearance / Display / note; **no glass section** (its presence would mean the wrong build).

## Genuine emulator captures (13 files)

Location:
`docs/phases/phase-1.8/screenshots/emulator-qa-48403544702/`
(copies of the run artifact, plus `qa-info.txt`).

| File | Bytes | Stop |
|---|---|---|
| `launch.png` | 102,217 | Launch — onboarding behind a system "Quickstep isn't responding" ANR dialog (emulator launcher issue, not the app; see the before-after review §3) |
| `onboarding.png` | 75,241 | Onboarding page 1 |
| `role_picker.png` | 239,341 | Role picker |
| `student_dashboard_light.png` | 193,576 | Student dashboard, light |
| `student_dashboard_dark.png` | 186,594 | Student dashboard, dark |
| `faculty_dashboard.png` | 212,028 | Faculty dashboard |
| `institution_admin_dashboard.png` | 240,307 | Institution Admin dashboard |
| `attendance.png` | 202,152 | Attendance marking |
| `schedule.png` | 155,082 | Schedule (Daily) |
| `tasks.png` | 131,681 | Tasks |
| `search.png` | 92,123 | Search ("Data Structures", 2 results) |
| `ai_assistant.png` | 150,358 | AI Study Assistant |
| `settings.png` | 155,150 | Settings |

## What has NO pair (honest gaps — not implied coverage)

- **Search, launch:** no Phase 1.6 golden exists (search did not
  exist before 1.8; launch is a runtime capture, not a screen).
- **Profile, notifications, notification detail:** Phase 1.6
  goldens exist (`profile_light.png`, `notifications_light.png`)
  but the 12-stop walk has no emulator stop for them — no pair
  was built from a one-sided set.
- **Parent / HOD / Principal / Super Admin dashboards:** Phase 1.6
  goldens exist (light + dark each) but the walk has no stop for
  them — same reason.
- **Dark stops other than student dashboard:** the walk captures
  dark only for the student dashboard; all other dark pairs would
  be golden-vs-golden, not before/after evidence.
- **Reduced-motion state:** not captured by the walk.

These screens are covered by widget tests + goldens only; the
owner's device re-test is the only hardware coverage for them.
