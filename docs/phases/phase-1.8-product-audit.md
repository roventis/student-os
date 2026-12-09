# Phase 1.8 Product Audit — Student OS (pre-redesign baseline)

**Purpose:** the Section 02 product audit for Phase 1.8 — per major
screen, what the glassmorphic build was, where it failed, what had
to be preserved, what the new information architecture should be,
and what verification the redesign required. **This document audits
the state BEFORE the redesign** (the build the owner saw on his
phone and rejected). It is not a description of the new UI; the new
UI is recorded in `docs/design/phase-1.8-design-system.md` and the
phase report.

**How this audit was built (honest provenance):** written 2026-12-09
as the Section 02 record, reconstructed from (a) the pre-redesign
baseline audit `docs/phases/phase-1.8/audit-baseline.md` (verified
2026-12-09 08:13 PST at HEAD `1a49028`, 214 widget tests: 213
passed + 1 skipped), (b) the owner's device verdict (2026-12-09,
real phone), and (c) the Phase 1.6 golden renders in
`docs/phases/phase-1.6/screenshots/` (23 images, 360×800 golden
renders, Roboto loaded). No new device session was run for this
audit — there is no device on the build VM. Where a weakness is
attributed to the owner's verdict it is labelled **owner-reported**;
where it is measured from the repo it is labelled **measured**;
where it is an inference from the structure it is labelled
**inferred** and says so.

**The owner's verdict (owner-reported, 2026-12-09, real phone):**
the app was visually unacceptable — elements not arranged
correctly, spacing/alignment unprofessional, header / content /
bottom-nav inconsistent, weak hierarchy, looks artificial /
AI-generated, and glassmorphism was not delivering the expected
quality. Phase 1.7 device acceptance **FAILED on visual quality**
on that basis. This audit takes that verdict as the starting fact
and explains, screen by screen, what in the build produced it.

**Baseline facts used throughout (measured, audit-baseline):**

- Glass system: 9 files, 1,600 lines, 22 public classes
  (`lib/shared/widgets/glass/` + `glass_provider.dart`); 672
  matching `Glass|glass|BackdropFilter` lines in 29 files; **every
  screen imported the glass barrel** — no screen avoided glass.
- `BackdropFilter` occurrences: 8, in 5 files. One scoped blur per
  surface (`GlassSurface`); background gradient + orbs painted once
  (`GlassBackground`).
- Contrast: `test/glass_contrast_test.dart` (7 tests) included two
  "text on glass (worst-case orb overlap)" tests — i.e. the build's
  own test suite acknowledged that text legibility depended on
  what was behind the translucent surface.
- Legacy Phase 1.5 widgets coexisted with glass (`cards.dart`
  still had 19 importers); two files were dead code
  (`metric_card.dart`, `page_header.dart`, 0 importers).
- Widget suite at baseline: 214 tests (213 passed, 1 skipped).
  The 1 skipped test: `phase15_test.dart`, faculty dashboard at
  320×568 (`skip: skip320`) — the narrowest width was skipped,
  not passing, for the faculty dashboard.
- No global search existed. No dashboard personalization. No
  advanced task filters. Settings exposed a "Glass effect"
  (Full glass / Reduced blur) control — the product shipped its
  own rendering defect as a user preference.
- Shell: `GlassScaffold` + `GlassNavigationBar` (floating glass
  strip), `extendBody: false` **deliberately** — the file comment
  records that with `extendBody: true` the blur layer intercepted
  FAB/input taps. The navigation bar's own material broke touch
  input by default.

---

## 0. Cross-cutting: the glass material itself

