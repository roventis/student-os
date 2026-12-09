# Wave 3b report — all remaining screens + advanced features (Phase 1.8)

Date: 2026-12-09. Branch: master. Commits: `26611e1` (providers +
app wiring), `29170b3` (search, notification detail, dashboard
personalization), `b1abfbf` (all remaining screens, legacy-dialog
deletion), `1833e5a` (UI tests, responsive fixes, regenerated goldens;
this report + CHANGELOG in the docs commit that follows).
Design-system source of truth:
`docs/design/phase-1.8-design-system.md` (§H/§I, updated this wave).

Wave 3a rebuilt the shell + all seven dashboards; this wave rebuilds
every non-dashboard screen and delivers the brief-§7 advanced
features (global search, dashboard personalization, advanced filters)
plus the rebuilt Settings. No Phase 2 work (no backend/auth); demo data
stays labelled demo; the AI assistant stays a canned-reply demo.

## 1. Providers + app wiring (`26611e1`)

- `lib/core/providers/display_prefs_provider.dart` — `AppDensity`
  (comfortable/compact → `VisualDensity`), `AppTextSize` (device
  default / large 1.3× floor / extra large 1.5× floor),
  `DisplayPrefs` + `DisplayPrefsNotifier`, persisted in
  SharedPreferences, local-only. The text-size label is "Device
  default", not "System", so it never collides with the theme mode's
  "System" option on the same screen.
- `lib/core/providers/dashboard_layout_provider.dart` —
  `DashboardLayout` (order + hidden set, JSON-persisted per role,
  unknown/missing keys tolerated, new sections appended in default
  position), `DashboardSections` defaults for student (11 sections)
  and faculty (10 sections) only; `DashboardLayoutNotifier extends
  FamilyNotifier<DashboardLayout, UserRole>` with `setVisible`,
  `move`, `reset`, `apply`.
- `lib/core/providers/notifications_provider.dart` —
  `notificationPrefsProvider` (one bool per announcement tag,
  persisted as `student_os.notif_<tag>`), `readNotificationsProvider`
  (in-memory `Set<int>` of read announcement indices, `markRead` /
  `markAllRead` — in-memory only, does not survive restart; the UI
  does not claim otherwise).
- `lib/core/providers/search_history_provider.dart` — last 8 distinct
  recent searches, persisted.
- `PrefsService`: added `getStringList` / `setStringList`.
  `DemoData`: added `notificationTags` getter (first-appearance
  order).
- `lib/app/app.dart`: applies display prefs at the root —
  `ThemeData.copyWith(visualDensity)`, `MediaQuery` text-scaler floor
  (see §6, bug 3), `disableAnimations` = system OR app reduced-motion
  pref.

## 2. Global search (`29170b3`)

- `lib/features/search/search_screen.dart`, route `/search`,
  standalone route outside the shell. Entry: the Search `IconButton`
  (tooltip "Search") in the shared `DashboardHeader`, on all seven
  dashboards.
- Searches local demo content only — classes (weekly timetable
  de-duplicated by subject), tasks (live `tasksProvider` state),
  announcements (respecting notification prefs), and (faculty only)
  the Section A roster. Results grouped by category (Classes / Tasks /
  Announcements / People), with a result count line.
- Empty query: recent searches (with Clear) + suggestion chips
  ("Data Structures", "Mid-term", "Fee installment",
  "Revise binary trees"). No results: empty state with "Clear search".
- Submitting a query records it in the recent searches.
- Result tap navigates: class → `/schedule`, task → `/tasks`,
  announcement → `/notification/<index>`, person →
  `/attendance-mark`. A category switched off in Settings is not
  searchable either (list and search agree).
- `lib/features/notifications/notification_detail_screen.dart`:
  full announcement detail at `/notification/:index`; opening marks
  it read; out-of-range index shows an error state. Invalid index in
  the route falls back to the notifications list.

## 3. Dashboard personalization (`29170b3`)

- `lib/features/dashboards/dashboard_customise_sheet.dart`:
  `showCustomiseDashboardSheet` — density segmented control +
  per-section rows (label, up/down `IconButton`s, visibility `Switch`
  wrapped in `Semantics`), staged in `ValueNotifier`s, Apply commits
  via `layoutNotifier.apply(layout)` + `displayPrefsProvider.setDensity`,
  Reset restores defaults. Reordering is button-based, never
  drag-only.
