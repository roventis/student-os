# Student OS — Device Verification Checklist (Phase 1.8 build; originally Phase 1.7, Stages 5–6)

## ⚠️ ADDENDUM (2026-12-09): Phase 1.7 device acceptance FAILED — this checklist now covers the Phase 1.8 redesign

**Phase 1.7 device acceptance FAILED on visual quality.** The owner
installed Student OS on his actual Android phone and found it visually
unacceptable — elements not arranged correctly, spacing/alignment
unprofessional, header/content/bottom-nav inconsistent, weak hierarchy,
looks artificial/AI-generated; glassmorphism not delivering the
expected quality. The checklist itself was never filled in. That
verdict is what authorized **Phase 1.8**: a complete professional
UI/UX redesign ("Calm Academic Premium") — glassmorphism replaced by
a surface-based design system, shell + all 7 dashboards + all screens
rebuilt, responsive audit 320–430dp + text scaling, real emulator
screenshot QA loop, new APK.

**This checklist is therefore the Phase 1.8 re-test.** Every
glass-mode check below has been replaced: there is no "Glass effect"
setting any more, no blur anywhere in the app, and no glassmorphic
build to install. The checks that stay are the ones that judge the
new design on a real phone: layout, spacing, hierarchy, themes,
display preferences (density, text size, reduced motion), and
TalkBack. If a check below fails on the new build, the phone wins —
record the FAIL here; do not assume the emulator screenshots cover
it.

## ⚠️ ADDENDUM (2026-12-09): cloud emulator QA now exists — this checklist is STILL OPEN

Since this checklist was written, a cloud emulator QA workflow has been
added (`.github/workflows/android-emulator-qa.yml`): on GitHub Actions
it runs the 28 integration tests in `integration_test/app_test.dart` and
the 12-stop screenshot walk in `integration_test/screenshots_test.dart`
on an API 36 x86_64 emulator (Pixel 6 profile), installs and launches
the exact debug APK built in the same run, checks `logcat` for a startup
crash, and uploads the APK, screenshots, and `logcat` as artifacts. See
[TESTING.md](../../../TESTING.md) ("Integration tests") and the README
("Emulator QA") for detail. First green run #48326381633 (2026-12-09);
full results in [emulator-qa-report.md](../emulator-qa-report.md).

**What the emulator QA does NOT do — and why this checklist is not
replaced by it:**

- It cannot measure real-device frame times, blur performance, or scroll
  smoothness on a physical phone (checks 5, 8, 9, 10 and the
  scroll-smoothness table still need a human on a real phone).
- It cannot do a TalkBack pass (check 20b and the reduced-motion check
  still need a human with TalkBack on).
- It runs at one emulator profile (Pixel 6, 1080×2400); it does not cover
  the screen-width matrix (320 / 360 / 393 / 412 / 480dp) or the
  text-scaling matrix in this file.
- The emulator's software rendering (SwiftShader) is not a real phone's
  GPU — surface appearance, scroll smoothness and touch feel on a real
  device still need eyes and hands on it.

**So: every check below is still open and still the owner's to run on a
physical Android phone.** Emulator QA results (once the first run lands)
are a supplement to this checklist, never a substitute for it. If an
emulator run passes and a check below later fails on a real phone, the
phone wins — record the FAIL here.

## ⚠️ STATUS: NOT TESTED on any device yet

**No device test in this checklist has been run.** There is no emulator and no
physical device on the build VM (`adb devices -l` returns an empty list — see
"Environment record" below), and no live TalkBack / screen-reader session has
ever been performed. Everything verified so far is **code + widget-test level
only** (see "What is already verified without a device"). This checklist is
for the **owner to run on a physical Android phone** with the CI-built APK.