| | |
|---|---|
| **Purpose** | The visual system every screen was built on: translucent fills + `BackdropFilter` blur + borders over a painted gradient/orb background, with a Full/Reduced mode switch. |
| **Layout** | One scoped blur per surface; background gradient + orbs painted once at the scaffold root; 3 variants (`primary`, `secondary`, `floating`) with different fills/blur radii. |
| **Usability weaknesses** | (measured) Text legibility depended on the background behind each surface — the suite's own worst-case-orb-overlap tests exist because a bright orb behind a card could wash its text out. (owner-reported) The overall look read as artificial/AI-generated rather than authored. (measured) The floating nav bar's blur layer intercepted taps unless `extendBody` was forced off — the material fought the framework. (measured) Reduced-blur mode was a second, less-tested rendering path (its own screenshot stop, `reduced_blur_mode.png`) — two visual systems to maintain. |
| **Visual inconsistencies** | Two coexisting component sets (glass + legacy Phase 1.5 widgets) with different elevation/border language; glass variants vs legacy cards on the same screens. |
| **Responsive-layout risks** | Blur cost scales with surface area and overdraw; on low-end hardware large blurred surfaces are the classic jank source — never measured on a real device (no frame times exist for this app). |
| **Functionality to preserve** | Light + dark themes; the Full/Reduced *intent* (a low-motion/low-effect path for users who need it) — as a reduced-motion preference, not a blur toggle. Demo-data labelling. Offline banner. |
| **Proposed new IA** | Delete the glass library outright (9 files, 22 classes, provider, persisted key); opaque surface fills + hairline borders + restrained shadow; one material, both themes; reduced motion kept as a system-or-app preference. |
| **Required verification** | Numeric contrast on opaque fills (no worst case possible); full widget suite green; golden regeneration; genuine emulator captures; owner device re-test. |

---

## 1. App shell + bottom navigation

| | |
|---|---|
| **Purpose** | The frame every tab screen lives in: system-area handling, background, 5-destination bottom nav (Home / Schedule / Tasks / AI Tutor / Profile), tab state preservation. |
| **Layout (before)** | `GlassScaffold` (gradient + orbs) + `GlassNavigationBar` floating pill strip; `extendBody: false` (see §0). |
| **Usability weaknesses** | (measured) The nav bar's blur layer intercepted FAB/input taps in the default configuration — the shell had to be configured around its own material. (owner-reported) Header / content / bottom-nav inconsistency across screens — the floating pill read as a separate object from the content above it, not as part of one frame. |
| **Visual inconsistencies** | (owner-reported) The nav bar did not sit consistently against content: floating pill over scrolling content vs opaque headers elsewhere. |
| **Responsive-layout risks** | Floating pill + `extendBody` interplay at 320dp; bottom safe-area handling depended on the shell, not the framework nav bar. |
| **Functionality to preserve** | 5 destinations; tab state preserved across switches; deep screens return to the right tab; FAB and input rows must stay tappable above the nav bar. |
| **Proposed new IA** | Surface-based scaffold: transparent status bar with contrasting icons, nav bar painted the theme surface colour, top-only shell `SafeArea`, `extendBody: false`, one shared opaque `SurfaceNavigationBar`. |
| **Required verification** | Shell tests (37 in `shell_dashboards_test.dart`); emulator captures showing the nav bar legible over scrolling content on every stop; owner check 19 (bottom nav). |

---

## 2. Onboarding (3 pages)

| | |
|---|---|
| **Purpose** | First-run introduction: what the app does, in 3 pages, then role selection. |
| **Layout (before)** | `OnboardingScreen` (glass scaffold; `PageView` with Skip / Next; page indicator + "Step N of 3"). |
| **Usability weaknesses** | (inferred) No Back affordance on pages 2–3 was recorded in the wave-3b work (added there) — a user who advanced by mistake had to finish or restart. Content was vertically spread with a large empty band between body text and the indicator (still present in the 1.8 capture — see the before-after review, observation O2-7 — and judged acceptable, not a defect). |
| **Visual inconsistencies** | Glass art card over the orb background; the illustration competed with the painted background behind the translucent card. |
| **Responsive-layout risks** | Low: short copy, vertical scroll added in wave 3b. Covered at 320dp / 1.5× in wave 4 with no defect. |
| **Functionality to preserve** | 3 pages, Skip, Next, step indicator, redirect until onboarding seen. |
| **Proposed new IA** | Same flow, surface art card, vertical scroll, Back on pages 2–3. |
| **Required verification** | Widget tests (onboarding group, all 3 pages at 320dp / 1.5×); emulator stop `onboarding.png`. |

