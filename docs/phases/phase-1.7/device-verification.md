# Student OS — Device Verification Checklist (Phase 1.7, Stages 5–6)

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
  GPU — glass/blur appearance on a real device still needs eyes on it.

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
  (glassmorphic build; no `lib/` change since Phase 1.7 — emulator QA added
  only test code and dev dependencies). Install the APK fresh; do not
  sideload over an older install for checks 1–4.
  - **Exact build to install (final, verified 2026-12-09):** CI run
    [#48330511203](https://github.com/roventis/student-os/actions/runs/48330511203),
    commit `16b4fe7`, artifact `StudentOS-0.1.0-debug` (expires
    2027-01-08T15:04:42Z). File inside the artifact ZIP is `app-debug.apk`,
    151,845,412 bytes, SHA-256
    `27757bb212a64e15fa59030412cbea5440c73c986a5edcf5bf8a606a7c58c438`
    — verify the hash after downloading; if it does not match, stop and
    report it. (The emulator-QA run #48326381633 on commit `bce54a4`
    produced the same app with SHA-256
    `66e79fa5ca54e0c37f7b57c74443b5385db0b42fdabd67dfa9ce4ba20f1b5445` —
    the two builds were unpacked and compared: identical file lists and
    identical SHA-256 for every inner file; the APK-level hashes differ
    only by embedded build timestamps. An older Phase 1.7 build,
    run #48280224995, SHA-256 `31e9e1df…aa984d`, is superseded.)
- **Phone needed:** any Android phone. If you can, repeat the core checks on
  a second phone with a different screen width (see "Screen-width matrix").
- **No performance numbers exist yet.** No frame times, FPS, or blur timings
  have ever been measured. Where this checklist asks about smoothness, record
  only what you observe (smooth / occasional stutter / visibly laggy) — do not
  invent numbers.

## Getting the APK onto your phone

1. On your computer, open the run: https://github.com/roventis/student-os/actions/runs/48330511203 (sign in to GitHub if asked — the repo is public, no special access needed).
2. Scroll to **Artifacts** and download `StudentOS-0.1.0-debug` (75,876,253 bytes, ZIP).
3. Extract the ZIP — it contains one file, `app-debug.apk`.
4. Verify it before installing: the file must be 151,845,412 bytes and its SHA-256 must be `27757bb212a64e15fa59030412cbea5440c73c986a5edcf5bf8a606a7c58c438`. (On Windows: `certutil -hashfile app-debug.apk SHA256`. On Mac: `shasum -a 256 app-debug.apk`.) If it does not match, do not install it — report it.
5. Transfer `app-debug.apk` to your phone (USB cable, Google Drive, WhatsApp to yourself, or any file transfer you trust).
6. On the phone, tap the APK file. Android will ask to allow installing apps from that source (browser / file manager / Drive) — allow it **for this install only** if it offers the choice.
7. Tap **Install**, then **Open**. This is a **debug build**, not a production release — it is for testing only.
8. Work through the 20 checks below, then report back: device model + Android version, widths and text scales tested, PASS/FAIL counts, and for every FAIL a screenshot + what you did + what you saw. Never share Google passwords, GitHub credentials, or private keys.

## How to record results

1. Work through the checks **in order**; several later checks depend on state
   set by earlier ones (role picked, theme changed, glass mode changed).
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
4. At the end, copy the summary table into the Phase 1.7 report / reply to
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
| 320dp | Narrowest supported. Faculty quick-action buttons and attendance controls are the known risks here (see check 5 and 13). |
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
| 1.3x | Font size one–two steps up. Widget tests cover the student dashboard at 1.3x only — everything else is unverified at this scale. |
| Larger (accessibility) | Largest font size / "Largest" accessibility setting. Expect some screens to scroll more; FAIL only on clipped text, overlapping text, or unreachable controls — extra scrolling alone is not a FAIL. |

## What is already verified without a device (do not re-prove; use as reference)

- **Full glass mode:** `GlassSurface` renders exactly one scoped
  `BackdropFilter` per surface, wrapped in `ClipRRect` + `RepaintBoundary`
  (`lib/shared/widgets/glass/glass_surface.dart`). Blur sigmas:
  secondary 12, primary 20, floating 24 (`lib/core/theme/tokens.dart`,
  `GlassTokens`). `GlassBackground` paints gradient + radial-gradient orbs
  with **no** blur filter (`lib/shared/widgets/glass/glass_scaffold.dart`).
  Enforced by `test/glass_test.dart` ("full mode renders one scoped
  BackdropFilter", "scaffold + card composition has exactly one blur") and
  `test/phase16_test.dart` ("\<variant\> renders exactly one BackdropFilter
  in full mode" × 3 variants).
- **Reduced-blur mode:** `GlassMode.full` / `GlassMode.reduced`
  (`lib/core/providers/glass_provider.dart`, persisted key
  `student_os.glass_mode`); app root installs one `GlassModeScope`
  (`lib/app/app.dart`); reduced mode renders the opaque fallback fill with
  **zero** `BackdropFilter` — the filter branch is skipped entirely, not
  zero-sigma. Enforced by `test/glass_test.dart` ("reduced mode renders no
  blur filter, opaque fill") and `test/phase16_test.dart` ("\<variant\>
  renders zero BackdropFilter in reduced mode" × 3 variants;
  "reduced mode renders zero blur but keeps every dashboard section";
  "\<role\> dashboard renders in reduced mode" × 7 roles; "switching glass
  mode in Settings changes the render").
- **Reduced motion:** `motionEnabled()` returns
  `!MediaQuery.of(context).disableAnimations`
  (`lib/shared/widgets/motion.dart`); `FadeSlideIn` renders its child
  immediately with no animation when disabled; the animated progress rings
  in `lib/shared/widgets/metric_card.dart` and
  `lib/shared/widgets/glass/glass_tiles.dart` use `Duration.zero` when
  disabled. No widget test asserts reduced-motion behaviour — verify on
  device (check 19, TalkBack/reduced-motion section).
- **Theme persistence:** theme key `student_os.theme_mode`
  (`AppThemeMode.system/light/dark`, default `system`,
  `lib/core/providers/theme_provider.dart`); glass key
  `student_os.glass_mode` (default `full`); both via `PrefsService`
  (SharedPreferences, `lib/core/services/prefs_service.dart`). Enforced by
  `test/phase15_test.dart` ("switching theme persists across a fresh pump",
  "switching glass mode persists across a fresh pump").
- **Widget-level accessibility only:** tooltips/semantics labels
  (`test/phase15_test.dart`: "icon-only controls expose tooltips and
  semantics labels" — 'Notifications', 'Open profile';
  `test/phase16_test.dart`: "tasks FAB and delete buttons expose tooltips",
  "dashboard section headers are semantics headers",
  "role picker cards expose semantic labels",
  `test/glass_test.dart`: "tap + semantic label work",
  "GlassNotificationTile marks unread in semantics");
  contrast computed numerically, WCAG 2.2 AA (≥4.5:1 text, ≥3:1 non-text),
  including text on glass over worst-case orb overlap
  (`test/glass_contrast_test.dart`, 8 tests);
  touch targets: buttons are 48dp tall (`AppTokens.minTouchTarget`,
  `lib/shared/widgets/buttons.dart`), asserted as a token value only
  (`test/theme_demo_data_test.dart`).
  **None of this is a live screen-reader result.** TalkBack has never been
  run — check 20 covers it.
- **Known test-environment caveats to confirm on device (not bugs until
  proven):** (a) the faculty dashboard at 320dp is **skipped** in widget
  tests — the engine test font overflows the two quick-action buttons by
  13px/39px, while the same labels measured in Roboto fit with ~80px slack
  (`test/phase15_test.dart` comment). On-device 320dp is the deciding test.
  (b) The attendance screen at 360dp overflows in the engine test font
  ("Mark all" row + Present/Absent segmented buttons, 44px/48px;
  `test/phase16_screenshots_test.dart` comment) — again, test-font only
  until a real phone says otherwise. (c) Institution-admin quick actions
  overflowed in Phase 1.5 and were rebuilt in 1.6; the 360x800 widget test
  passes — confirm below the fold on device.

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
| **What to look for** | Every section present and readable; no clipped text, no horizontal overflow, no overlapping cards; metric values and deltas legible; charts/progress rings render (not blank); glass panels show the frosted effect (check 8) without making text hard to read. **Faculty (320dp):** both quick-action buttons fully visible with labels intact — this is the single most important sub-check (widget tests skip it). **Institution Admin:** quick actions below the fold must be reachable by scrolling and fully tappable. **Parent:** "Fee balance" must fit on one line / scale down cleanly, never clipped at 360dp. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | Record per-role results here (one line per role): |

### 6. Light theme

| | |
| --- | --- |
| **What to do** | In Settings → Theme, select **Light**. Visit Home, Schedule, Tasks, AI Tutor, Profile. |
| **What to look for** | Ivory/white glass surfaces, dark readable text everywhere; no dark-theme colours leaking in (dark cards, white-on-white text, invisible icons); orbs subtle, never washing out text; status badges readable (icon + text, not colour-only). |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 7. Dark theme

| | |
| --- | --- |
| **What to do** | In Settings → Theme, select **Dark**. Visit Home, Schedule, Tasks, AI Tutor, Profile. |
| **What to look for** | Deep midnight/navy glass, soft-white text, no light-theme cards leaking in; primary/violet accents legible; text on glass stays readable over the brightest orb areas; no pure-black crush hiding dividers or borders. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 8. Full glass mode ⭐

| | |
| --- | --- |
| **What to do** | In Settings → "Glass effect", select **Full glass** (SnackBar: "Glass set to Full glass"). Scroll every dashboard and the Schedule/Tasks screens slowly; open a dialog (delete a task → Cancel) and the task filter sheet. |
| **What to look for** | Frosted blur visible on cards, nav bar, dialogs and sheets; background gradient/orbs visible *through* panels but text stays crisp; blur is confined to each panel (no full-screen haze, no blur bleeding past card corners); scrolling feels smooth, not choppy, on your phone (record subjective feel only — no numbers exist to compare against); no flicker when cards enter/leave the viewport. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 9. Reduced-blur mode ⭐ (repeat per width + text scale)

| | |
| --- | --- |
| **What to do** | In Settings → "Glass effect", select **Reduced blur** (SnackBar: "Glass set to Reduced blur"). Visit all 7 dashboards (check 5 anchor sections), Schedule, Tasks, Settings. |
| **What to look for** | **Zero blur anywhere** — panels are flat/opaque, background does not show through cards; layout, spacing and content identical to full mode (same sections, same order, nothing missing); borders are clean hairlines; text contrast is if anything *better* than full mode; no half-blurred or ghosted panels. Toggle back to Full glass and confirm blur returns. |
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
| **What to look for** | **"Mark all" row and the Present/Absent segmented buttons must fit without overflow at 360dp** (widget tests overflow 44px/48px in the test font — the phone decides); every row's toggle is tappable; Save button is pinned/visible without awkward scrolling (scrollable body + pinned Save was a Phase 1.5 fix — confirm it holds); confirmation feedback appears after Save. |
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
| **What to do** | Open Settings (Profile → Settings). Inspect every section: Theme (System/Light/Dark), Glass effect (Full glass/Reduced blur), offline toggle, any other rows. Toggle the offline switch on and off. |
| **What to look for** | Every setting renders with label + current value; radio selections update immediately with a SnackBar ("Theme set to …" / "Glass set to …"); offline toggle changes state and (when on) the Home offline banner appears; nothing is cut off at 360x640. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 18. Theme persistence

| | |
| --- | --- |
| **What to do** | Set theme **Dark** + glass **Reduced blur**. Force-stop the app, relaunch, and check Home + Settings. Then set theme **Light** + glass **Full glass**, force-stop, relaunch, check again. Finally set theme back to **System** if that is your preference. |
| **What to look for** | Both choices survive a force-stop + relaunch exactly (dark stays dark, reduced stays reduced, and vice versa); Settings shows the correct radio selected after relaunch; no flash of the wrong theme on startup. |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

### 19. Navigation

| | |
| --- | --- |
| **What to do** | Use the bottom nav (Home / Schedule / Tasks / AI Tutor / Profile) to visit all five tabs in order, then back in reverse. From Profile, open Settings, then Notifications, then back. Tap a dashboard card that navigates (e.g. schedule item, announcement) and return. |
| **What to look for** | Every tab switches promptly with the correct screen; selected tab is visually clear; glass nav bar stays legible over scrolling content and never covers a FAB or input row; deep screens return to the right tab; no tab shows a stale/wrong-role screen. |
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

| | |
| --- | --- |
| **What to do** | Enable Android "Remove animations" (Settings → Accessibility → Colour and motion → Remove animations), then relaunch the app and move through onboarding → role picker → a dashboard. |
| **What to look for** | Screens appear immediately with no fade/slide entrance animation; progress rings appear at their final value with no sweep animation; nothing depends on an animation finishing before it becomes tappable. (Code: `motionEnabled()` reads `MediaQuery.disableAnimations`; no widget test covers this — this is the only verification.) |
| **PASS** | |
| **FAIL** | |
| **NOTES** | |

## Scroll-smoothness / blur-rendering notes (subjective — no measured baseline exists)

While doing checks 5, 8, 9 and 10, note once per screen:

| Screen | Full glass scroll feel (smooth / occasional hitch / laggy) | Reduced-blur scroll feel | Blur looks right? (Y/N + note) |
| --- | --- | --- | --- |
| Student dashboard | | | |
| Faculty dashboard | | | |
| Schedule | | | |
| Tasks | | | |
| Settings | | | |

No frame times or FPS have ever been measured for this app — do not report
numbers. If scrolling feels laggy in full glass but smooth in reduced blur
on the same phone, that is a useful finding: say so in words.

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
`master`, HEAD `16b4fe7`, tree clean. No `lib/` file was modified to
produce this checklist. Phase 2 not started.
