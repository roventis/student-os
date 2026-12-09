# Phase 1.8 Visual Review Log — Student OS ("Calm Academic Premium")

**Purpose:** the iterative visual-QA record for the Phase 1.8 redesign
(brief §13). Every pass names what was inspected, what was found, what
was fixed, and what was deliberately left. Nothing here is claimed from
golden renders alone — goldens use the block-font pipeline (icons as
squares, button labels as blocks) and prove layout only; real
typography, icons and composition are judged on genuine emulator
captures (pass 2) and, finally, on the owner's phone.

**Reviewer:** wave-4 QA agent, 2026-12-09. Branch: master.

---

## Pass 1 — Widget-test responsive audit (2026-12-09, before any emulator run)

**What was inspected:** the full widget suite at the 320dp / 1.5×-text
extreme for every screen the wave-3b matrix had not yet exercised at
that combination, via the new `test/wave4_test.dart` (12 tests), plus
the existing 290-test suite (waves 3a + 3b responsive groups). Source
swept once for hardcoded widths, fixed-height cards, Flex overflows,
SafeArea / MediaQuery / keyboard issues, nested scroll, wrapping and
touch targets (see the phase report §6 for the sweep table).

**Method note — test font vs real font:** widget tests render with the
engine test font, whose glyphs are ~1.5× wider than Roboto at the same
size. An overflow that appears only in the test font is labelled
**test-font-only** below, with the Roboto measurement that justifies
the label. Where the fix was a genuine layout improvement (no design
change), it was made anyway, following the wave-3a precedent; where a
fix would have changed the designed layout for a test-font-only
overflow, the overflow is recorded as a known limitation instead and
the test pins the honest boundary. Nothing was hidden by weakening a
test.

### Defects found and fixed in pass 1

**V1-1 — AI assistant column overflows by 308px at 320dp / 1.5×
(REAL — overflows ~40px in Roboto too).** The screen's fixed column
(demo strip + DemoBanner + suggestion chips + input row + disclaimer)
left no room for the chat list. The demo strip alone measured 296px
tall in the test font (render-tree probe, `RenderFlex#a51d4`); in
Roboto at 1.5× the same column still exceeds the 406px available by
~40px. Fixed in `lib/features/ai_assistant/ai_screen.dart`:
the strip text shortened to "AI backend not connected in Phase 1 —
demo answers only." (the asserted prefix is kept), the generic
`DemoBanner` removed from this screen only (the error-edged strip is
its demo indicator — same signal, more specific; recorded as a §D.24
exception in the design-system doc), and the disclaimer shortened to
"Demo responses only." (the strip already carries the full
explanation). Pinned by `wave4_test.dart` "AI assistant at 320dp,
1.5x text". Goldens `ai_assistant_light.png` and
`phase16_ai_assistant_light.png` regenerated and visually inspected
(short strip, greeting bubble, chips, input + send, one-line
disclaimer — clean).

**V1-2 — Weekly schedule class rows overflow by 27px at 320dp / 1.5×
(test-font-only; Roboto fits with ~100px slack).** The time text
("09:00 – 10:00") has no flex, so in the test font it plus the dot and
gaps exceed the 262px panel width. Fixed in
`lib/features/schedule/schedule_screen.dart`: below 300dp of panel
width **and** text scaled past 1.3×, the time moves above the subject
(same pattern as the wave-3b assignment-row fix); at 1.0×/1.3× the row
keeps its designed side-by-side layout. The time text also gained
`Flexible` + ellipsis in both branches, so an extreme font can never
stripe the row again. Pinned by `wave4_test.dart` "schedule weekly at
320dp, 1.5x text" (scrolls the weekly list to "Tue" first — the list
is lazy, so the header is below the fold at 1.5×).

**V1-3 — Faculty "High priority" badge overflows by 28px at 320dp /
1.5× (test-font-only; Roboto fits with ~95px slack).** The faculty
dashboard still passed the long "High priority" / "Medium priority"
labels to `SurfaceAssignmentRow` while the student dashboard was
shortened to "High" / "Medium" in wave 3b. Fixed in
`lib/features/dashboards/faculty_dashboard.dart` (labels shortened to
match) and hardened in `lib/shared/widgets/cards.dart`
(`StatusBadge` label is now `Flexible` + single-line ellipsis, so no
badge can stripe its parent again). Pinned by `wave4_test.dart`
"attendance at 320dp, 1.5x text" (the faculty dashboard is the entry
screen for that flow).