---

## 3. Role picker (7 roles)

| | |
|---|---|
| **Purpose** | Choose one of 7 roles (Super Admin, Institution Admin, Principal, HOD, Faculty, Student, Parent) to see that role's dashboard. Local selection only — sign-in arrives in Phase 2. |
| **Layout (before)** | `RolePickerScreen`: app bar, logo circle, "Who are you?", subtitle, DEMO banner, 7 role cards (icon chip + title + 2-line description + chevron), nested scroll (`shrinkWrap` + non-scrollable list inside a scroll view). |
| **Usability weaknesses** | (measured) The subtitle had to carry a Phase 2 disclaimer ("Sign-in arrives in Phase 2 — this demo uses local role selection only") because the screen otherwise implies authentication. (inferred) Role order (Super Admin first) puts the least-common role at the top; Student — the primary user — sits below the fold. Not changed in 1.8 (enum order; owner did not flag it). |
| **Visual inconsistencies** | Cards mixed glass tiles with legacy list styling; icon chips used the glass variant tints. |
| **Responsive-layout risks** | Low: list scrolls; all 7 cards covered at 320dp / 1.5× with no defect. The nested-scroll construction is by design. |
| **Functionality to preserve** | All 7 roles selectable; demo labelling; redirect until a role is chosen. |
| **Proposed new IA** | Same structure on surface cards; keep the Phase 2 disclaimer verbatim. |
| **Required verification** | Widget tests (all 7 cards at 320dp / 1.5×); emulator stop `role_picker.png`. |

---

## 4. Student dashboard

| | |
|---|---|
| **Purpose** | The primary user's home: what's next, how I'm doing, today's classes. |
| **Layout (before)** | Hero card (greeting, attendance ring, streak) → quick actions (Schedule, Tasks, AI Tutor, Alerts) → "Academic performance" (`GlassBarChart` "Latest marks") → "My subjects" → "Upcoming assignments" → "Study planner" → "Upcoming assessments" + exam countdown → "Productivity" (progress rings) → "Announcements". 498 lines. |
| **Usability weaknesses** | (owner-reported) Weak hierarchy: the hero card, four quick-action tiles, and six further sections competed — everything was presented at the same visual weight, so the one thing that matters now (the next class) had no priority. (inferred) "My subjects" duplicated the schedule; "Study planner" duplicated tasks; the dashboard was a directory, not a home. |
| **Visual inconsistencies** | Hero card + quick-action tiles + chart + rows each used different glass variants; the attendance ring and streak competed for attention inside the hero. |
| **Responsive-layout risks** | The hero card's ring + streak + greeting in one row is the tightest composition on this screen; quick-action tiles were a fixed 4-across row. |
| **Functionality to preserve** | Time-aware next class; latest marks (marks/50, IA-1); today's classes; upcoming assignments; assessments + countdown; announcements. |
| **Proposed new IA** | Time-aware up-next card first (class, time, teacher, room); "Academic summary" with the marks chart; "Today's classes" with a Schedule action; hero removed; "My subjects" dropped (schedule owns it). |
| **Required verification** | Widget tests (student dashboard at 320/411/430dp, light + dark); emulator stops light + dark; before/after comparison pair. |

---

## 5. Faculty dashboard

