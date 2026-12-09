# Phase 1.8 Before/After Review — Student OS

**Purpose:** the Section 18 before-and-after review record — genuine
before-and-after screenshots (not mockups), across three meaningful
visual review iterations over the main screens. The "before" side is
always the Phase 1.6 glassmorphic build as it actually rendered;
the "after" side is always the Phase 1.8 surface build as it
actually rendered. No image here is a mockup, a design comp, or a
hand-edited render.

**What "before" and "after" mean, per iteration:**

| Iteration | Before side | After side | What the images are |
|---|---|---|---|
| 1 — widget-test responsive audit (§1) | Failing widget-test renders at 320dp / 1.5× (overflow errors, test font) | Passing renders of the same screens after the fix (same sizes/scales) | Test renders, not screenshots — layout evidence only |
| 2 — golden re-render (§2) | Pre-fix golden PNGs (glass-era or pre-fix screens, golden font pipeline) | Regenerated golden PNGs of the same screens after the fix | Golden-test renders (icons as squares, some labels as blocks) — layout only |
| 3 — genuine emulator captures (§3) | Phase 1.6 golden renders (the glass build as rendered) | Genuine emulator captures, run 48403544702 (Pixel 6, API 36) | Real renders with live icons, Roboto, real pixels |

**Evidence locations:**

- Side-by-side comparisons (11 pairs):
  `docs/phases/phase-1.8/screenshots/before-after/before_after_*.png`
  (built by `/tmp/build_before_after.py` — no cropping, no fabricated
  pixels; each panel scaled to the same height preserving aspect;
  only the label bars + divider are added).
- Genuine emulator captures (13 PNGs + `qa-info.txt`):
  `docs/phases/phase-1.8/screenshots/emulator-qa-48403544702/`
- Phase 1.6 golden renders (before side):
  `docs/phases/phase-1.6/screenshots/`
- Inventory: `docs/phases/phase-1.8/before-after.md`
- Defect-level detail: `docs/design/phase-1.8-review.md` (passes 1–2)

---

## 1. Iteration 1 — Widget-test responsive audit (2026-12-09, before any emulator run)

**What was inspected:** every screen at the 320dp / 1.5×-text
extreme the wave-3b matrix had not yet exercised at that
combination, via the new `test/wave4_test.dart` (12 tests) plus the
existing 290-test suite; plus a source sweep for hardcoded widths,
fixed-height cards, Flex overflows, SafeArea/MediaQuery/keyboard
issues, nested scroll, wrapping, touch targets.

**Method note — test font vs real font:** widget tests render with
the engine test font (~1.5× wider than Roboto). An overflow that
appears only in the test font is labelled **test-font-only**, with
the Roboto measurement justifying the label. Fixes that were genuine
layout improvements were made even for test-font-only cases; no test
was weakened.

**Defects found → fixed (before → after):**

| ID | Screen / condition | Before (failing render) | After (fix + passing render) |
|---|---|---|---|
| V1-1 | AI assistant, 320dp / 1.5× | Column overflows 308px; demo strip alone 296px tall; **real in Roboto too (~40px)** | Strip text shortened; generic `DemoBanner` removed from this screen only (§D.24 exception); disclaimer shortened to "Demo responses only." |
| V1-2 | Schedule weekly, 320dp / 1.5× | Rows overflow 27px (test-font-only; Roboto fits with ~100px slack) | Time stacks above subject below 300dp panel width + text > 1.3×; time gets `Flexible` + ellipsis in both branches |
| V1-3 | Faculty dashboard, 320dp / 1.5× | "High priority" badge overflows 28px (test-font-only; Roboto ~95px slack) | Labels shortened to "High"/"Medium"; `StatusBadge` hardened (`Flexible` + ellipsis) |
| V1-4 | Attendance "Mark all", 320dp / 1.5× | Row overflows 341px; **real in Roboto too (~75px)**; already noted at 360dp in the 1.6 README | Row → `Wrap` |
| V1-5 | Attendance Present/Absent control, 320dp / 1.5× | SegmentedButton overflows 159px | Control goes vertical below 300dp panel width or text > 1.2× |
| V1-6 | Attendance empty state, 320dp / 1.5× | Fixed 240px box overflows 164px | Fixed height removed; state sizes naturally (screen scrolls) |
| V1-7 | Faculty "Class performance", 320dp / 1.5× | Metric overflows 18px (test-font-only) | `Flexible` + `FittedBox(scaleDown)` per §D.11 |
| V1-8 | CI workflow (not a screen) | Emulator-QA workflow shipped the `*-glassmorphic-*` APK name for the surface build | Renamed to `StudentOS-0.1.0-surface-debug` (workflow + script) |