**V1-4 — Attendance "Mark all" row overflows by 341px at 320dp / 1.5×
(REAL — overflows ~75px in Roboto too).** "Mark all:" + two
`TextButton`s, none flexed, in a `Row`. This is the overflow the
Phase 1.6 screenshot README already recorded at 360dp (44px in the
test font) and left open. Fixed in
`lib/features/attendance/attendance_marking_screen.dart`: the row is
now a `Wrap`, so the buttons flow under the label when narrow.
Pinned by the attendance wave-4 test. Golden
`phase16_attendance_light.png` regenerated and visually inspected
(class picker, "6 present" badge, wrapped Mark-all row, search,
filter chips, student row, pinned Save — clean).

**V1-5 — Attendance Present/Absent SegmentedButton overflows by
159px at 320dp / 1.5× (REAL at 1.5×; marginal in Roboto).** The two
segments cannot shrink beside the avatar + name. Fixed in
`lib/features/attendance/attendance_marking_screen.dart`: below
300dp of panel width, or whenever text is scaled past 1.2×, the
control goes vertical under the name (`SegmentedButton` with
`direction: Axis.vertical`, full width); otherwise it stays
side-by-side. Same control, same labels — the Phase 1.5 attendance
test still taps "Absent" and asserts the counts. Pinned by the
attendance wave-4 test.

**V1-6 — Attendance "No class selected" empty state overflows by
164px at 320dp / 1.5× (borderline in Roboto too).** The state was
forced into a fixed 240px `SizedBox` although its content needs ~340px
at 1.5×. Fixed: the fixed height is removed — the screen scrolls, so
the state sizes naturally. Pinned by the attendance wave-4 test
(the empty state renders on entry, before a class is picked).

**V1-7 — Faculty "Class performance" metric overflows by 18px at
320dp / 1.5× (test-font-only; Roboto fits).** The "Avg 78.5%"
`metricSmall` text is inflexible beside the section title. Fixed in
`lib/features/dashboards/faculty_dashboard.dart`: wrapped in
`Flexible` + `FittedBox(scaleDown)` — the same shrink rule the
metric cards already follow (design-system §D.11). Pinned by the
attendance wave-4 test (faculty dashboard is its entry screen).