- **APK:** CI-built debug APK, package `com.roventis.student_os`, version `0.1.0`
  (**Phase 1.8 surface build** — the glassmorphic build is superseded and
  its `*-glassmorphic-*` APK name is retired). Install the APK fresh; do
  not sideload over an older install for checks 1–4.
  - **Exact build to install (final, verified 2026-12-09):** CI run
    [#48410340363](https://github.com/roventis/student-os/actions/runs/48410340363),
    commit `4e5b2eb`, artifact `StudentOS-0.1.0-debug` (expires
    2027-01-08T21:45:48Z). File inside the artifact ZIP is
    `app-debug.apk` — **151,917,652 bytes**, SHA-256
    `62ad3cbf1a37edb68985dab74800e7ce48e15264e8dce1e8cfd31812055a8f08`
    (verified with aapt2: package `com.roventis.student_os`,
    versionCode 1, versionName `0.1.0`, MainActivity
    `com.roventis.student_os.MainActivity`). A local copy is saved
    as `dist/android/StudentOS-0.1.0-phase18-final-debug.apk` (same file,
    same hash). Verify the SHA-256 after downloading; if it does
    not match, stop and report it. (The emulator-QA run
    #48403544702, on commit `647338e` — same app code, only
    docs/screenshots changed after it — installs and launches this
    build cleanly. The earlier `647338e` build, hash
    `7792313e…`, is superseded; do not install it.)
- **Phone needed:** any Android phone. If you can, repeat the core checks on
  a second phone with a different screen width (see "Screen-width matrix").
- **No performance numbers exist yet.** No frame times, FPS, or blur timings
  have ever been measured. Where this checklist asks about smoothness, record
  only what you observe (smooth / occasional stutter / visibly laggy) — do not
  invent numbers.

## Getting the APK onto your phone

1. On your computer, open the run: https://github.com/roventis/student-os/actions/runs/48410340363 (sign in to GitHub if asked — the repo is public, no special access needed).
2. Scroll to **Artifacts** and download `StudentOS-0.1.0-debug` (ZIP).
3. Extract the ZIP — it contains one file, `app-debug.apk`.
4. Verify it before installing: the file's size and SHA-256 must match the values in the "Exact build to install" block above. (On Windows: `certutil -hashfile app-debug.apk SHA256`. On Mac: `shasum -a 256 app-debug.apk`.) If they do not match, do not install it — report it.
5. Transfer `app-debug.apk` to your phone (USB cable, Google Drive, WhatsApp to yourself, or any file transfer you trust).
6. On the phone, tap the APK file. Android will ask to allow installing apps from that source (browser / file manager / Drive) — allow it **for this install only** if it offers the choice.
7. Tap **Install**, then **Open**. This is a **debug build**, not a production release — it is for testing only.
8. Work through the 20 checks below, then report back: device model + Android version, widths and text scales tested, PASS/FAIL counts, and for every FAIL a screenshot + what you did + what you saw. Never share Google passwords, GitHub credentials, or private keys.

## How to record results

1. Work through the checks **in order**; several later checks depend on state
   set by earlier ones (role picked, theme changed, display settings changed).
2. For every check, fill in the **PASS / FAIL / NOTES** columns:
   - **PASS** — the "what to look for" all holds, no clipping, no overflow,
     no crash, no missing content.
   - **FAIL** — anything in "what to look for" is wrong. Describe exactly
     what you saw in NOTES (what text was cut, which button, which width,
     screenshot if possible).
   - **NOTES** — device model, Android version, screen width in dp (see
     "Finding your screen width" below), font-size setting, and anything odd
     even on a PASS (e.g. "slow but usable").
3. **Screenshot every FAIL** and any check marked with ⭐ (known risk area).
4. At the end, copy the summary table into the Phase 1.8 report / reply to
   the agent with: device model + Android version, widths tested, text-scale
   settings tested, count of PASS / FAIL, and the list of FAILs.
5. **Do not "fix" a FAIL by changing a setting mid-check** (e.g. shrinking
   the font to make an overflow go away). Record the FAIL at the setting the
   check specifies, note the workaround in NOTES, and move on.

## Finding your screen width (dp)

The widths in this checklist are **dp (density-independent pixels)**, not
physical pixels. To find yours: install a free "screen info" / DPI app, or
use Android Settings → Developer options → "Smallest width" (it shows the
current dp width; do not change it unless you are deliberately testing a
width — see "Screen-width matrix"). Common phones: ~360dp (most mid-range),
~393dp (Pixel 7/8), ~412dp (Pixel 6 Pro / large phones), ~320dp (small/old
phones), ~480dp (large phones / small tablets in portrait).

## Screen-width matrix

Run the full 20 checks once at your phone's **native width**. Then repeat the
⭐-marked checks (5, 8, 9, 10, 13, 16, 19) at as many of these widths as you
can — via a second phone, or via Developer options → "Smallest width" set to
320 / 360 / 393 / 412 / 480 (restore your original value afterwards; note the
value you changed it from in NOTES):

| Width | Why it matters |
| --- | --- |
| 320dp | Narrowest supported. Faculty quick-action buttons and attendance controls are the known risks here (see check 5 and 13) — the attendance "Mark all" row and Present/Absent control were rebuilt in Phase 1.8 wave 4 for exactly this width; confirm they hold. |
| 360dp | Most common Android width; the reference width for the widget tests. Parent "Fee balance" overflow was fixed at this width — confirm it stays fixed. |
| 393dp | Common Pixel width. |
| 412dp | Large-phone width. |
| 480dp | Widest portrait; dashboard grids and quick-action rows should use the space, not stretch awkwardly. |

## Text-scaling matrix

Android Settings → Accessibility → Font size (and/or Display size). Repeat
checks 5, 9, 10, 13, 16 at each scale:

| Scale | Setting |
| --- | --- |
| 1.0x | Default font size. Baseline for all 20 checks. |
| 1.3x | Font size one–two steps up. Widget tests cover settings, profile, faculty dashboard and the student dashboard at 1.3x — everything else is unverified at this scale. |
| 1.5x (largest) | Largest font size / "Largest" accessibility setting. Widget tests cover settings, profile, notifications, AI, schedule, tasks, attendance, onboarding and the role picker at 1.5x on 320dp. Expect some screens to scroll more; FAIL only on clipped text, overlapping text, or unreachable controls — extra scrolling alone is not a FAIL. |

## What is already verified without a device (do not re-prove; use as reference)

- **Surface system (Phase 1.8 wave 2):** no `BackdropFilter` anywhere
  in `lib/` — enforced by test at component, scaffold, dark-theme and
  app level (`test/surface_test.dart`, `test/phase16_test.dart`).
  Opaque fills only; the Phase 1.6 glass library (8 files, 22 public
  classes) and `glassModeProvider` are deleted. Settings has no "Glass
  effect" section any more.
- **Display preferences (Phase 1.8 wave 3b):** density
  (comfortable/compact → `VisualDensity`), text size (device default /
  large 1.3× floor / extra large 1.5× floor — a larger device setting
  is never reduced), reduced motion (ORed with the system
  `disableAnimations`). All local-only, persisted in SharedPreferences
  (`lib/core/providers/display_prefs_provider.dart`). Enforced by
  `test/wave3b_test.dart` (density applies, 1.3× floor, reduced motion
  toggle) and `test/wave4_test.dart` (1.5× renders).
- **Reduced motion:** `motionEnabled()` returns
  `!MediaQuery.of(context).disableAnimations`
  (`lib/shared/widgets/motion.dart`); `FadeSlideIn` renders its child
  immediately with no animation when disabled; the AI typing indicator
  renders static dots and its controller never repeats when motion is
  off. Widget tests cover the render with animations disabled
  (`test/wave4_test.dart`); the on-device feel still needs check 19.
- **Theme persistence:** theme key `student_os.theme_mode`
  (`AppThemeMode.system/light/dark`, default `system`,
  `lib/core/providers/theme_provider.dart`); display-prefs keys in
  `PrefsService` (SharedPreferences,
  `lib/core/services/prefs_service.dart`). Enforced by
  `test/phase15_test.dart` ("switching theme persists across a fresh
  pump").
- **Widget-level accessibility only:** tooltips/semantics labels
  (`test/phase15_test.dart`: "icon-only controls expose tooltips and
  semantics labels" — 'Notifications', 'Open profile';
  `test/phase16_test.dart`: "tasks FAB and delete buttons expose tooltips",
  "dashboard section headers are semantics headers",
  "role picker cards expose semantic labels",
  `test/surface_test.dart`: "tap + semantic label work",
  "SurfaceNotificationTile marks unread in semantics");
  contrast computed numerically, WCAG 2.2 AA (≥4.5:1 text, ≥3:1 non-text),
  on opaque fills (`test/surface_contrast_test.dart`, 7 tests);
  touch targets: buttons are 48dp tall (`AppTokens.minTouchTarget`,
  `lib/shared/widgets/buttons.dart`), asserted as a token value only
  (`test/theme_demo_data_test.dart`).
  **None of this is a live screen-reader result.** TalkBack has never been
  run — check 20 covers it.
- **Known test-environment caveats to confirm on device (not bugs until
  proven):** (a) the faculty dashboard at 320dp is **no longer skipped**
  in widget tests — the wave-3a fix (flexible button labels) made it
  pass. (b) The attendance screen's "Mark all" row and Present/Absent
  control were rebuilt in wave 4 (Wrap + vertical control when narrow);
  the 360dp widget tests pass — confirm on device at 320dp + 1.5×.
  (c) Widget tests render with the engine test font, whose glyphs are
  ~1.5× wider than Roboto: a layout that passes at 320dp/1.5× in tests
  has real slack on device, and a test-font-only overflow is labelled
  as such in `docs/design/phase-1.8-review.md` — the phone decides.

## Environment record (fill in before starting)

| Item | Value |
| --- | --- |
| Date | |
| Tester (owner) | |
| Phone model | |
| Android version | |
| APK package / version | com.roventis.student_os / 0.1.0 |
| Native screen width (dp) | |
| Widths tested | |
| Font-size settings tested | |
| `adb devices -l` on build VM (reference) | `List of devices attached` (empty — no device on VM) |

---

## The 20 checks

### 1. Fresh install

| | |
| --- | --- |
| **What to do** | Uninstall any existing Student OS, then install the CI APK fresh. Launch it from the launcher (not from the installer "Open" button). |
| **What to look for** | App launches without crash or white/black hang; no permission prompt blocks startup; onboarding appears (not a dashboard). Note cold-start feel: instant / brief splash / long wait. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 2. Startup

| | |
| --- | --- |
| **What to do** | Force-stop the app, relaunch; then background it and return to it; then rotate to landscape and back (if your phone allows). |
| **What to look for** | No crash on relaunch or return; state (role, screen) is preserved on return from background; rotation does not crash or leave a blank screen. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 3. Onboarding ⭐

| | |
| --- | --- |
| **What to do** | On the fresh install, swipe/page through every onboarding page, read each page fully, then tap "Get started". |
| **What to look for** | All pages render fully — no clipped text, no cut-off illustration, no overlapping elements; page indicator advances; "Get started" is visible and tappable on the last page without scrolling; entrance animation plays once per page (fade/slide up). |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 4. Role picker

| | |
| --- | --- |
| **What to do** | After "Get started", view the "Who are you?" role picker. Tap each of the 7 role cards in turn (Student, Faculty, Parent, HOD, Principal, Institution Admin, Super Admin) — note the landing screen for each — then return and pick **Student** to continue. |
| **What to look for** | All 7 cards visible without horizontal scrolling; each card's label + description fully readable; tapping a card navigates to that role's dashboard (check 5 covers content); no card is cut off at the screen edge. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 5. All 7 dashboards ⭐ (repeat per width: 320 / 360 / 393 / 412 / 480dp)

| | |
| --- | --- |
| **What to do** | For each role, open its dashboard (use Profile → "Switch role" to change roles) and scroll top to bottom slowly. Roles + their anchor section: Student — "Today's classes"; Faculty — "Today's teaching schedule" / "Pending evaluations"; Parent — "Recent marks" + "Fee balance"; HOD — "Faculty assignments"; Principal — "Pending institutional actions"; Institution Admin — "Institution overview"; Super Admin — "Platform health". |
| **What to look for** | Every section present and readable; no clipped text, no horizontal overflow, no overlapping cards; metric values and deltas legible; charts/progress rings render (not blank); opaque surface cards with hairline borders and clear hierarchy — **no blur, no translucency anywhere** (if any panel looks frosted or see-through, that is a FAIL: the glass system is gone). **Faculty (320dp):** both quick-action buttons fully visible with labels intact. **Institution Admin:** quick actions below the fold must be reachable by scrolling and fully tappable. **Parent:** "Fee balance" must fit on one line / scale down cleanly, never clipped at 360dp. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | Record per-role results here (one line per role): |

### 6. Light theme

| | |
| --- | --- |
| **What to do** | In Settings → Theme, select **Light**. Visit Home, Schedule, Tasks, AI Tutor, Profile. |
| **What to look for** | Ivory/white opaque surfaces, dark readable text everywhere; no dark-theme colours leaking in (dark cards, white-on-white text, invisible icons); status badges readable (icon + text, not colour-only); section spacing even, headers aligned. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 7. Dark theme

| | |
| --- | --- |
| **What to do** | In Settings → Theme, select **Dark**. Visit Home, Schedule, Tasks, AI Tutor, Profile. |
| **What to look for** | Deep midnight/navy opaque surfaces, soft-white text, no light-theme cards leaking in; primary/violet accents legible; no pure-black crush hiding dividers or borders; status-bar icons light-on-dark and readable. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 8. Display settings — density + text size ⭐

| | |
| --- | --- |
| **What to do** | In Settings → Display, try **Compact** density, then back to **Comfortable**. Then set text size to **Large (1.3×)** and visit Home, Schedule, Tasks, Settings; then set **Extra large (1.5×)** and repeat. Finally set both back to your preference. |
| **What to look for** | Compact tightens spacing without clipping or overlapping anything; text sizes apply immediately (larger text = larger text everywhere, never shrunk back); at 1.5× nothing is clipped, no button label is cut, no control is unreachable — screens scroll more, which is fine; the bottom nav labels stay readable. If the app's Large setting is *smaller* than your Android font-size setting, that is a FAIL (the app floor must never reduce a larger device setting). |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 9. Surface system + reduced motion ⭐ (repeat per width + text scale)

| | |
| --- | --- |
| **What to do** | Scroll every dashboard and the Schedule/Tasks screens slowly; open a dialog (delete a task → Cancel) and the task filter sheet. Then enable Android "Remove animations" (Settings → Accessibility → Colour and motion → Remove animations), relaunch the app, and move through onboarding → role picker → a dashboard. |
| **What to look for** | **Zero blur anywhere** — panels are flat/opaque, background does not show through cards; borders are clean hairlines; no half-blurred or ghosted panels. With animations removed: screens appear immediately with no fade/slide entrance; progress rings appear at their final value with no sweep; nothing depends on an animation finishing before it becomes tappable. Scrolling feels smooth, not choppy (record subjective feel only — no numbers exist to compare against); no flicker when cards enter/leave the viewport. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 10. Schedule ⭐ (repeat at 320dp + 1.3x text)

| | |
| --- | --- |
| **What to do** | Open Schedule (bottom nav). Switch Daily ↔ Weekly. Scroll the day list; tap a class/subject row if tappable. |
| **What to look for** | "Daily"/"Weekly" toggle fully visible and tappable; day headers + "Today" badge readable; class times, subjects and rooms not clipped; weekly view fits without horizontal scrolling; no overflow at 320dp or 1.3x text. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 11. Tasks

| | |
| --- | --- |
| **What to do** | Open Tasks. Add a task via the "+" FAB ("Add task"), fill it in, save; toggle a task done/undone; open the Filter sheet, apply a status filter, then Reset. |
| **What to look for** | Add-task dialog opens, saves, and the new task appears; toggling updates the "N pending · M done" count; filter sheet opens, Apply filters the list, Reset clears it; FAB tooltip/label reachable; no keyboard covering the save button (field scrolls above keyboard). |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 12. Completed-task deletion

| | |
| --- | --- |
| **What to do** | In Tasks, mark a task complete (it must **stay visible**, toggleable and deletable — this was a Phase 1.6 fix). Delete a completed task via its "Delete task" button; confirm in the dialog; then delete another task but tap **Cancel** in the dialog. |
| **What to look for** | Completed tasks remain in the list (not vanished); delete dialog appears ("Delete task?"); confirming removes that task; cancelling keeps the task; counts update correctly; empty state appears if you delete all tasks. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 13. Attendance ⭐ (repeat at 320dp + 360dp + 1.3x text)

| | |
| --- | --- |
| **What to do** | Open Attendance (from Home/Schedule as routed on your role). Toggle a student Present → Absent; use "Mark all"; tap Save and confirm the confirmation appears. |
| **What to look for** | **"Mark all" row and the Present/Absent control must fit without overflow at 360dp** (rebuilt in Phase 1.8 wave 4: the Mark-all row wraps, and the control goes vertical under the name when narrow or text is scaled); every row's control is tappable; Save button is pinned/visible without awkward scrolling (scrollable body + pinned Save was a Phase 1.5 fix — confirm it holds); confirmation feedback appears after Save. At 320dp + 1.5× text the Present/Absent control stacks vertically under each name — that is the designed layout, not a FAIL. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 14. AI demo interface

| | |
| --- | --- |
| **What to do** | Open AI Tutor (bottom nav). Read the demo greeting ("Hi, I'm your study assistant (demo)"), type a study question in "Ask a study question…", send it, and wait for the reply. |
| **What to look for** | Greeting + input visible; typing indicator shows while the reply is composed; reply appears in a chat bubble; input stays above the keyboard; **the reply is canned demo content — do not judge it as real AI** (AI placeholder is honest demo logic, no backend). |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 15. Notifications

| | |
| --- | --- |
| **What to do** | Open Notifications (bell icon, tooltip "Notifications"). Open one notification; mark/read if offered; go back. |
| **What to look for** | List renders with titles, bodies, timestamps; unread items are distinguishable by more than colour alone (badge/text, not just a dot colour); tapping opens detail or the relevant screen; back returns to where you came from. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 16. Profile ⭐ (repeat at 320dp)

| | |
| --- | --- |
| **What to do** | Open Profile (bottom nav, "Open profile"). Read name/role card, info rows (including "Fee balance ₹18,500" on the parent-visible profile), and the "Switch role" + "Settings" entries. |
| **What to look for** | Initials avatar, name, subtitle all render; no info row is clipped or wraps badly; "Fee balance" value fully visible at 320dp; "Switch role" and "Settings" are reachable and work. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 17. Settings

| | |
| --- | --- |
| **What to do** | Open Settings (Profile → Settings). Inspect every section: Appearance (theme System/Light/Dark), Display (density, text size), Accessibility (reduced motion + TalkBack info row), Notifications (one switch per category), Account (read-only info + Switch role), Connectivity (offline simulation), About. Toggle the offline switch on and off. |
| **What to look for** | Every setting renders with label + current value; radio selections update immediately with a SnackBar ("Theme set to …" / density / text-size feedback); offline toggle changes state and (when on) the Home offline banner appears; nothing is cut off at 360x640. There is **no "Glass effect" section** — if one appears, that is a FAIL (wrong build). |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 18. Settings persistence

| | |
| --- | --- |
| **What to do** | Set theme **Dark** + density **Compact** + text size **Large**. Force-stop the app, relaunch, and check Home + Settings. Then set theme **Light** + density **Comfortable** + text size **Device default**, force-stop, relaunch, check again. Finally set everything back to **System** / your preference. |
| **What to look for** | All choices survive a force-stop + relaunch exactly (dark stays dark, compact stays compact, large stays large, and vice versa); Settings shows the correct selections after relaunch; no flash of the wrong theme on startup. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 19. Navigation

| | |
| --- | --- |
| **What to do** | Use the bottom nav (Home / Schedule / Tasks / AI Tutor / Profile) to visit all five tabs in order, then back in reverse. From Profile, open Settings, then Notifications, then back. Tap a dashboard card that navigates (e.g. schedule item, announcement) and return. |
| **What to look for** | Every tab switches promptly with the correct screen; selected tab is visually clear; the opaque nav bar stays legible over scrolling content and never covers a FAB or input row; deep screens return to the right tab; no tab shows a stale/wrong-role screen. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 20. System back behaviour + TalkBack smoke test

| | |
| --- | --- |
| **What to do** | **(a) System back:** from a deep screen (Settings, task filter sheet, delete dialog, notifications detail) press the Android system back button / back gesture; from Home (root tab) press back. **(b) TalkBack smoke test:** enable TalkBack (Settings → Accessibility → TalkBack), then with TalkBack on, navigate Home → Tasks → add-task flow by touch exploration + double-tap; listen to what is announced for: bottom-nav tabs, the "Add task" FAB, a delete button, a dashboard section header, a role-picker card. Then turn TalkBack off. |
| **What to look for** | **(a)** Back closes dialogs/sheets first, then pops screens in order, and at the Home root either exits or asks — never a blank screen, never a jump to the wrong tab. **(b)** Every control announces a meaningful label (not "button, unlabeled" or a raw icon name); section headers announce as headings; the FAB announces "Add task"; delete buttons announce "Delete task"; focus order follows the visual order top-to-bottom. Record any control that is silent or mislabelled as a FAIL with its screen + control name. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

---

## Reduced-motion check (do while TalkBack is on, or separately)

Reduced motion is now part of check 9 above (system "Remove
animations" **or** the app's own reduced-motion switch in Settings →
Accessibility — either one disables entrances). Use this box only if
you run it as a separate pass from check 9.

| | |
| --- | --- |
| **What to do** | Enable Android "Remove animations" (Settings → Accessibility → Colour and motion → Remove animations), then relaunch the app and move through onboarding → role picker → a dashboard. |
| **What to look for** | Screens appear immediately with no fade/slide entrance animation; progress rings appear at their final value with no sweep animation; nothing depends on an animation finishing before it becomes tappable. (Code: `motionEnabled()` reads `MediaQuery.disableAnimations` OR the app reduced-motion preference; widget tests cover the render with animations disabled — this is the on-device feel check.) |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

## Scroll-smoothness notes (subjective — no measured baseline exists)

While doing checks 5, 8, 9 and 10, note once per screen:

| Screen | Surface scroll feel (smooth / occasional hitch / laggy) | Reduced-motion scroll feel | Surfaces look right? (Y/N + note) |
| --- | --- | --- | --- |
| Student dashboard | | | |
| Faculty dashboard | | | |
| Schedule | | | |
| Tasks | | | |
| Settings | | | |

No frame times or FPS have ever been measured for this app — do not report
numbers.

## Summary (fill in at the end)

| Item | Value |
| --- | --- |
| Checks passed (of 20 + reduced-motion) | / 21 |
| Checks failed | |
| Failed check numbers + one-line cause each | |
| Widths actually tested | |
| Text scales actually tested | |
| TalkBack smoke test done? (Y/N) | |
| Reduced-motion check done? (Y/N) | |
| Device model + Android version | |
| Anything else the agent should know | |

## Environment record (build VM, for the report — not a device result)

```
$ ~/Android/Sdk/platform-tools/adb devices -l
* daemon not running; starting now at tcp:5037
* daemon started successfully
List of devices attached
(empty — no emulator, no physical device attached to the VM)
```

Repo state at last update (2026-12-09): `~/workspace/student-os`, branch
`master`, HEAD `4e5b2eb` (Phase 1.8 complete; checklist rewritten for the
surface redesign — glass checks replaced, Phase 1.7 device-acceptance
FAILURE noted). Phase 2 not started.