**Screens inspected with no defect:** Settings (all 7 sections),
Profile (end-to-end), Notifications (dark), Tasks (filter sheet
open), Onboarding (all 3 pages), Role picker (all 7 cards), Student
dashboard 411dp light, Faculty dashboard 393dp / 1.3× dark,
reduced-motion render (dashboard + AI). All with zero exceptions.

**Result:** first run 9/12 passed → after fixes 12/12 passed, 0
exceptions; full suite 302 passed, 0 skipped, 0 failed.

**Screenshot evidence for this iteration:** widget-test renders
are transient (not saved as images) — the durable evidence is the
test file itself (`test/wave4_test.dart`, 12 tests, each pinning the
fixed layout) plus the regenerated goldens in iteration 2. The
overflow amounts above are the measured `RenderFlex` overflows from
the failing runs, not estimates.

---

## 2. Iteration 2 — Golden re-render (2026-12-09, same day, after the iteration-1 fixes)

**What was inspected:** the three goldens that changed because the
screens genuinely changed — `test/goldens/ai_assistant_light.png`,
`test/goldens/phase16_ai_assistant_light.png`,
`test/goldens/phase16_attendance_light.png` — regenerated with
`flutter test --update-goldens` on the two screenshot test files
only, then visually inspected before accepting.

**Before → after, per golden:**

| Golden | Before | After (regenerated) | Inspection verdict |
|---|---|---|---|
| `ai_assistant_light.png` | Long demo strip + generic `DemoBanner` + long disclaimer (the V1-1 column) | Short strip, greeting bubble, chips, input + send, one-line disclaimer | Clean |
| `phase16_ai_assistant_light.png` | Same pre-fix AI layout | Same post-fix layout (second capture angle) | Clean |
| `phase16_attendance_light.png` | Mark-all row as a `Row` (overflow at narrow widths); fixed-height empty state | Class picker, "6 present" badge, wrapped Mark-all row, search, filter chips, student row, pinned Save | Clean |

**Known golden artifacts (not defects, pre-existing, documented
in the Phase 1.6 screenshots README):** icons render as hollow
squares, button/AppBar labels as solid blocks, "Aarav S…" name wrap
in the attendance golden, the third AI suggestion chip cut at the
right edge (horizontal scroll view by design). Real icons and labels
are judged on the emulator captures in iteration 3, not here.

**Result:** all other goldens unchanged (no silent regeneration —
only the 3 files above were updated); full suite 302 passed after
regeneration; `test/failures/` deleted.

---

## 3. Iteration 3 — Genuine emulator captures (2026-12-09, run 48403544702, HEAD 647338e)

**Run:** https://github.com/roventis/student-os/actions/runs/48403544702
— success, 20:57:19 → 21:06:30 UTC (9m11s), commit
`647338e9f70cdf7918bf61dbb9be67d008eb99ad`.
**Artifact:** `emulator-qa-evidence` (2,542,416 bytes ZIP, expires
2027-01-08T21:06:27Z). **Profile:** Pixel 6, 1080×2400, 420dpi,
API 36 (Android 16), x86_64, SwiftShader. **Integration suite on
the run:** 28 `testWidgets` + 12-stop walk, all passing;
logcat 0 FATAL EXCEPTION.

**What was inspected:** all 13 captures, one by one, by the wave-4
QA agent — full-screen composition, header height, content margins,
typography, section spacing, bottom navigation, system bars, icon
alignment, card proportions, scrolling.

