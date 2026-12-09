# Phase 1.8 Baseline Audit — Student OS

**Purpose:** exact, verified snapshot of the repository state before the Phase 1.8
complete professional UI/UX redesign (glassmorphic → surface-based
"Calm Academic Premium"). Implementation agents work from this file.
**Audit date:** 2026-12-09 (PST). Auditor: repo/baseline auditor (read-only;
no application code changed, no commits, no pushes).
**Phase 2 drafts untouched:** `docs/phases/phase-2-plan.md` and
`docs/skills/phase-2-skill-audit.md` remain untracked and unmodified.
**Do NOT start Phase 2** (no backend/auth) as part of 1.8.

---

## 1. Repository state

| Item | Value |
|---|---|
| Repo path | `~/workspace/student-os` |
| Remote origin | `https://github.com/roventis/student-os.git` (fetch + push) |
| Branch | `master` |
| HEAD | `1a490281cdf13ad9c03853316167afd978eca8f1` (`1a49028`) — **matches the reported HEAD** |
| HEAD subject | `docs: final APK verification (run 48330511203) + device handoff guide` |
| Working tree | **Clean except the two untracked Phase 2 drafts** (see below) |
| `dist/` | **Untracked AND git-ignored** (`git ls-files dist` = 0 files). Local APK copies only; nothing under `dist/` is in git. |

### git status (verbatim)

```text
?? docs/phases/phase-2-plan.md
?? docs/skills/phase-2-skill-audit.md
```

No modified, staged, or deleted files. The two Phase 2 drafts are the only
untracked files.

> Addendum (16:21 PST, same day): while this audit was running, a parallel
> process created `docs/design/skill-ui-ux-pro-max-digest.md` (27,915 bytes,
> the ui-ux-pro-max skill digest for Phase 1.8). It is **not** part of this
> audit's baseline and was not created by the auditor; the repo state in §1
> was verified at 08:13 PST before that file appeared. Re-check `git status`
> before starting implementation.

### Last 10 commits (`git log --oneline -10`)

```text
1a49028 docs: final APK verification (run 48330511203) + device handoff guide
16b4fe7 docs: emulator QA report + first green run (#48326381633)
bce54a4 ci: run emulator QA from scripts/emulator-qa.sh, not an inline script
16bb200 test: scope institution-admin quick-action finders to GlassQuickActionTile
7d84fbd docs: emulator QA in README, CHANGELOG, roadmap, TESTING, device verification
c1060fb ci: add Android emulator QA workflow
cfda644 test: add integration tests + flutter-drive screenshot driver
6cc0e76 docs: record final CI build (run 48280224995) in 1.7 report + build record
38dac10 docs: Phase 1.7 reports, TESTING.md, README/CHANGELOG/roadmap, discoverability
f5831f9 test: un-skip institution admin screenshot (stale skip)
```

---

## 2. Toolchain versions (verified by running them)

| Tool | Version |
|---|---|
| Flutter | **3.35.7**, channel stable, framework revision `adc9010625` (2025-10-21), Engine `6b24e1b529bc46df7ff397667502719a2a8b6b72` |
| Dart | **3.9.2** (stable, Wed Aug 27 2025), DevTools 2.48.0 |
| Flutter binary | `~/flutter/bin/flutter` (NOT on default PATH — `flutter`/`dart` were `command not found` until `~/flutter/bin` was prepended) |

### pubspec.yaml — full dependency list

```yaml
name: student_os
version: 0.1.0+1
environment:
  sdk: ^3.9.0
  flutter: ">=3.35.0"
dependencies:
  flutter: (sdk)
  flutter_riverpod: ^2.6.1
  go_router: ^14.8.1
  intl: ^0.20.0
  shared_preferences: ^2.3.0
  flutter_secure_storage: ^9.2.0
dev_dependencies:
  flutter_test: (sdk)
  integration_test: (sdk)
  flutter_lints: ^5.0.0
  flutter_driver: (sdk)   # direct dep for test_driver/integration_driver.dart
flutter:
  uses-material-design: true
```

`flutter analyze` ran `pub get` first; 31 packages have newer versions
incompatible with constraints (e.g. riverpod 3.5.0 available vs 2.6.1 pinned by
`^2.6.1`). **No dependency changes are part of 1.8 unless the redesign
requires them.**

### CI workflows (`.github/workflows/`)