| | |
|---|---|
| **Purpose** | A teacher's working home: what to teach now, what to mark, what to review. |
| **Layout (before)** | Header ("Good morning, {facultyName}") → profile strip → 3 stat tiles ("Mark attendance", "Pending evaluations", "Assignments to review") → "Today's teaching schedule" → "Assigned subjects" → "Attendance summary" → "Pending assignment reviews" → "Upcoming examinations" + countdown → "Class performance" → "Teaching load this week" (bar chart) → "Students in Section A". 355 lines. |
| **Usability weaknesses** | (inferred) The most frequent task (mark attendance for the next class) was a stat tile among three, not a primary action. (measured) The 320px faculty-dashboard test was **skipped** (`skip: skip320`) — the narrowest width was never verified for this screen. (measured) The Phase 1.6 screenshot README already recorded an attendance overflow at 360dp and left it open. |
| **Visual inconsistencies** | Stat tiles used glass metric cards while the schedule used legacy timetable rows — two card languages on one screen. "High priority" / "Medium priority" labels were longer here than the shortened "High"/"Medium" on the student dashboard. |
| **Responsive-layout risks** | **Highest of any dashboard** (the skipped 320px test proves it): badge labels, metric values ("Avg 78.5%"), and the attendance tile row all overflow at narrow widths — confirmed by wave-4 defects V1-3 and V1-7. |
| **Functionality to preserve** | Mark attendance for the up-next class; pending evaluations count; assignments to review; today's teaching schedule; class performance; teaching load chart. |
| **Proposed new IA** | Attendance-first: up-next Mark-attendance card with a full-width "Mark attendance" button; profile strip kept; metric cards for pending evaluations / assignments to review; rest below. |
| **Required verification** | The 320px skip must be resolved (wave 4: covered at 320dp / 1.5× with V1-3/V1-7 fixed, test un-skipped in effect — the wave-4 suite covers faculty at 320dp); emulator stop `faculty_dashboard.png`; owner re-test at 320dp-class widths. |

---

## 6. Parent dashboard

| | |
|---|---|
| **Purpose** | A parent's simplest view: who my child is, attendance, fees, what's coming. |
| **Layout (before)** | Header ("Good morning, Parent") → linked-student card (B.Tech CSE · Section A, admission no., "On track" badge) → 2 stat tiles (Attendance, Fee balance) → "Today's classes" → "Upcoming exams" + countdown → "Recent marks" (bar chart) → "Announcements". 212 lines — the smallest dashboard. |
| **Usability weaknesses** | (inferred) The IA was already the simplest of the seven; its weakness was presentational (glass cards, weak hierarchy), not structural. No quick-action section existed (added in wave 3a for Parent + Super Admin). |
| **Visual inconsistencies** | Same glass/legacy mix as the other dashboards. |
| **Responsive-layout risks** | Low: fewest sections, short copy. |
| **Functionality to preserve** | Linked-student identity + "On track" badge; attendance + fee balance; today's classes; upcoming exams; recent marks; announcements. |
| **Proposed new IA** | Identity → attendance → fees, in that order; quick actions added. |
| **Required verification** | Widget tests (all 7 dashboards at 320/430dp); **not** in the emulator walk — owner device re-test is the only hardware coverage. |

---

## 7. Institution Admin dashboard

| | |
|---|---|
| **Purpose** | Run one institution: people, structure, fees, announcements. |
| **Layout (before)** | Header → 4 stat tiles (Total students, Faculty, Attendance today, Fee collection) → "Institution overview" (bar chart "Attendance analytics" + Today/Goal/Minimum + summary bars) → "Departments" → "Academic calendar" → "Academic alerts" → "Announcements" → "Quick navigation" tiles. 295 lines. |
| **Usability weaknesses** | (inferred) "Quick navigation" sat at the bottom of a long page — navigation that requires scrolling past everything else. The overview chart's Today/Goal/Minimum framing was sound and was kept. |
| **Visual inconsistencies** | Stat tiles, chart container, calendar rows, and quick-action tiles each used a different glass treatment. |
| **Responsive-layout risks** | The 2×2 metric grid is the tightest composition (large figures "2,840", "91.2%", "₹4.86Cr of ₹7.15Cr" must not wrap mid-figure); verified at 320dp in wave 3a. |
| **Functionality to preserve** | All four headline metrics; attendance analytics vs 90% goal / 75% minimum; departments; academic calendar; alerts; announcements. |
| **Proposed new IA** | Same sections, mobile lists throughout (never desktop tables); quick navigation kept. |
| **Required verification** | Widget tests (320/430dp); emulator stop `institution_admin_dashboard.png`. |