| Stop | Before (Phase 1.6 golden render) | After (genuine emulator capture) | Finding |
|---|---|---|---|
| `onboarding.png` | Glass art card over orb background; same flow | Surface art card, "Learn", body, indicator, "Step 1 of 3", full-width Next | No defect. Observation O2-7: large empty band between body text and indicator (vertical spread by design). |
| `role_picker.png` | Glass role cards | Surface role cards, all 7 roles, DEMO banner, Phase 2 disclaimer | No defect. Student card cut mid-card at the fold (scrollable, normal). |
| `student_dashboard_light.png` | Glass hero + 4 quick-action tiles + sections at equal weight | Up-next card, "Academic summary" marks chart, "Today's classes" + Schedule action | No defect. Observation O2-1: greeting wraps to 2 lines at 411dp (clean wrap). |
| `student_dashboard_dark.png` | Dark glass, orb-dependent contrast | Midnight navy, soft-white text, violet accents, banner in dark container | No defect. Contrast good throughout. |
| `faculty_dashboard.png` | Glass header + 3 stat tiles + sections | Up-next Mark-attendance card with full-width button, profile strip, 2 metric cards | No defect. Observation O2-2: subtitle wraps to 3 lines (clean wrap). |
| `institution_admin_dashboard.png` | Glass stat tiles + overview | 2×2 metric grid (2,840 / 142 / 91.2% / 68% ₹4.86Cr of ₹7.15Cr), "Attendance analytics" below | No defect. |
| `attendance.png` | Glass class cards + `Row` Mark-all + fixed-height empty state | Wrapped Mark-all row, vertical-capable control, search, chips, student row ("Aarav Shar…" ellipsis), pinned Save | No defect. Observation O2-3: name truncates with ellipsis at 411dp (deliberate `Flexible` + ellipsis). |
| `schedule.png` | Glass segmented + chips + rows | Daily/Weekly segmented, scrollable subject chips, "Today" + "3 classes", 3 class rows | No defect. Observation O2-6: last chip clipped at the viewport edge (scroll affordance, standard). |
| `tasks.png` | Glass rows + FAB | Count line + Filter, 3 task rows with badges, struck-through completed task, FAB clear of nav bar | No defect. |
| `search.png` | *(no 1.6 golden — search did not exist)* | Query "Data Structures", "2 results", 2 class result cards | No defect. Observation O2-5: faint DEMO banner at the very bottom edge (partially visible element below the fold / mid-scroll capture, not a layout defect). |
| `ai_assistant.png` | Long strip + banner + long disclaimer (V1-1) | Short red-edged strip, greeting bubble, scrollable chips, input + send, "Demo responses only." | No defect. Observation O2-6 applies to the chips row as well. |
| `settings.png` | "Glass effect" section + theme + offline | Appearance (System/Light/Dark), Display (density, text size), note; **no glass section** | No defect. Confirms the correct build. |
| `launch.png` | *(no 1.6 equivalent)* | Onboarding behind a system dialog: **"Quickstep isn't responding — Close app / Wait"** | **Not an app defect.** Quickstep is the system launcher (`com.android.launcher3`); `qa-info.txt` also records `mCurrentFocus=... Application Not Responding: com.android.launcher3`. The emulator's launcher ANR'd at launch; the app launched behind it and the walk recovered — all 12 stops captured, 0 app FATAL EXCEPTIONs. Recorded as observation O2-4 (environment issue). This capture also shows the status bar (9:06, wifi/signal/battery) and the 3-button system nav — system UI renders correctly. |

**Defects found in iteration 3: zero.** No fix was needed, so no
re-capture loop was run: a second emulator run would reproduce the
identical screens (the only commits after 647338e are docs-only,
and the emulator-QA workflow's path filter does not trigger on
docs). The loop ends here because the screens are visually
acceptable — not because the loop was skipped. (A fourth iteration
exists and is pending: the owner's physical-device re-test; see §4.)

**Deliberately left (observations O2-1…O2-7, not defects):**
greeting/subtitle wraps (clean wraps, by design); attendance name
ellipsis (deliberate truncation); horizontally scrolling chip rows
clipping the last chip at the edge (standard scroll affordance);
the Quickstep ANR (environment); the faint banner edge in
`search.png` (below-fold element); the onboarding empty band
(vertical spread by design). None of these is an overflow, a clip
of essential content, or a hierarchy failure.

**Stops the walk does NOT cover (honest gap):** profile,
notifications, notification detail, parent / HOD / principal /
super-admin dashboards, reduced-motion state, and any dark stop
other than the student dashboard. Covered by widget tests +
goldens only. The owner's device re-test is the only coverage for
them on real hardware.

---

## 4. What a fourth iteration looks like (pending owner action)

The next visual iteration is the owner's physical-device re-test
against `docs/phases/phase-1.7/device-verification.md` (checks
1–20 + reduced-motion + scroll feel + TalkBack smoke test). If he
finds defects, they go in the review log as pass 3 and are fixed in
a wave-5 patch — not by reopening this phase. The final APK for
that re-test is `dist/android/StudentOS-0.1.0-surface-debug.apk`
(verified: package `com.roventis.student_os`, version 0.1.0,
versionCode 1, SHA-256
`7792313ea44308acd0492c8c3c6910d01ca2b5d0a1646d2b00572c4d412b1c0a`).

---

## 5. Before/after pair inventory (11 pairs)

Full inventory with file paths, sizes, and per-pair notes:
`docs/phases/phase-1.8/before-after.md`. The pairs are:
onboarding page 1, role picker, student dashboard light, student
dashboard dark, faculty dashboard light, institution admin
dashboard light, attendance light, schedule light, tasks light, AI
assistant light, settings light. No pair exists for search or
launch (no 1.6 golden) or for profile / notifications / parent /
HOD / principal / super-admin dashboards (no emulator stop) — the
inventory says so per pair instead of implying full coverage.