| File | Purpose |
|---|---|
| `android-debug-apk.yml` (1,289 B) | Debug APK build |
| `android-emulator-qa.yml` (10,054 B) | Cloud emulator QA: 28 integration tests + 12-stop screenshot walk (green run #48326381633) |
| `release-apk.yml` (3,833 B) | Release APK build |

---

## 3. Project structure map

```
student-os/
├── DESIGN_SYSTEM.md            # 457 lines — Phase 1.6 design system doc (glass §2, §7a)
├── lib/
│   ├── main.dart               # entry point (see §4)
│   ├── app/
│   │   ├── app.dart            # StudentOsApp root widget
│   │   └── router.dart         # GoRouter + _AppShell (bottom nav)
│   ├── core/
│   │   ├── demo_data.dart      # 276 lines — all demo content
│   │   ├── models/
│   │   │   ├── demo_models.dart
│   │   │   └── user_role.dart  # UserRole enum (7 roles)
│   │   ├── providers/          # Riverpod providers (see §6)
│   │   ├── services/prefs_service.dart
│   │   ├── theme/              # app_theme.dart, tokens.dart, typography.dart
│   │   └── utils/academic_calc.dart
│   ├── features/
│   │   ├── ai_assistant/ai_screen.dart
│   │   ├── attendance/attendance_marking_screen.dart
│   │   ├── dashboards/         # home_screen.dart + 7 dashboards + dashboard_widgets.dart
│   │   ├── notifications/notifications_screen.dart
│   │   ├── onboarding/         # onboarding_screen.dart, role_picker_screen.dart
│   │   ├── profile/            # profile_screen.dart, settings_screen.dart
│   │   ├── schedule/schedule_screen.dart
│   │   └── tasks/tasks_screen.dart
│   └── shared/widgets/
│       ├── app_card.dart, buttons.dart, cards.dart, demo_banner.dart,
│       │   dialogs.dart, fields.dart, metric_card.dart, motion.dart,
│       │   page_header.dart, states.dart   # legacy (Phase 1.5) components
│       └── glass/              # Phase 1.6 glass library (see §7)
├── test/                       # 11 widget/unit/golden test files + 47 golden PNGs + fixtures
├── integration_test/           # app_test.dart (28), screenshots_test.dart (12), helpers.dart
├── test_driver/integration_driver.dart
└── dist/android/               # local APK copies (git-ignored, see §9)
```

### Full `lib/` file list (49 Dart files)

```text
lib/app/app.dart
lib/app/router.dart
lib/core/demo_data.dart
lib/core/models/demo_models.dart
lib/core/models/user_role.dart
lib/core/providers/glass_provider.dart
lib/core/providers/onboarding_provider.dart
lib/core/providers/role_provider.dart
lib/core/providers/router_refresh.dart
lib/core/providers/schedule_provider.dart
lib/core/providers/tasks_provider.dart
lib/core/providers/theme_provider.dart
lib/core/services/prefs_service.dart
lib/core/theme/app_theme.dart
lib/core/theme/tokens.dart
lib/core/theme/typography.dart
lib/core/utils/academic_calc.dart
lib/features/ai_assistant/ai_screen.dart
lib/features/attendance/attendance_marking_screen.dart
lib/features/dashboards/dashboard_widgets.dart
lib/features/dashboards/faculty_dashboard.dart
lib/features/dashboards/hod_dashboard.dart
lib/features/dashboards/home_screen.dart
lib/features/dashboards/institution_admin_dashboard.dart
lib/features/dashboards/parent_dashboard.dart
lib/features/dashboards/principal_dashboard.dart
lib/features/dashboards/student_dashboard.dart
lib/features/dashboards/super_admin_dashboard.dart
lib/features/notifications/notifications_screen.dart
lib/features/onboarding/onboarding_screen.dart
lib/features/onboarding/role_picker_screen.dart
lib/features/profile/profile_screen.dart
lib/features/profile/settings_screen.dart
lib/features/schedule/schedule_screen.dart
lib/features/tasks/tasks_screen.dart
lib/main.dart
lib/shared/widgets/app_card.dart
lib/shared/widgets/buttons.dart
lib/shared/widgets/cards.dart
lib/shared/widgets/demo_banner.dart
lib/shared/widgets/dialogs.dart
lib/shared/widgets/fields.dart
lib/shared/widgets/glass/glass.dart
lib/shared/widgets/glass/glass_cards.dart
lib/shared/widgets/glass/glass_chrome.dart
lib/shared/widgets/glass/glass_fields.dart
lib/shared/widgets/glass/glass_overlays.dart
lib/shared/widgets/glass/glass_scaffold.dart
lib/shared/widgets/glass/glass_surface.dart
lib/shared/widgets/glass/glass_tiles.dart
lib/shared/widgets/metric_card.dart
lib/shared/widgets/motion.dart
lib/shared/widgets/page_header.dart
lib/shared/widgets/states.dart
```

---

## 4. Entry point and routing

### `lib/main.dart`

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PrefsService.init();
  runApp(const ProviderScope(child: StudentOsApp()));
}
```

### `lib/app/app.dart` — `StudentOsApp`

Watches `themeProvider` and `glassModeProvider`, wraps the whole app in
`GlassModeScope(mode: glassMode)`, builds `MaterialApp.router` with
`AppTheme.light` / `AppTheme.dark` and `themeMode` from `themeProvider`.
**1.8 must remove the `GlassModeScope` wrapper and the `glassModeProvider`
watch here.**

### `lib/app/router.dart` — every route

| Path | Screen (file) | Notes |
|---|---|---|
| `/onboarding` | `OnboardingScreen` (`features/onboarding/onboarding_screen.dart`) | Redirect target until onboarding seen |
| `/role-picker` | `RolePickerScreen` (`features/onboarding/role_picker_screen.dart`) | Redirect target until a role is chosen |
| `/home` | `HomeScreen` (`features/dashboards/home_screen.dart`) | Shell branch 1; switches on role → one of the 7 dashboards |
| `/schedule` | `ScheduleScreen` (`features/schedule/schedule_screen.dart`) | Shell branch 2 |
| `/tasks` | `TasksScreen` (`features/tasks/tasks_screen.dart`) | Shell branch 3 |
| `/ai` | `AiAssistantScreen` (`features/ai_assistant/ai_screen.dart`) | Shell branch 4 |
| `/profile` | `ProfileScreen` (`features/profile/profile_screen.dart`) | Shell branch 5 |
| `/settings` | `SettingsScreen` (`features/profile/settings_screen.dart`) | Outside shell (full-screen) |
| `/notifications` | `NotificationsScreen` (`features/notifications/notifications_screen.dart`) | Outside shell |
| `/attendance-mark` | `AttendanceMarkingScreen` (`features/attendance/attendance_marking_screen.dart`) | Outside shell |

- Router: `GoRouter`, `initialLocation: '/home'`, `StatefulShellRoute.indexedStack`
  with 5 branches (Home / Schedule / Tasks / AI Tutor / Profile).
- Redirect logic: not seen onboarding → `/onboarding`; seen but no role →
  `/role-picker`.
- `_AppShell` (in `router.dart`) builds a `GlassScaffold` + `GlassNavigationBar`
  (floating glass strip, `extendBody: false` deliberately — see the comment in
  the file: with `extendBody: true` the blur layer intercepts FAB/input taps).
  **1.8 must rebuild the shell with a surface-based scaffold + nav bar.**

---

## 5. State management — Riverpod provider list

| Provider | File | Type | Purpose |
|---|---|---|---|
| `glassModeProvider` | `core/providers/glass_provider.dart` | `NotifierProvider<GlassNotifier, GlassMode>` | **DELETE in 1.8.** Persists `student_os.glass_mode` in SharedPreferences; values `full` / `reduced` (default `full`). |
| `themeProvider` | `core/providers/theme_provider.dart` | `NotifierProvider<ThemeNotifier, AppThemeMode>` | Light/dark/system. **Keep** (surface system still needs light+dark). |
| `roleProvider` | `core/providers/role_provider.dart` | `NotifierProvider<RoleNotifier, UserRole?>` | Current role (7 roles, null until picked). Keep. |
| `onboardingProvider` | `core/providers/onboarding_provider.dart` | `NotifierProvider<OnboardingNotifier, bool>` | Onboarding seen. Keep. |
| `tasksProvider` | `core/providers/tasks_provider.dart` | `NotifierProvider<TasksNotifier, List<DemoTaskItem>>` | Demo tasks. Keep. |
| `offlineProvider` | `core/providers/tasks_provider.dart` | `NotifierProvider<OfflineNotifier, bool>` | Offline banner toggle. Keep. |
| `scheduleNowProvider` | `core/providers/schedule_provider.dart` | `Provider<DateTime>` | Current time for schedule. Keep. |
| `routerRefreshProvider` | `core/providers/router_refresh.dart` | `Provider<ChangeNotifier>` | Router refresh listenable. Keep. |
| `routerProvider` | `app/router.dart` | `Provider<GoRouter>` | The router itself. Keep (shell rebuild inside). |

`GlassModeScope` (`InheritedWidget`, in `glass_provider.dart`) is installed by
`app.dart` and read by glass widgets via `GlassModeScope.of(context)`; screens
never read the provider directly. **Delete with the provider.**

---

## 6. Theme files

| File | Lines | Contents |
|---|---|---|
| `lib/core/theme/tokens.dart` | 417 | `AppTokens` (colour roles, surfaces, text, semantic colours, borders, shadow, scrim), **`GlassTokens` (line 255) + `GlassVariant` enum (line 238: `primary`, `secondary`, `floating`)**, `AppMotion` (line 397). Glass recipes live here; `GlassTokens.fallbackFill(...)` is the reduced-mode fill. |
| `lib/core/theme/app_theme.dart` | 331 | `AppTheme.light` / `AppTheme.dark` (`ThemeData` via `_base(ColorScheme)`), `_lightScheme`, `_darkScheme`. 8 lines reference glass (comments / glass-aware surface choices). |
| `lib/core/theme/typography.dart` | 103 | `AppTypography`: `display`, `pageTitle`, `sectionTitle`, `cardTitle`, `body`, `bodySmall`, `caption`, `label`, `metric`, `metricSmall`. **Keep** — 1.8 may extend, not delete. |

Root doc `DESIGN_SYSTEM.md` (457 lines) documents the whole 1.6 system:
§1 colour roles, **§2 Glass material**, §3 typography, §4 spacing/shape/layout,
§5 motion, §6 themes, **§7a Glass components / §7b Legacy components
("unchanged, still supported")**, §8 states, §9 responsive/a11y, §10 rules.
**Must be rewritten for the surface system in 1.8** (or replaced by a new
design-system doc; do not leave the glass sections standing).

---

## 7. Glassmorphic system inventory (precise)

### 7.1 Glass files (9 files, 1,600 lines)

| File | Lines | Classes / contents |
|---|---|---|
| `lib/shared/widgets/glass/glass.dart` | 35 | Barrel file — **the only import screens use**; re-exports `glass_provider.dart`, `GlassTokens`/`GlassVariant` from `tokens.dart`, and all 7 glass files below. |
| `lib/shared/widgets/glass/glass_surface.dart` | 161 | `GlassMaterial` (resolved recipe: fill/blur/border per variant+mode), `GlassSurface` (the primitive: one scoped `BackdropFilter` blur + translucent fill + border). |
| `lib/shared/widgets/glass/glass_scaffold.dart` | 149 | `GlassBackground` (gradient + orbs painted once), `GlassScaffold` (app-level background root). |
| `lib/shared/widgets/glass/glass_cards.dart` | 214 | `GlassCard`, `GlassPanel`, `GlassMetricCard`, `GlassChartContainer`. |
| `lib/shared/widgets/glass/glass_chrome.dart` | 203 | `GlassAppBar` (+ private `_GlassAppBarBackground`), `GlassNavigationBar` (incl. `.floating` pill), `GlassFloatingActionButton`. |
| `lib/shared/widgets/glass/glass_fields.dart` | 185 | `GlassSearchField`, `GlassInputField`. |
| `lib/shared/widgets/glass/glass_overlays.dart` | 231 | `GlassDialog` (+ `GlassDialog.show`), `GlassBottomSheet` (+ `showGlassBottomSheet`). |
| `lib/shared/widgets/glass/glass_tiles.dart` | 384 | `GlassStatusBadge` (+ `BadgeTone`), `GlassProgressIndicator` (+ `_GlassRingPainter`), `GlassNotificationTile`, `GlassProfileCard`. |
| `lib/core/providers/glass_provider.dart` | 77 | `GlassMode` enum (`full`, `reduced`), `GlassModeX` (`label`, `usesBlur`), `GlassNotifier` (persist key `student_os.glass_mode`), `glassModeProvider`, `GlassModeScope`. |

**Glass widget/component count: 22 public classes** — `GlassSurface`,
`GlassMaterial`, `GlassBackground`, `GlassScaffold`, `GlassCard`, `GlassPanel`,
`GlassMetricCard`, `GlassChartContainer`, `GlassAppBar`, `GlassNavigationBar`,
`GlassFloatingActionButton`, `GlassSearchField`, `GlassInputField`,
`GlassDialog`, `GlassBottomSheet`, `GlassStatusBadge`, `GlassProgressIndicator`,
`GlassNotificationTile`, `GlassProfileCard` (19 in `lib/shared/widgets/glass/`)
+ `GlassMode`, `GlassModeScope`, `GlassNotifier` (provider file). Plus
`GlassVariant` enum and `GlassTokens` in `tokens.dart`.

### 7.2 Glass usage across `lib/` — 672 matching lines

Grep: `Glass|glass|BackdropFilter` across `lib/**/*.dart` = **672 lines**
in 29 files. Per-file line counts:

| File | Lines |
|---|---|
| `lib/features/dashboards/dashboard_widgets.dart` | 65 |
| `lib/core/theme/tokens.dart` | 59 |
| `lib/features/dashboards/student_dashboard.dart` | 36 |
| `lib/shared/widgets/glass/glass_surface.dart` | 34 |
| `lib/core/providers/glass_provider.dart` | 34 |
| `lib/shared/widgets/glass/glass_scaffold.dart` | 30 |
| `lib/shared/widgets/glass/glass_cards.dart` | 28 |
| `lib/features/dashboards/institution_admin_dashboard.dart` | 27 |
| `lib/shared/widgets/glass/glass_tiles.dart` | 26 |
| `lib/shared/widgets/glass/glass_chrome.dart` | 26 |
| `lib/features/profile/settings_screen.dart` | 26 |
| `lib/features/dashboards/principal_dashboard.dart` | 26 |
| `lib/features/dashboards/faculty_dashboard.dart` | 26 |
| `lib/shared/widgets/glass/glass.dart` | 23 |
| `lib/features/dashboards/super_admin_dashboard.dart` | 23 |
| `lib/features/dashboards/hod_dashboard.dart` | 23 |
| `lib/shared/widgets/glass/glass_overlays.dart` | 20 |
| `lib/features/dashboards/parent_dashboard.dart` | 20 |
| `lib/shared/widgets/glass/glass_fields.dart` | 18 |
| `lib/features/schedule/schedule_screen.dart` | 16 |
| `lib/features/tasks/tasks_screen.dart` | 15 |
| `lib/features/ai_assistant/ai_screen.dart` | 12 |
| `lib/features/profile/profile_screen.dart` | 11 |
| `lib/features/attendance/attendance_marking_screen.dart` | 9 |
| `lib/core/theme/app_theme.dart` | 8 |
| `lib/features/onboarding/role_picker_screen.dart` | 7 |
| `lib/app/app.dart` | 7 |
| `lib/features/onboarding/onboarding_screen.dart` | 6 |
| `lib/app/router.dart` | 6 |
| `lib/features/notifications/notifications_screen.dart` | 5 |

**Every screen imports the glass barrel** — 19 files import
`shared/widgets/glass/glass.dart` (the barrel itself + `app/router.dart`,
all 7 dashboards, `dashboard_widgets.dart`, all 8 other screens, settings,
profile). There is no screen that avoids glass.

**`BackdropFilter` occurrences in `lib/`: 8**, in 5 files —
`tokens.dart`, `glass_provider.dart` (doc comment only),
`glass_chrome.dart`, `glass_scaffold.dart`, `glass_surface.dart`.
The actual blur is rendered by `GlassSurface` (one scoped filter per surface)
and `GlassBackground`/chrome; all other glass widgets compose on top.

### 7.3 Settings "Glass effect" control (to be removed/migrated)

`lib/features/profile/settings_screen.dart` (206 lines):

- Lines 30–31: `_glassIcons` map (`GlassMode.full` → `blur_on_outlined`,
  `GlassMode.reduced` → `blur_off_outlined`).
- Line 45: `ref.watch(glassModeProvider)`.
- Lines 48–50: screen itself is a `GlassScaffold` + `GlassAppBar('Settings')`.
- Lines 82–106: **"Glass effect" section** — `SectionHeader(title: 'Glass effect')`
  + `GlassCard` + `RadioGroup<GlassMode>` with `RadioListTile<GlassMode>` per
  option; on change calls `glassModeProvider.notifier.setMode(value)` and shows
  feedback `'Glass set to ${value.label}'` (`'Full glass'` / `'Reduced blur'`).
- Lines 116, 140: two more `GlassCard`s (theme section, offline section).
- The same section is asserted by integration tests (see §8.3) and by
  `phase16_test.dart` group `'phase 1.6 settings'`.

### 7.4 Legacy (pre-glass) shared widgets — still present and used

`lib/shared/widgets/` (non-glass) is the Phase 1.5 component set; `DESIGN_SYSTEM.md`
§7b says "unchanged, still supported". Importer counts (excluding self):

| File | Classes | Importers in `lib/` |
|---|---|---|
| `cards.dart` (665 lines) | `StatusBadge`, `AssignmentCard`, `TimetableItem`, `SubjectCard`, `FacultyCard`, `AnnouncementCard`, `NotificationItem` | 19 |
| `app_card.dart` (150) | `AppCard`, `StatCard`, `SectionHeader` | 5 |
| `buttons.dart` (100) | `PrimaryButton`, `SecondaryButton` | 7 |
| `states.dart` (164) | `LoadingSkeleton`, `ErrorState`, `EmptyState` | 9 |
| `motion.dart` (122) | `FadeSlideIn`, `StaggeredEntrance` | 6 |
| `demo_banner.dart` (123) | `DemoBanner`, `OfflineBanner`, `ResponsiveBody` | (used by router shell) |
| `dialogs.dart` (176) | `ConfirmDialog`, `FilterBottomSheet` | 3 |
| `fields.dart` (127) | `SearchField`, `AppTextField` | 3 |
| `metric_card.dart` (206) | `DashboardMetricCard`, `AnimatedProgressRing` | **0 — dead code** |
| `page_header.dart` (72) | `PageHeader` | **0 — dead code** |

Note: the legacy set is still imported alongside glass (e.g. `cards.dart`
has 19 importers). 1.8 must decide per widget: keep, restyle, or delete —
and must delete or justify `metric_card.dart` / `page_header.dart` (0 importers).

### 7.5 Dashboard shared widgets (`dashboard_widgets.dart`, 739 lines)

All 15 classes are `Glass*`-named and glass-built; **the whole file must be
rebuilt** (or renamed + rewritten) in 1.8:

`GlassSectionHeader`, `GlassIconChip`, `GlassDashboardHeader`,
`GlassSummaryBar`, `GlassBarData`, `GlassBarChart`, `GlassTimetableRow`,
`GlassAssignmentRow`, `GlassAnnouncementRow`, `GlassPersonRow`,
`GlassAlertRow`, `GlassExamCountdownCard`, `GlassQuickActionTile`,
`GlassStatTile`.

---

## 8. Dashboard inventory — all 7 roles

`HomeScreen` (`features/dashboards/home_screen.dart`, 75 lines) switches on
`roleProvider` (`UserRole` enum: `superAdmin`, `institutionAdmin`, `principal`,
`hod`, `faculty`, `student`, `parent`) and renders the matching dashboard
inside a `KeyedSubtree`. Every dashboard is a `StatelessWidget` built from
`Glass*` widgets + `DemoData`.

### 8.1 Student — `features/dashboards/student_dashboard.dart` (498 lines)

`StudentDashboard` + private `_HeroCard`, `_QuickActions`.
Sections: hero card (greeting, attendance ring, streak) → quick actions
(Schedule, Tasks, AI Tutor, Alerts) → "Academic performance" (`GlassBarChart`
"Latest marks", marks/50, IA-1) → "My subjects" → "Upcoming assignments"
(`GlassAssignmentRow`s) → "Study planner" (tasks-left + "Open planner") →
"Upcoming assessments" + `GlassExamCountdownCard` → "Productivity" (progress
rings) → "Announcements" (`GlassAnnouncementRow`s).

### 8.2 Faculty — `features/dashboards/faculty_dashboard.dart` (355 lines)

`FacultyDashboard`. `GlassDashboardHeader` ("Good morning, {facultyName}",
"Computer Science · {academicYear}") → profile strip → 3 stat tiles
("Mark attendance", "Pending evaluations", "Assignments to review") →
"Today's teaching schedule" (`GlassTimetableRow`s) → "Assigned subjects" →
"Attendance summary" → "Pending assignment reviews" → "Upcoming examinations"
+ `GlassExamCountdownCard` → "Class performance" ("View class report") →
"Teaching load this week" (`GlassBarChart`, classes/day Mon–Fri) →
"Students in Section A" (`GlassPersonRow`s).

### 8.3 Parent — `features/dashboards/parent_dashboard.dart` (212 lines)

`ParentDashboard`. `GlassDashboardHeader` ("Good morning, Parent",
"Linked student · {institutionName}") → linked-student card (B.Tech CSE ·
Section A, admission no. RIT-2024-011, "On track" badge) → 2 `GlassStatTile`s
(Attendance, Fee balance) → "Today's classes" → "Upcoming exams" +
`GlassExamCountdownCard` → "Recent marks" (`GlassBarChart` "Marks by subject",
marks/50, IA-1) → "Announcements".

### 8.4 Institution Admin — `features/dashboards/institution_admin_dashboard.dart` (295 lines)

`InstitutionAdminDashboard` + private `_CalendarRow`.
`GlassDashboardHeader` ("Good morning, Institution Admin") → 4 stat tiles
(Total students, Faculty, Attendance today, Fee collection) → "Institution
overview" (`GlassBarChart` "Attendance analytics" + Today/Goal/Minimum +
`GlassSummaryBar`s: Attendance, Fees collected) → "Departments" → "Academic
calendar" (`_CalendarRow`s: "Fee installment 2 due", "Library hours extended")
→ "Academic alerts" → "Announcements" → "Quick navigation"
(`GlassQuickActionTile`s: Notifications, Schedule, …).
Note: `16bb200` scoped institution-admin quick-action finders to
`GlassQuickActionTile` — tests key on that type.

### 8.5 Principal — `features/dashboards/principal_dashboard.dart` (249 lines)

`PrincipalDashboard`. `GlassDashboardHeader` ("Good morning, Principal",
"{institutionName} · Academic oversight") → 4 stat tiles (Total students,
Faculty, Attendance today, Fee collection) → "Pending institutional actions"
("Action needed") → "Faculty activity" ("2 leave requests") → "Performance
trends" (`GlassBarChart` "Performance snapshot" + `GlassSummaryBar`s:
Attendance, Class avg., Fees; plus "Institution attendance", "Class average ·
Section A", "Fees collected") → "Department comparison" (demo-unavailable
placeholder) → "Announcements".

### 8.6 HOD — `features/dashboards/hod_dashboard.dart` (290 lines)

`HodDashboard` + private `_ApprovalRow`.
`GlassDashboardHeader` ("Good morning, Head of Department",
"Computer Science Department") → 4 stat tiles (Subjects, Faculty, Students
in Section A, Class average) → "Faculty assignments" → "Class performance" →
"Faculty teaching load" (`GlassBarChart`, sessions/week from demo timetable) →
"Subject attendance" → "Pending approvals" (`_ApprovalRow`s: "Faculty leave
requests" [`GlassStatusBadge` warning "Pending"], "Mid-term hall allocation")
→ "Examination preparation" + `GlassExamCountdownCard`.

### 8.7 Super Admin — `features/dashboards/super_admin_dashboard.dart` (265 lines)

`SuperAdminDashboard`. `GlassDashboardHeader` ("Good morning, Super Admin",
"Platform overview · All institutions") → 4 stat tiles (Institutions, Total
users, Total students, Faculty) → "Platform health" ("Not connected",
"Demo placeholder") → "Institution onboarding" → "Demo users by role"
(`GlassBarChart`, users count) → `GlassSummaryBar`s (Students, Faculty) →
"User management" → "Platform configuration" ("Backend not connected yet") →
"System announcements".

---

## 9. Baseline verification runs (all run 2026-12-09, nothing fixed)

### 9.1 `dart format --set-exit-if-changed lib test`

**PASS — exit 0.** `Formatted 67 files (0 changed)`.

### 9.2 `flutter analyze`

**PASS — exit 0. `No issues found!`** (ran in 18.6 s; `pub get` first,
31 packages have newer versions incompatible with constraints — informational
only).

### 9.3 `flutter test` — EXACT counts

- Final line: `01:39 +213 ~1: All tests passed!`
- **Total: 214 tests — 213 passed, 1 skipped, 0 failed. Exit 0.**
- Wall time ≈ 1 min 39 s.
- The 1 skipped test: `phase15_test.dart` → group `phase 1.5 responsive
  layouts` → `faculty dashboard renders at 320x568` (skipped by width
  guard `skip: skip320`; see `test/phase15_test.dart:385–400` — at 320 px
  wide the faculty dashboard is skipped, not weakened).

Per-file executed counts (from `flutter test --reporter json`, minus the
1 synthetic suite-loading pseudo-test per file; sums to 213 passed + 1 skipped):

| Test file | Executed | Passed | Skipped | Notes |
|---|---|---|---|---|
| `test/academic_calc_test.dart` | 9 | 9 | 0 | Pure unit tests (`academic_calc`), no UI |
| `test/app_test.dart` | 24 | 24 | 0 | App/root, navigation, role switching |
| `test/glass_contrast_test.dart` | 7 | 7 | 0 | **Glass-only.** WCAG contrast incl. "text on glass (worst-case orb overlap)" light + dark |
| `test/glass_test.dart` | 25 | 25 | 0 | **Glass-only.** 23 widget + 2 unit tests (see §9.4) |
| `test/phase15_goldens_test.dart` | 5 | 5 | 0 | Golden PNGs (pre-glass screens) |
| `test/phase15_screenshots_test.dart` | 11 | 11 | 0 | Screenshot PNGs (pre-glass) |
| `test/phase15_test.dart` | 36 | 35 | 1 | Phase 1.5 widget tests (see skipped test above) |
| `test/phase16_goldens_test.dart` | 7 | 7 | 0 | Golden PNGs (glass) |
| `test/phase16_screenshots_test.dart` | 22 | 22 | 0 | Screenshot PNGs (glass) |
| `test/phase16_test.dart` | 58 | 58 | 0 | Phase 1.6 widget tests — **heavily glass-dependent** (see §9.4) |
| `test/theme_demo_data_test.dart` | 10 | 10 | 0 | Theme/demo-data unit tests (1 line mentions glass) |
| **Total** | **214** | **213** | **1** | |

**Golden/screenshot tests:** 4 files use `matchesGoldenFile` —
`phase15_goldens_test.dart`, `phase15_screenshots_test.dart`,
`phase16_goldens_test.dart`, `phase16_screenshots_test.dart`
(45 executed tests, 47 golden PNGs under `test/goldens/`: 30 `phase16_*`
glass goldens + 17 pre-glass goldens). **Every golden will change in 1.8**
and must be regenerated, not hand-edited.

**Integration tests (NOT run by `flutter test`; need emulator/device):**
`integration_test/app_test.dart` — 28 `testWidgets`; `integration_test/screenshots_test.dart` — 12 `testWidgets`
(12-stop screenshot walk). Last green run: GitHub Actions #48326381633
(2026-12-09). See `docs/phases/emulator-qa-report.md`.

### 9.4 Glass-dependent tests in detail

- **`test/glass_test.dart`** (25 tests): `GlassSurface` full vs reduced blur
  (`BackdropFilter` count assertions: full = 1 scoped filter, reduced = 0,
  opaque fill), tap + semantics, scaffold+card composition "exactly one blur",
  default-to-full with no scope, nested-scope override, `GlassCard`/
  `GlassPanel`/`GlassMetricCard`/`GlassChartContainer`/`GlassAppBar`/
  `GlassNavigationBar` (+ `.floating` pill)/`GlassFloatingActionButton`/
  `GlassDialog.show`/`showGlassBottomSheet`/`GlassSearchField`/
  `GlassInputField`/`GlassStatusBadge` (every tone)/`GlassProgressIndicator`/
  `GlassNotificationTile`/`GlassProfileCard`, dark-glass shell, 2 unit tests
  (motion tokens in bands; blur radii ordered secondary < primary < floating).
- **`test/glass_contrast_test.dart`** (7 tests): luminance helper + light/dark
  text-on-plain, **text-on-glass worst-case orb overlap** (light + dark),
  colour-role pairs. The two "text on glass" tests are glass-specific.
- **`test/phase16_test.dart`** (58 executed; 51 lines mention `Glass`):
  groups `phase 1.6 glass variants` (variant × mode matrix over
  `GlassSurface`/`GlassCard`, `GlassMaterial` full-vs-reduced recipe,
  `GlassTokens.fallbackFill`), `phase 1.6 glass in the app`, plus glass-mode
  helpers `_FixedGlassMode` / `_LiveGlassMode` and `pumpGlass(...)` used
  across the file (settings, navigation, onboarding, schedule, tasks,
  attendance, dialogs/sheets, accessibility). Any test that pumps the app
  goes through `GlassModeScope`/`glassModeProvider`.
- **`test/phase15_test.dart`** (8 lines mention glass): pre-glass tests that
  still pump the glass shell — will need pump-helper updates, not deletion.
- **`test/theme_demo_data_test.dart`** (1 glass line): token-level reference.
- **`integration_test/app_test.dart`**: imports `glass_provider.dart`;
  group `'glass and theme'` asserts full mode renders `BackdropFilter` blurs,
  switching to Reduced in Settings shows `'Glass set to Reduced blur'`,
  persists `student_os.glass_mode = 'reduced'`, and re-pump reads the live
  provider; also asserts `'Glass effect'` / `'Full glass'` text exists
  (lines 194–229, 486–487) and scopes finders to `GlassQuickActionTile`
  (lines 555, 561).
- **`integration_test/helpers.dart`**: imports `glass_provider.dart`;
  `_FixedGlassMode extends GlassNotifier` pins the mode for tests.
- **`integration_test/screenshots_test.dart`**: 12-stop walk includes a
  `reduced_blur_mode.png` stop (see `dist/emulator-qa/screenshots/`).
- **Test-side glass references total: 283 matching lines** across 11 files
  (`test/` + `integration_test/`).

---

## 10. Local APK copies (`dist/android/`, git-ignored)

| File | Bytes | SHA-256 | Notes |
|---|---|---|---|
| `StudentOS-0.1.0-debug.apk` | 150,173,461 | `b3fbe0eb…118db` | Phase 1.7 debug build (run 48280224995) |
| `StudentOS-0.1.0-ui-refined-debug.apk` | 150,292,693 | `7545b05a…9e9906` | UI-refined debug build |
| `StudentOS-0.1.0-emulator-qa-debug.apk` | 151,845,412 | `66e79fa5…1b5445` | Emulator-QA build (run #48326381633) |
| `StudentOS-0.1.0-glassmorphic-debug.apk` | 151,845,412 | `66e79fa5…1b5445` | **Identical bytes to emulator-qa APK** (same SHA-256) |
| `StudentOS-0.1.0-final-debug.apk` | 151,845,412 | `27757bb2…a7c58c` | Final debug build (run 48330511203) — same size, different hash |
| `StudentOS-v0.1.0-release.apk` | 50,177,855 | `76c9f087…e7235a` | v0.1.0 release APK (GitHub Release) |

Full SHA-256 values: debug `b3fbe0ebe66a7d8266719ebbfe485ffae07c39cf5f0e31c10c353757b6f118db`;
ui-refined `7545b05ac3c3b4ad70a097ef41a5f184f13b4924d4a9e990610c69df19c754e6`;
emulator-qa + glassmorphic `66e79fa5ca54e0c37f7b57c74443b5385db0b42fdabd67dfa9ce4ba20f1b5445`;
final `27757bb212a64e15fa59030412cbea5440c73c986a5edcf5bf8a606a7c58c438`;
release `76c9f087ec497690b5c753a5855f741ba74397b569e362b7e7235a4399ecec97`.

Also under `dist/`: `dist/emulator-qa/` (logcat.txt, qa-info.txt, `screenshots/`
with 13 PNGs incl. `reduced_blur_mode.png`, `student_dashboard_dark/light.png`)
and `dist/screenshots-temp/` (4 PNGs). None of this is tracked in git.

---

## 11. Redesign impact list (what 1.8 must change or delete)

### 11.1 Delete outright (glass-only, no non-glass use)

| File | Why |
|---|---|
| `lib/shared/widgets/glass/glass.dart` | Barrel — dies with the library |
| `lib/shared/widgets/glass/glass_surface.dart` | `GlassSurface` / `GlassMaterial` — blur primitive |
| `lib/shared/widgets/glass/glass_scaffold.dart` | `GlassBackground` (gradient+orbs) / `GlassScaffold` |
| `lib/shared/widgets/glass/glass_cards.dart` | `GlassCard`, `GlassPanel`, `GlassMetricCard`, `GlassChartContainer` |
| `lib/shared/widgets/glass/glass_chrome.dart` | `GlassAppBar`, `GlassNavigationBar`, `GlassFloatingActionButton` |
| `lib/shared/widgets/glass/glass_fields.dart` | `GlassSearchField`, `GlassInputField` |
| `lib/shared/widgets/glass/glass_overlays.dart` | `GlassDialog`, `GlassBottomSheet` |
| `lib/shared/widgets/glass/glass_tiles.dart` | `GlassStatusBadge`, `GlassProgressIndicator`, `GlassNotificationTile`, `GlassProfileCard` |
| `lib/core/providers/glass_provider.dart` | `GlassMode`, `GlassNotifier`, `glassModeProvider`, `GlassModeScope` |
| `test/glass_test.dart` | 25 glass-only tests — delete; replace with surface-system component tests |
| `test/glass_contrast_test.dart` | 7 tests — delete the 2 "text on glass" tests; keep/adapt the luminance helper + plain-surface + colour-role tests into the new contrast test (or fold into the new theme test) |

### 11.2 Modify — every file importing the glass barrel (19 files)

All of these import `shared/widgets/glass/glass.dart` and use `Glass*`
widgets; each must be migrated to the new surface components:

- `lib/app/app.dart` — remove `GlassModeScope` + `glassModeProvider` watch
- `lib/app/router.dart` — rebuild `_AppShell`: `GlassScaffold` →
  surface scaffold; `GlassNavigationBar` → surface nav bar
- `lib/features/dashboards/home_screen.dart` — (imports glass via dashboards; verify on edit)
- `lib/features/dashboards/dashboard_widgets.dart` — **full rewrite** (all 15 classes are `Glass*`)
- `lib/features/dashboards/student_dashboard.dart`
- `lib/features/dashboards/faculty_dashboard.dart`
- `lib/features/dashboards/parent_dashboard.dart`
- `lib/features/dashboards/institution_admin_dashboard.dart`
- `lib/features/dashboards/principal_dashboard.dart`
- `lib/features/dashboards/hod_dashboard.dart`
- `lib/features/dashboards/super_admin_dashboard.dart`
- `lib/features/onboarding/onboarding_screen.dart`
- `lib/features/onboarding/role_picker_screen.dart`
- `lib/features/schedule/schedule_screen.dart`
- `lib/features/tasks/tasks_screen.dart`
- `lib/features/ai_assistant/ai_screen.dart`
- `lib/features/attendance/attendance_marking_screen.dart`
- `lib/features/profile/profile_screen.dart`
- `lib/features/profile/settings_screen.dart` — **plus remove the "Glass effect" section** (lines 30–31, 45, 82–106) and the `glassModeProvider` watch
- `lib/features/notifications/notifications_screen.dart`

### 11.3 Modify — theme / tokens

- `lib/core/theme/tokens.dart` — remove `GlassVariant` (line 238) and
  `GlassTokens` (line 255+) + glass blur/motion recipes; add surface tokens
  (elevations, surface tints, borders for the "Calm Academic Premium" system).
  Keep `AppTokens` and `AppMotion` (adapt values as the new system requires).
- `lib/core/theme/app_theme.dart` — remove/adjust the 8 glass references;
  verify light/dark `ColorScheme`s still read correctly on opaque surfaces.
- `lib/core/theme/typography.dart` — keep; extend only if the new system
  needs new styles.
- `DESIGN_SYSTEM.md` (root, 457 lines) — rewrite §2 (Glass material) and
  §7a (Glass components); update §7b legacy note; re-verify §1e contrast
  numbers against opaque surfaces.

### 11.4 Tests to update (not delete)

| Test file | Action |
|---|---|
| `test/phase16_test.dart` (58 tests) | Heavy rework: delete `glass variants` + `glass in the app` groups and the `_FixedGlassMode`/`_LiveGlassMode`/`pumpGlass` helpers; rewrite the remaining groups (navigation, onboarding, schedule, tasks, attendance, settings, text scaling, responsive, dialogs/sheets, a11y, states) against the surface shell. The "settings" group must drop the glass-mode assertions. |
| `test/phase16_goldens_test.dart` (7) + `test/phase16_screenshots_test.dart` (22) | Regenerate **all** goldens/screenshots against the new UI (do not edit PNGs by hand). The `phase16_*` golden filenames stay valid only if the same screens are captured. |
| `test/phase15_goldens_test.dart` (5) + `test/phase15_screenshots_test.dart` (11) | Regenerate — they pump the app shell, which changes. |
| `test/phase15_test.dart` (36) | Update pump helpers (they go through the glass shell today); keep the 1 skipped 320 px faculty test skipped unless the redesign fixes that layout. |
| `test/app_test.dart` (24) | Update app-pump helpers / navigation assertions for the new shell. |
| `test/theme_demo_data_test.dart` (10) | Update the 1 glass token reference; keep the rest. |
| `test/academic_calc_test.dart` (9) | **No change** (pure logic, no UI). |
| `integration_test/app_test.dart` (28) | Delete the `'glass and theme'` group (BackdropFilter + "Glass effect" + `student_os.glass_mode` persistence assertions); re-scope the `GlassQuickActionTile` finders (lines 555, 561) to the new tile type; update Settings assertions. |
| `integration_test/helpers.dart` | Delete `_FixedGlassMode` + the `glass_provider.dart` import; replace the glass-mode pump parameter with the new theming pump (if any). |
| `integration_test/screenshots_test.dart` (12) | Drop/replace the `reduced_blur_mode.png` stop; re-run the walk on the new UI. |
| `test/test_helpers.dart`, `test/phase15_helpers.dart` | Check for glass-mode pump parameters (phase16's helpers live inside `phase16_test.dart` itself) and update. |

### 11.5 Docs / artefacts to update or regenerate

- `DESIGN_SYSTEM.md` — rewrite (see §11.3).
- `docs/phases/phase-1.6-report.md` and `docs/phases/phase-1.6/` — historical;
  do not rewrite, but 1.8's report must state that 1.6 goldens/screenshots are
  superseded.
- `README.md`, `CHANGELOG.md`, `docs/` roadmap — record the 1.8 redesign and
  the removal of the GlassMode setting.
- `dist/android/` — after 1.8, build a new debug APK; the `*-glassmorphic-*`
  APK name must not be reused for the new build.
- `dist/emulator-qa/screenshots/` — the 13 PNGs (incl. `reduced_blur_mode.png`)
  are 1.6 artefacts; regenerate on the next emulator-QA run.

### 11.6 Settings / persistence migration

- SharedPreferences key `student_os.glass_mode` becomes orphaned when
  `glass_provider.dart` is deleted. 1.8 should either leave the stale key
  (harmless, 1 string) or remove it once in `PrefsService` — record the
  decision in the 1.8 report. No user data depends on it.
- The Settings screen loses the "Glass effect" section entirely; theme
  (light/dark/system) and offline toggle remain.

### 11.7 Non-glass decisions for 1.8 (flagged, not decided here)

- Legacy `lib/shared/widgets/` components (`cards.dart`, `app_card.dart`,
  `buttons.dart`, `dialogs.dart`, `fields.dart`, `states.dart`, `motion.dart`,
  `demo_banner.dart`) are still imported alongside glass — decide per widget
  whether the surface system replaces or restyles them.
- `lib/shared/widgets/metric_card.dart` (`DashboardMetricCard`,
  `AnimatedProgressRing`) and `lib/shared/widgets/page_header.dart`
  (`PageHeader`) have **0 importers** — dead code; delete unless 1.8 reuses them.
- `themeProvider` (light/dark/system) is kept; the surface system must still
  ship both themes and pass the contrast tests.

---

## 12. Surprises / contradictions vs the brief

1. **No contradictions on HEAD, versions, or test counts.** HEAD is still
   `1a49028`; Flutter 3.35.7 / Dart 3.9.2 confirmed by running them; widget
   tests are 214 total (213 passed + 1 skipped), matching the brief's "214";
   integration 28 + 12-stop walk confirmed by file inspection (not re-run
   here — they need the emulator).
2. **Flutter is not on PATH.** `flutter`/`dart` were `command not found`;
   the SDK lives at `~/flutter/bin`. Implementation agents must prepend
   `~/flutter/bin` to `PATH` (or use the absolute path).
3. **`dist/` is git-ignored, not tracked.** The brief said "current local APK
   copies" — they exist locally only; nothing under `dist/` will survive a
   fresh clone. The two identical-SHA APKs (`emulator-qa` and `glassmorphic`,
   both `66e79fa5…`) are the same build under two names.
4. **The skipped test is in `phase15_test.dart`, not `phase16_test.dart`.**
   It is the 320 px faculty-dashboard responsive test (`skip: skip320`).
   (A `phase16_test.dart` line mentioning "Skip on page 1" is a test *name*,
   not a skipped test.)
5. **`DESIGN_SYSTEM.md` lives at the repo root** (457 lines), not under
   `docs/` — it is the authoritative glass-system doc and must be rewritten.
6. **Legacy Phase 1.5 widgets coexist with glass** (`cards.dart` still has
   19 importers) — the redesign is not a clean "glass vs nothing" swap;
   1.8 must decide the fate of the legacy set too. Two legacy files are
   already dead code (`metric_card.dart`, `page_header.dart`, 0 importers).
7. **Test-definition count (184) ≠ executed count (214).** The difference is
   loop-generated tests (variant × mode matrices in `phase16_test.dart`,
   per-size/per-screen loops in the screenshot tests). Executed counts in
   §9.3 are the authoritative baseline.
8. **Phase 2 drafts verified untouched** — still exactly the two untracked
   files from `git status`; nothing in this audit modified them.