**V1-8 — Emulator-QA workflow still shipped the glassmorphic APK
name.** `.github/workflows/android-emulator-qa.yml` and
`scripts/emulator-qa.sh` built/installed
`StudentOS-0.1.0-glassmorphic-debug.apk` for the Phase 1.8 surface
build, against design-system §H ("the `*-glassmorphic-*` APK name
must not be reused"). Renamed to
`StudentOS-0.1.0-surface-debug.apk` / artifact
`StudentOS-0.1.0-surface-debug` in both files. This is also what
triggers the fresh emulator-QA run for pass 2 (the workflow's path
filter includes both files).

### Screens inspected in pass 1 with no defect found

Settings (all 7 sections scrolled end-to-end), Profile (scrolled
end-to-end, "Switch role" + "Settings" reached), Notifications
(dark), Tasks (filter sheet open), Onboarding (all 3 pages),
Role picker (all 7 cards), Student dashboard at 411dp light,
Faculty dashboard at 393dp / 1.3× dark, reduced-motion render
(dashboard + AI screen with animations disabled) — all at the
stated sizes/scales, all with zero exceptions. The responsive source
sweep found no other live risk: the only fixed widths are decorative
(4–72dp icon/dot sizes) or label columns with an `Expanded` value
beside them (Settings 90dp, Profile 120dp — both covered by the
320dp / 1.5× tests); the only `FittedBox` uses are the documented
`scaleDown` metric cases; `SafeArea` is top-only in the shell with
the framework nav bar handling the bottom; the one nested-scroll
case (role picker list inside a scroll view) is `shrinkWrap` +
non-scrollable by design.

### Deliberately left (not defects)

- **Golden font-pipeline artifacts** (icons as hollow squares,
  button/AppBar labels as solid blocks, "Aarav S…" name wrap in the
  attendance golden): pre-existing, documented in the Phase 1.6
  screenshots README, not regressions. Real icons and labels are
  judged on the emulator captures in pass 2.
- **The third AI suggestion chip is cut off at the right edge** in
  the AI golden: the chips row is a horizontal scroll view by
  design, not an overflow.

---

## Pass 2 — Genuine emulator screenshots (2026-12-09, run 48403544702, HEAD 647338e)

**Run:** https://github.com/roventis/student-os/actions/runs/48403544702
— success, 20:57:19 → 21:06:30 UTC (9m11s), commit
`647338e9f70cdf7918bf61dbb9be67d008eb99ad`.
**Artifact:** `emulator-qa-evidence` (2,542,416 bytes ZIP, expires
2027-01-08T21:06:27Z), downloaded and inspected stop by stop.
**Profile:** Pixel 6, 1080×2400, 420dpi, API 36 (Android 16),
x86_64, SwiftShader. **Integration suite on the run:** 28
`testWidgets` + 12-stop walk, all passing; logcat 0 FATAL
EXCEPTION. The full per-stop record (including the 11 side-by-side
pairs) is `docs/design/phase-1.8-before-after-review.md` §3.

### Stops inspected (13 — 12 stops + launch)

Onboarding, role picker, student dashboard dark, student dashboard
light, faculty dashboard, institution admin dashboard, attendance,
schedule, tasks, search, AI assistant, settings — plus the real
launch capture (`launch.png`).

### What was checked per stop

Full-screen composition, header height, content margins,
typography, section spacing, bottom navigation, system bars, icon
alignment, card proportions, scrolling.

### Defects found in pass 2: none

| Stop | Finding | Fix / disposition |
| --- | --- | --- |
| Onboarding | No defect. Large empty band between body text and the page indicator. | Deliberately left (O2-7): vertical spread by design. |
| Role picker | No defect. Student card cut mid-card at the fold. | Not a defect: list scrolls; normal below-fold cut. |
| Student dashboard light | No defect. Greeting wraps to 2 lines ("Good morning, / Aarav") at 411dp. | Deliberately left (O2-1): clean wrap, by design. |
| Student dashboard dark | No defect. Contrast good throughout (midnight navy, soft-white text, violet accents). | — |
| Faculty dashboard | No defect. Subtitle wraps to 3 lines ("Wednesday, 9 December 2026 · / Computer Science · 2026–27 · / Semester 4"). | Deliberately left (O2-2): clean wrap, by design. |
| Institution admin dashboard | No defect. 2×2 metric grid clean; "₹4.86Cr of ₹7.15Cr" fits. | — |
| Attendance | No defect. Wrapped Mark-all row, search, chips, student row, pinned Save all render. Student name truncates to "Aarav Shar…" with ellipsis at 411dp. | Deliberately left (O2-3): deliberate `Flexible` + ellipsis; admission no. stays visible. |
| Schedule | No defect. Last subject chip ("Database System…") clipped at the right viewport edge. | Deliberately left (O2-6): horizontal scroll view by design; the clip is the scroll affordance. |
| Tasks | No defect. Completed task struck through; FAB clear of the nav bar. | — |
| Search | No defect. Faint DEMO banner visible at the very bottom edge. | Deliberately left (O2-5): partially visible element below the fold / mid-scroll capture, not a layout defect. |
| AI assistant | No defect. Short strip, greeting bubble, scrollable chips, input + send, one-line disclaimer. Third chip clipped at the right edge. | O2-6 (same scroll affordance). |
| Settings | No defect. Appearance + Display sections; **no "Glass effect" section** — confirms the correct build. | — |
| Launch (`launch.png`) | System dialog "Quickstep isn't responding — Close app / Wait" over the dimmed onboarding screen. | **Not an app defect (O2-4):** Quickstep is the system launcher (`com.android.launcher3`); `qa-info.txt` also records `mCurrentFocus=... Application Not Responding: com.android.launcher3`. The emulator's launcher ANR'd at launch; the app launched behind it and the walk recovered — all 12 stops captured, 0 app FATAL EXCEPTIONs. Environment issue, recorded honestly. The capture also shows the status bar (9:06, wifi/signal/battery) and the 3-button system nav rendering correctly. |

### Why there is no pass-2 re-capture loop

No defect was found, so there was nothing to fix and re-capture:
a second emulator run would reproduce the identical screens (the
only commits after 647338e are docs-only, and the emulator-QA
workflow's path filter does not trigger on docs). The loop ends here
because the screens are visually acceptable — not because the loop
was skipped. The next visual iteration is the owner's
physical-device re-test (review-log pass 3, if he finds anything).

### Stops the walk does NOT cover (honest gap)

Profile, notifications, notification detail, parent / HOD /
principal / super-admin dashboards, reduced-motion state, and any
dark-theme stop other than the student dashboard are not in the
12-stop walk. They are covered by widget tests + goldens only (see
the phase report §8). A device re-test (owner) is the only
coverage for them on real hardware.