---

## 8. Principal dashboard

| | |
|---|---|
| **Purpose** | Institution-wide academic oversight: what needs a decision, how departments compare. |
| **Layout (before)** | Header → 4 stat tiles (same four as Institution Admin) → "Pending institutional actions" ("Action needed") → "Faculty activity" ("2 leave requests") → "Performance trends" (bar chart + summary bars) → "Department comparison" (demo-unavailable placeholder) → "Announcements". 249 lines. |
| **Usability weaknesses** | (inferred) The decision content ("Pending institutional actions", "Faculty activity") sat *below* the four summary tiles — the principal had to scroll past numbers to reach the work. (measured) "Department comparison" was a demo-unavailable placeholder presented as a section — a dead end in the middle of the page. |
| **Visual inconsistencies** | Same glass/legacy mix; the placeholder section looked identical to live sections until read. |
| **Responsive-layout risks** | Same 2×2 metric grid as Institution Admin. |
| **Functionality to preserve** | Pending actions; leave requests; performance trends; announcements. The placeholder must either gain demo content or be labelled honestly. |
| **Proposed new IA** | Decision-first: approvals/alerts above the summaries. |
| **Required verification** | Widget tests (320/430dp); **not** in the emulator walk — owner device re-test only. |

---

## 9. HOD dashboard