- Entry: full-width "Customise dashboard" `SecondaryButton` at the
  bottom of the Student and Faculty dashboards (not in the header, to
  avoid crowding it at 320dp). Only Student + Faculty support it;
  the other five roles have no button (verified by test).
- `StudentDashboard` and `FacultyDashboard` render their sections
  from a keyed map in `layout.visible` order with section spacing.
  Content is otherwise preserved (including the student "No more
  classes today" empty state).

## 4. Per-screen redesigns (`b1abfbf`)

- **Schedule** — subject filter chips row (All subjects + each weekly
  subject) filtering both Daily and Weekly views; filtered empty
  states ("No \<subject\> today" / "No \<subject\>" per day, with a
  "Show all subjects" action). Kept segmented Daily/Weekly,
  subject→colour map, "Now" badge, Today badge. The weekly `ListView`
  is keyed `schedule-weekly-list` so tests can scope scrolling to it
  (the screen now has two scrollables).
- **Tasks** — model change: `DemoTaskItem` gained a `priority` field
  (default medium); `AssignmentPriority` moved from
  `lib/shared/widgets/cards.dart` to
  `lib/core/models/demo_models.dart`; `DemoData.seedTasks()` sets t1
  high / t2 medium / t3 low; `TasksNotifier.add(title, {priority})`.
  The screen uses `task.priority` (the old id-derived priority is
  gone). Added due-date filter (all / today / upcoming / no due date)
  to the filter sheet, active-filter chips (`Status: …`,
  `Priority: …`, `Due: …` plus "Clear all"), "Clear completed (n)" in
  the filter sheet (pops the sheet, then confirms via `SurfaceDialog`),
  and a priority `SegmentedButton` (Low/Medium/High) in the add dialog
  (the dialog now returns a `({String title, AssignmentPriority
  priority})` record). Due dates remain demo-derived strings;
  user-added tasks have no due date.
- **Attendance** — name/admission-no search (`SurfaceSearchField`)
  and status filter chips ("All students" / "Present only" /
  "Absent only" — deliberately not "Present"/"Absent", so existing
  tests tapping the student's SegmentedButton still hit it). Filtered
  empty state with "Clear search and filter". Kept class picker,
  mark-all, pinned Save button + SnackBar confirmation.
- **Notifications** — category filter chips (All + enabled tags),
  list filtered by Settings notification prefs, tap tile →
  `/notification/<index>`, read state from
  `readNotificationsProvider`, "Mark all read" AppBar action,
  "Notifications are off" empty state with "Open settings" action,
  per-tag empty state with "Show all". Kept loading skeleton, offline
  error state + Retry. The list groups announcements under per-tag
  section headers with a count line.
- **AI assistant** — "Clear chat" AppBar action (tooltip "Clear
  chat", `SurfaceDialog` confirm, resets to the greeting); typing
  indicator respects reduced motion (static dots + stopped controller
  when motion is off). Canned-reply logic untouched; still clearly a
  demo.
- **Profile** — fee balance card for student + parent roles ("Fee
  balance", "₹18,500 due 15 Dec 2026", "Demo balance, not a bill. Fee
  payment arrives in Phase 6.", "Due soon" warning badge); avatar
  initials fixed to two initials ("Parent of Aarav Sharma" → "AS",
  "Dr. Meera Nair" → "MN"). The fixed-height (56dp) action rows were
  replaced with padding-driven rows (see §6, bug 5).
- **Settings** (rebuilt) — Appearance (theme radios, kept), Display
  (density SegmentedButton + text-size RadioGroup with subtitles,
  "on this device only" note), Accessibility (Reduced motion switch +
  informational TalkBack `ListTile` with no fake toggle),
  Notifications (one `SwitchListTile` per tag with subtitles, "only
  filter the demo announcement list" note), Account (read-only
  name/role/institution rows + "Switch role" action + Phase 2 note),
  Connectivity (offline simulation, kept), About (kept). All changes
  show SnackBar feedback. Nothing claims a backend sync.
- **Onboarding** — pages scroll vertically (art + title + body never
  overflow at 320dp or 1.5× text scale), Back button on pages 2–3
  (bottom row: Back TextButton + Next/Get started PrimaryButton).
  216px art + custom painter kept.
- **Role picker** — verification only: the layout already follows the
  system; no changes made.

## 5. Legacy dialogs + DESIGN_SYSTEM.md (`b1abfbf`)

- Deleted `lib/shared/widgets/dialogs.dart` (`ConfirmDialog`,
  `FilterBottomSheet`, `showFilterBottomSheet`): zero call sites and
  zero imports anywhere in lib/test/integration_test — every screen
  had already moved to `SurfaceDialog` / `SurfaceBottomSheet` /
  `showSurfaceBottomSheet`. The deferred Wave 2 migration is therefore
  complete by deletion, not by a call-site migration.
- Root `DESIGN_SYSTEM.md` was **NOT stale**, contrary to the wave-3a
  report: Wave 2 had already rewritten it as the Phase 1.8 surface
  spec (header says "Phase 1.8", surface-based). The only genuinely
  stale parts were the §7b `ConfirmDialog` / `FilterBottomSheet` rows
  and the §8 "a later worker migrates the call sites" note — removed
  with the deletion, plus a wave-3b note. `docs/design/phase-1.8-
  design-system.md` §F (legacy list), §H (deferred items struck
  through as done) and §I (new wave-3b section) updated the same way;
  the `FilterBottomSheet` doc reference in `surface_overlays.dart`
  was reworded. Historical docs (phase-1.5 report, audit baseline)
  were left untouched as records.

## 6. Bugs found and fixed by the new tests

Five real defects, all caught by `test/wave3b_test.dart` (not by
inspection) and all fixed in this wave:

1. **Search → shell branch crashed the Navigator.** `_openResult`
   used `context.push` for every route. Pushing a shell branch
   (`/schedule`, `/tasks`) while the shell is already in the stack
   below the top-level search route builds a second shell page with
   the same key → `Failed assertion: '!keyReservation.contains(key)'`.
   Fix: shell destinations use `context.go`, standalone routes
   (`/notification/:index`, `/attendance-mark`) keep `push` (Back
   returns to the search results). This matches the convention the
   dashboards already used.
2. **Notification detail mutated a provider during build.**
   `initState` called `readNotificationsProvider.notifier.markRead`
   directly → "Tried to modify a provider while the widget tree was
   building". Fix: deferred to a post-frame callback (guarded by
   `mounted`).
3. **Text-size floor crashed NavigationBar.** The app root applied
   the floor with `TextScaler.clamp(minScaleFactor:)`. The ambient
   scaler is a platform `SystemTextScaler`, whose `clamp` builds a
   `_ClampedTextScaler`; `NavigationBar` (via
   `MediaQuery.withClampedTextScaling`, max 1.0) clamps it again and
   `_ClampedTextScaler` asserts `maxScale > minScale` — a 1.3× floor
   plus a 1.0× max trips it. Fix: compare the ambient scaler's
   effective scale (`ambient.scale(100)`) and swap in a plain
   `TextScaler.linear(minScale)` only when the ambient is below the
   floor; above the floor the ambient scaler (and its platform curve)
   is kept untouched.
4. **Assignment rows overflowed at large text.** `SurfaceAssignmentRow`
   overflowed by up to 106px at 320dp/1.5×: the "High priority" /
   "Medium priority" badges (~170px at 1.5×) squeezed the text below
   its longest word. Fix: labels shortened to "High"/"Medium"
   (matching the tasks screen) and the row now stacks its badges
   below the text under 300dp of panel width (`LayoutBuilder`).
5. **Profile action rows overflowed at large text.** `_ActionRow`
   used a fixed 56dp height; at 1.3× a wrapping title/subtitle
   overflowed by up to 42px. Fix: padding-driven rows (12dp vertical)
   with no fixed height.

## 7. Tests

- **New file `test/wave3b_test.dart`: 44 tests, all passing.**
  Search (9: grouping by category, navigation per result kind,
  no-results + Clear search, recents saved/cleared, suggestion chip);
  personalization (7: sheet opens, hide/show round-trip, reorder by
  measured position, reset, compact density applies, faculty
  supported, parent not offered); tasks filters (6: status, due,
  priority, clear-all chip, add-with-priority, clear completed);
  schedule filter (2: daily + weekly); attendance filters (2: name
  search, absent-only empty state + clear); notifications (4:
  category chip, detail marks read — asserted via title font weight
  w700→w600 — mark-all-read, all-categories-off empty state);
  settings (5: sections render, density applies, 1.3× text-size
  floor, reduced motion, category-off hides it from notifications);
  "no more classes today" (1 — the wave-3a leftover, clock overridden
  to 13:00); onboarding (1: scroll + Back); responsive (7: search
  320dp/1.5×/dark, tasks 430dp/1.0×/light, settings 375dp/1.3×,
  schedule 360dp, notifications 393dp, profile 360dp/1.3×, AI 375dp).
- **Full suite: 290 passed, 0 skipped, 0 failed** (baseline 246 →
  +44, every one of the 44 is the new wave3b file; no existing test
  was deleted). `dart format --set-exit-if-changed lib test
  integration_test` clean, `flutter analyze` clean.
- **Existing tests updated** (behaviour genuinely changed, not
  weakened): schedule scrolls in `app_test.dart` /
  `phase15_test.dart` scoped to the keyed weekly list (the screen
  now has two scrollables; an earlier attempt anchored the scroll to
  a visible row, which is disposed mid-drag — the key is the fix);
  profile-tile taps in `app_test.dart` / `phase15_test.dart` /
  `phase16_test.dart` scroll into view first (the wave-3b profile
  grew taller, so the tiles sit below the fold on the 800×600 test
  surface — a real user scrolls, so the tests do too).
- **Goldens: 32 PNGs regenerated** (`flutter test --update-goldens`
  on the three golden files only) and visually inspected — student
  dashboard light/dark, faculty light, settings light, profile
  light. What changed is exactly the redesign: search button in the
  dashboard header, rebuilt settings/profile screens, shortened
  assignment badges, new notification grouping. The blocky text and
  square icons in the goldens are the pre-existing golden-test font
  pipeline, not a regression. No other golden changed.
- **Integration tests** (`integration_test/`, not runnable on the
  dev VM — CI emulator only): notification detail test added,
  search group added (grouped results + class navigation, empty
  state + Clear search), settings test now asserts the new Display /
  Accessibility / Notifications / Account sections, 12th screenshot
  stop ("search") added to the walk — which also makes the walk's
  "12 names" contract comment accurate. `openSettings` helper now
  scrolls the tile into view first.
- **Test-authoring notes** (for the next wave): a pushed top-level
  route does NOT keep the shell in the widget tree (GoRouter drops
  the shell page), so `find.text` counts on search/notification
  screens count only that screen — do not assume dashboard texts are
  behind a route. `find.bySemanticsLabel` needs
  `tester.ensureSemantics()` and matches exactly. `find.byIcon`
  does not find `InputChip` delete icons (they render through the
  chip's render object) — use the chip's `deleteButtonTooltipMessage`
  tooltip instead. `TextScaler.clamp` on a platform scaler is
  unsafe — see §6 bug 3.

## 8. Responsive results

Tested in `test/wave3b_test.dart` (responsive group) plus the
existing phase15/phase16 responsive groups (all green):

| Screen | Sizes / scales / themes | Result |
|---|---|---|
| Search | 320dp, 1.5×, dark | Pass (after §6 bug 4 fix) |
| Tasks | 430dp, 1.0×, light | Pass |
| Settings | 375dp, 1.3× | Pass (after §6 bug 5 fix) |
| Schedule | 360dp, 1.0× | Pass |
| Notifications | 393dp, 1.0× | Pass |
| Profile | 360dp, 1.3× | Pass (after §6 bug 5 fix) |
| AI assistant | 375dp, 1.0× | Pass |

Defects found and fixed during this matrix: assignment-row overflow
(320dp/1.5×, up to 106px), profile action-row overflow (1.3×, up
to 42px), text-size-floor crash (any size once Large is chosen).
No overflow remains in the matrix; every responsive test also asserts
`tester.takeException()` is null. Widths 375/393/411dp are covered by
the phase15/phase16 responsive groups (320/360/375/393/411/430/480);
text scale 1.5× is covered by the wave3b search test and the 1.3×
tests above. Landscape is out of scope (portrait only, per brief).

## 9. Files changed

Created: `lib/core/providers/display_prefs_provider.dart`,
`lib/core/providers/dashboard_layout_provider.dart`,
`lib/core/providers/notifications_provider.dart`,
`lib/core/providers/search_history_provider.dart`,
`lib/features/search/search_screen.dart`,
`lib/features/notifications/notification_detail_screen.dart`,
`lib/features/dashboards/dashboard_customise_sheet.dart`,
`test/wave3b_test.dart`, this report.
Deleted: `lib/shared/widgets/dialogs.dart`.
Modified: `lib/app/app.dart` (display prefs, text-size floor),
`lib/app/router.dart` (`/search`, `/notification/:index` routes),
`lib/core/demo_data.dart` (seed priorities, `notificationTags`),
`lib/core/models/demo_models.dart` (`AssignmentPriority` + priority
field), `lib/core/providers/tasks_provider.dart` (`add` with
priority), `lib/core/services/prefs_service.dart` (string lists),
`lib/features/schedule/schedule_screen.dart`,
`lib/features/tasks/tasks_screen.dart`,
`lib/features/attendance/attendance_marking_screen.dart`,
`lib/features/notifications/notifications_screen.dart`,
`lib/features/ai_assistant/ai_screen.dart`,
`lib/features/profile/profile_screen.dart`,
`lib/features/profile/settings_screen.dart`,
`lib/features/onboarding/onboarding_screen.dart`,
`lib/features/dashboards/dashboard_widgets.dart` (Search button in
the shared header; `SurfaceAssignmentRow` responsive stacking),
`lib/features/dashboards/student_dashboard.dart` (customise button,
keyed sections, short priority labels),
`lib/features/dashboards/faculty_dashboard.dart` (customise button,
keyed sections), `lib/shared/widgets/cards.dart`
(`AssignmentPriority` moved out), `lib/shared/widgets/surface/
surface_overlays.dart` (doc reference),
`DESIGN_SYSTEM.md`, `docs/design/phase-1.8-design-system.md`,
`test/app_test.dart`, `test/phase15_test.dart`,
`test/phase16_test.dart`, `integration_test/app_test.dart`,
`integration_test/helpers.dart`,
`integration_test/screenshots_test.dart`, 32 golden PNGs.
Untouched by design: `docs/phases/phase-2-plan.md`,
`docs/skills/phase-2-skill-audit.md` (Phase 2 drafts), the shell and
the five non-customisable dashboards (except the shared header's
Search button and the assignment-row fix).

## 10. Known limitations / risks for final QA

- **No TalkBack / real-device verification** (no device on the dev
  VM). The emulator-QA workflow re-runs the integration suite +
  12-stop screenshot walk on push — its result still needs checking.
- **Read state is in-memory only** (announcements): reopening the
  app clears read/unread. The UI does not claim otherwise; a
  persistent read store is a Phase 2 item if wanted.
- **Task due dates are demo-derived** (seeded tasks only); user-added
  tasks have no due date and no due-date picker. The "No due date"
  filter exists for exactly that case.
- **Search is local demo content only** (classes, tasks,
  announcements, faculty roster). No people search for non-faculty
  roles; no search history sync.
- **Personalization covers Student + Faculty only.** The other five
  dashboards keep their fixed wave-3a order. Density is one shared
  preference (Settings and the customise sheet write the same
  provider).
- **Goldens use the block font pipeline**: text renders as bars and
  icons as squares in golden PNGs, so golden review confirms layout
  only — real typography/icons need the emulator screenshots.
- **Commit `1833e5a`'s message overstates one number**: it says
  "phase15 + phase16 + app_test: 163 passed". The verified number is
  the full-suite total, **290 passed** (246 baseline + 44 new); the
  163 figure was written before the final full run and is wrong.
  This report is the corrected record.
- **The debug-APK workflow and emulator-QA results for this push
  still need checking** (see §11) — do not claim them without the
  run IDs.

## 11. Verification + push

- `dart format --set-exit-if-changed lib test integration_test` —
  clean. `flutter analyze` — no issues.
- `flutter test` — **290 passed, 0 skipped, 0 failed** (baseline
  246; delta +44 = the new `test/wave3b_test.dart`, nothing else).
- Commits on master, pushed: `26611e1`, `29170b3`, `b1abfbf`,
  `1833e5a` (this report + CHANGELOG in the docs commit that
  follows). No force-push, no history rewrite.
- Debug-APK workflow result: run `48388905323` — **success** (5m46s)
  on `2215aad`; re-run `48391182894` — **success** (5m39s) on
  `65f6281`.
- Emulator-QA run ID/result: first run `48388903527` — **failure**
  (10m37s) on `2215aad`: 28 passed, 1 failed — the integration
  schedule test, which the wave missed (same unscoped
  `scrollUntilVisible` as the unit copies). Fixed in `65f6281`;
  re-run `48391182920` — **success** on `65f6281` (all integration
  tests pass, including the new search group, notification detail
  test, and the 12-stop screenshot walk).