| | |
|---|---|
| **Purpose** | Run one department: faculty, subjects, class performance, approvals. |
| **Layout (before)** | Header ("Computer Science Department") → 4 stat tiles (Subjects, Faculty, Students in Section A, Class average) → "Faculty assignments" → "Class performance" → "Faculty teaching load" (bar chart) → "Subject attendance" → "Pending approvals" (leave requests, hall allocation) → "Examination preparation" + countdown. 290 lines. |
| **Usability weaknesses** | (inferred) Approvals — the HOD's decision work — sat near the bottom, below charts and lists. |
| **Visual inconsistencies** | Same glass/legacy mix. |
| **Responsive-layout risks** | 2×2 metric grid; approval rows with warning badges ("Pending"). |
| **Functionality to preserve** | Department-scoped metrics; faculty assignments; teaching load; subject attendance; pending approvals; exam preparation. |
| **Proposed new IA** | Department-scoped throughout; approvals kept prominent (structure unchanged — the screen's order was already department-first). |
| **Required verification** | Widget tests (320/430dp); **not** in the emulator walk — owner device re-test only. |

---

## 10. Super Admin dashboard

| | |
|---|---|
| **Purpose** | Platform-level oversight across all institutions. |
| **Layout (before)** | Header ("Platform overview · All institutions") → 4 stat tiles (Institutions, Total users, Total students, Faculty) → "Platform health" ("Not connected", "Demo placeholder") → "Institution onboarding" → "Demo users by role" (bar chart) → summary bars → "User management" → "Platform configuration" ("Backend not connected yet") → "System announcements". 265 lines. |
| **Usability weaknesses** | (measured) Two sections advertised missing backends as content ("Platform health: Not connected", "Platform configuration: Backend not connected yet") — the dashboard's most prominent cards were admissions of absence. (inferred) No quick-action section (added in wave 3a). |
| **Visual inconsistencies** | Same glass/legacy mix; "Not connected" badges used the same badge treatment as live statuses. |
| **Responsive-layout risks** | 2×2 metric grid; bar chart with role counts. |
| **Functionality to preserve** | Platform-level metrics only — **never** institution-private records (a privacy boundary, not a UI preference). User management + platform configuration as navigation, not as fake live data. |
| **Proposed new IA** | Platform-level only; quick actions added; "not connected" states kept honest and visually subordinate. |
| **Required verification** | Widget tests (320/430dp); **not** in the emulator walk — owner device re-test only. |

---

## 11. Schedule

| | |
|---|---|
| **Purpose** | Today's / this week's classes: when, where, who. |
| **Layout (before)** | Daily/Weekly segmented control → subject filter chips (horizontal scroll) → "Today" + count pill → class rows (start/end times stacked, subject + teacher/room, colour dot). |
| **Usability weaknesses** | (measured) The schedule golden was time-dependent (fixed in `07d6466` via an injectable `scheduleNowProvider`) — the screen's own test could not run deterministically. (inferred) The weekly view's time-above-subject stacking existed only as a wave-3b/4 responsive fix, not as a designed state. |
| **Visual inconsistencies** | Segmented control + chips + rows used three different control styles (glass segmented, legacy chips, timetable rows). |
| **Responsive-layout risks** | **Confirmed by wave 4 (V1-2):** weekly rows overflowed 27px at 320dp / 1.5× (test-font-only; Roboto fits with ~100px slack) — fixed by stacking time above subject below 300dp panel width + text > 1.3×, with `Flexible` + ellipsis on the time in both branches. |
| **Functionality to preserve** | Daily + Weekly views; subject filters; "Today" count; class rows with times, teacher, room. |
| **Proposed new IA** | Same structure; the narrow/scaled stacking is now a designed responsive state, not an accident. |
| **Required verification** | Wave-4 test "schedule weekly at 320dp, 1.5x text"; emulator stop `schedule.png`; owner check 8 (schedule). |

---

## 12. Tasks

| | |
|---|---|
| **Purpose** | Personal task list: what to do, when it's due, how important it is. |
| **Layout (before)** | Count line ("2 pending · 1 done") + Filter button → task rows (checkbox, title, due date, priority badge, delete) → FAB (+). |
| **Usability weaknesses** | (inferred) No advanced filtering in the baseline (status/priority/due filters, active-filter chips, "Clear completed" added in wave 3b). Task due dates are demo-derived; user-added tasks have no due date and no picker (still true after 1.8 — known limitation). |
| **Visual inconsistencies** | Priority badges (High/Medium/Low) used the legacy `StatusBadge` while the rest of the row was glass-adjacent; the completed-task strikethrough competed with the badge colour. |
| **Responsive-layout risks** | Task rows pack checkbox + title + due + badge + delete into one row — the tightest row in the app after attendance. Covered at 320dp / 1.5× in wave 4 (filter sheet open) with no defect. |
| **Functionality to preserve** | Check/uncheck with strikethrough; due dates; priority badges; delete; add via FAB + dialog; filter. |
| **Proposed new IA** | Same rows; filters as a bottom sheet with active-filter chips; "Clear completed"; priority picker in the add dialog. |
| **Required verification** | Widget tests (tasks at 320dp / 1.5×, filter sheet open); emulator stop `tasks.png`; owner check 10 (tasks). |

---

## 13. Attendance marking

| | |
|---|---|
| **Purpose** | A teacher marks a class present/absent, student by student, and saves. |
| **Layout (before)** | Back + "Mark attendance" → DEMO banner → "Pick a class" (3 class cards, radio selection) → "Data Structures · 6 students" + "6 present" badge → "Mark all:" + two text buttons → search field → filter chips → student rows (avatar, name, admission no., Present/Absent segmented control) → pinned "Save attendance" button. |
| **Usability weaknesses** | (measured) The "Mark all" row overflowed at 360dp (44px, test font — Phase 1.6 screenshot README) and 341px at 320dp / 1.5× in wave 4 (V1-4, real in Roboto ~75px) — the screen's most-used bulk action did not fit. (measured) The Present/Absent control overflowed 159px at 320dp / 1.5× (V1-5). (measured) The "No class selected" empty state was forced into a fixed 240px box although its content needs ~340px at 1.5× (V1-6). Three overflow defects on one screen — the worst screen in the baseline. |
| **Visual inconsistencies** | Class cards used glass panels; student rows used legacy rows; the segmented control was a Material default. |
| **Responsive-layout risks** | **Highest in the app:** the student row packs avatar + name + admission no. + a two-segment control; at 411dp the name already truncates to "Aarav Shar…" with ellipsis (deliberate, see before-after review O2-3). |
| **Functionality to preserve** | Class picking; per-student Present/Absent; Mark-all both ways; name search; present/absent filters; live "N present" count; pinned Save with confirmation feedback. |
| **Proposed new IA** | Same structure; Mark-all row becomes a `Wrap`; the control goes vertical under the name below 300dp panel width or text > 1.2×; the empty state sizes naturally (screen scrolls). |
| **Required verification** | Wave-4 attendance test (320dp / 1.5×, all three defects pinned); regenerated golden visually inspected; emulator stop `attendance.png`; owner check 13 (attendance). |

---

## 14. Notifications

| | |
|---|---|
| **Purpose** | Announcements and alerts, newest first, with read state and detail. |
| **Layout (before)** | List of notification tiles (icon, title, body, time, unread dot) + category filter chips (added in wave 3b). |
| **Usability weaknesses** | (inferred) No detail screen in the baseline (added in wave 3b as `/notification/:index`); tapping a notification had nowhere to go. Read state is in-memory only (still true after 1.8 — known limitation: reopening the app clears read/unread). |
| **Visual inconsistencies** | Tiles used `GlassNotificationTile` while the list chrome was legacy. |
| **Responsive-layout risks** | Low: single-column list; covered dark at 320dp / 1.5× in wave 4 with no defect. |
| **Functionality to preserve** | Unread state + count; category filters; per-tag notification preferences (added in wave 3b); offline behaviour. |
| **Proposed new IA** | Same list; detail screen added; read state kept in-memory and labelled honestly. |
| **Required verification** | Widget tests (notifications dark, 320dp / 1.5×); **not** in the emulator walk — owner device re-test only. |

---

## 15. AI Study Assistant

| | |
|---|---|
| **Purpose** | A chat tutor: explain a concept, build a revision plan, make practice questions. **Demo only — no backend in Phase 1.** |
| **Layout (before)** | App bar + clear-chat icon → demo strip + generic `DemoBanner` → greeting bubble → suggestion chips (horizontal scroll) → input field + send button → disclaimer. |
| **Usability weaknesses** | (measured) **The worst overflow in the baseline (V1-1, real in Roboto ~40px):** the fixed column (strip + banner + chips + input + disclaimer) overflowed by 308px at 320dp / 1.5× — the chat list had no room at all. The screen carried *two* demo indicators (strip + banner) saying the same thing in different words. |
| **Visual inconsistencies** | The strip, the banner, and the greeting bubble used three different container styles; the red-edged strip competed with the input row. |
| **Responsive-layout risks** | **Highest of any non-attendance screen** — fixed column height vs the smallest viewport + largest text. |
| **Functionality to preserve** | Canned demo replies only (never presented as a live AI); suggestion chips; clear chat; typing indicator (respects reduced motion); the demo disclaimer — the screen must never imply a real backend. |
| **Proposed new IA** | Strip text shortened; generic `DemoBanner` removed from this screen only (the strip is its demo indicator — design-system §D.24 exception); disclaimer shortened to "Demo responses only." |
| **Required verification** | Wave-4 test "AI assistant at 320dp, 1.5x text"; two regenerated goldens visually inspected; emulator stop `ai_assistant.png`; owner check 11 (AI). |

---

## 16. Profile

| | |
|---|---|
| **Purpose** | Who I am, my fee balance, and the way to Settings / role switching. |
| **Layout (before)** | Profile card (avatar, name, role, admission no.) → fee balance card → action rows (Settings, Switch role). |
| **Usability weaknesses** | (inferred) Fee balance sat below the identity card without a clear section break; action rows used padding-driven layout that depended on fixed label widths (Profile 120dp label column — covered by the 320dp / 1.5× test). |
| **Visual inconsistencies** | `GlassProfileCard` + legacy action rows. |
| **Responsive-layout risks** | The 120dp label column beside an `Expanded` value — verified at 320dp / 1.5× with no defect. |
| **Functionality to preserve** | Identity; fee balance; Settings entry; Switch role. |
| **Proposed new IA** | Same structure; two-initial avatars; padding-driven action rows kept (verified, not rebuilt). |
| **Required verification** | Widget tests (profile scrolled end-to-end at 320dp / 1.5×); **not** in the emulator walk — owner device re-test only. |

---

## 17. Settings

| | |
|---|---|
| **Purpose** | Appearance, display, accessibility, notifications, account, connectivity, about. |
| **Layout (before)** | `GlassScaffold` + `GlassAppBar('Settings')` → "Glass effect" section (Full glass / Reduced blur radios) → theme section → offline section. 206 lines. |
| **Usability weaknesses** | (measured) The screen's most prominent section was a rendering-mode toggle for the app's own material defect — users were asked to fix the app's look themselves. No density control, no text-size control, no reduced-motion switch, no per-category notification preferences (all added in wave 3b). |
| **Visual inconsistencies** | Three `GlassCard` sections with radio rows; the glass-mode icons (`blur_on_outlined` / `blur_off_outlined`) were the only iconography on the screen. |
| **Responsive-layout risks** | The 90dp label column beside an `Expanded` value — verified at 320dp / 1.5× with no defect. |
| **Functionality to preserve** | Theme (System/Light/Dark) with persistence across force-stop; offline toggle + Home offline banner; SnackBar feedback on change. |
| **Proposed new IA** | Rebuilt: Appearance (theme), Display (density, text size), Accessibility (reduced motion + TalkBack info), Notifications (per category), Account (read-only + Switch role), Connectivity (offline simulation), About. **No "Glass effect" section — its presence in a capture is a FAIL (wrong build).** |
| **Required verification** | Widget tests (all 7 sections scrolled end-to-end at 320dp / 1.5×); emulator stop `settings.png` (confirms no glass section); owner checks 17–18 (settings + persistence). |

---

## 18. Cross-cutting gaps found by the audit (no screen owned them)

| Gap | Evidence | Response in 1.8 |
|---|---|---|
| **No global search** | No `/search` route in the baseline router (§4 of audit-baseline); the only search was per-screen (attendance name search). | Added in wave 3b: `/search` over classes, tasks, announcements, faculty roster; local demo content only. |
| **No dashboard personalization** | Dashboards had fixed section order for all roles. | Added in wave 3b for Student + Faculty only (other five keep fixed order — known limitation). |
| **No advanced task filters** | Tasks had one Filter button with no sheet behind it in the baseline inventory. | Added in wave 3b (status/priority/due + active-filter chips + "Clear completed"). |
| **Dead code shipped** | `metric_card.dart`, `page_header.dart` — 0 importers (measured). | Deleted in wave 2 (recorded in the wave-2 report — verify in `git log` if challenged). |
| **Two component systems** | Glass (22 classes) + legacy Phase 1.5 set coexisting; `cards.dart` 19 importers alongside glass. | Surface library replaces glass 1:1; legacy content-row widgets kept (single badge/tile implementations via delegation). |
| **320px faculty dashboard never verified** | The one skipped test in the 214-test baseline. | Resolved in wave 4 (V1-3, V1-7; covered at 320dp / 1.5×). |

---

## 19. What this audit does NOT claim

- No per-screen defect here was measured on a physical device —
  the owner's verdict is global, and the per-screen weaknesses are
  grounded in the repo (measured) or labelled inferred where they
  are structural readings, not device observations. The owner's
  re-test is the only physical-device verification, and it is
  pending.
- The "proposed new IA" column describes what waves 2–4
  implemented; whether it actually fixed each weakness is judged
  in `docs/design/phase-1.8-review.md` (passes 1–2) and
  `docs/design/phase-1.8-before-after-review.md`, not here.
- Screens with no emulator stop (Parent, HOD, Principal,
  Super Admin dashboards, Profile, Notifications, notification
  detail) have no genuine-capture evidence in Phase 1.8 — only
  widget tests + goldens. That gap is stated in the phase report
  §8 and §12, not papered over.
