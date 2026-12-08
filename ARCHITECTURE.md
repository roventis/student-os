# ARCHITECTURE.md — Student OS

## 1. Overview

Student OS is a Flutter Android application (Phase 1: UI foundation +
design system, demo data only) that will grow into a full education
ecosystem with a Python FastAPI + PostgreSQL backend (Phase 2+).

**Stack (Phase 1, verified on this machine)**

| Layer | Choice | Version |
|---|---|---|
| Language / framework | Flutter / Dart | 3.35.7 / 3.9.2 |
| State management | flutter_riverpod | 2.6.1 |
| Navigation | go_router | 14.8.1 |
| Dates / formatting | intl | 0.20.3 |
| Simple persistence | shared_preferences | 2.5.5 |
| Secure storage (reserved) | flutter_secure_storage | 9.2.4 |
| Lints | flutter_lints | 5.0.0 |
| Android | SDK 34.0.0, build-tools 34.0.0, OpenJDK 17.0.21.1 | — |

No backend, AI provider, or database package is bundled in Phase 1.
`flutter_secure_storage` is declared so Phase 2 token storage has a
pinned, resolved dependency; it is not yet called by any code path.

## 2. Structure — feature-first, Clean Architecture-lite

```
lib/
  main.dart            entry: PrefsService.init() -> ProviderScope -> app
  app/
    app.dart           MaterialApp.router (theme/darkTheme/themeMode)
    router.dart        GoRouter, redirect rules, StatefulShellRoute
  core/
    theme/             tokens + explicit light/dark ColorSchemes
    providers/         NotifierProviders: theme, role, onboarding,
                       tasks, offline (+ router refresh notifier)
    models/            UserRole enum + permission notes, demo models
    services/          PrefsService (SharedPreferences wrapper)
    utils/             academic_calc.dart — pure functions, unit tested
    demo_data.dart     the ONLY file holding demo values
  features/<name>/     one folder per feature, screens own their UI
  shared/widgets/      cross-feature components (cards, states, banners)
```

Rules:

- Screens never hardcode colours, radii or spacing — tokens or `Theme.of`.
- All demo values live in `core/demo_data.dart`; no screen invents numbers.
- Providers hold UI state only. No provider talks to a network.
- Navigation is the single source of truth for routes (`router.dart`).

## 3. Navigation

GoRouter with a `StatefulShellRoute.indexedStack` (5 bottom-nav branches):
`/home`, `/schedule`, `/tasks`, `/ai`, `/profile`. Pushed routes:
`/onboarding`, `/role-picker`, `/settings`, `/notifications`,
`/attendance-mark`.

Redirect (re-evaluated via a `ChangeNotifier` refresh listener):

- onboarding unseen → `/onboarding`
- onboarding seen, no role → `/role-picker`
- otherwise → requested route

## 4. State

- `themeProvider` — `AppThemeMode {system, light, dark}`, persisted.
- `roleProvider` — `UserRole?`, persisted. Drives which dashboard renders.
- `onboardingProvider` — `bool seen`, persisted.
- `tasksProvider` — in-memory `List<DemoTaskItem>` (add/toggle/remove).
- `offlineProvider` — manual offline simulation flag (Phase 1 demo only).

Persistence: `PrefsService` wraps SharedPreferences, initialised in
`main()` before `runApp`. In widget tests it is never initialised and all
calls safely no-op, so providers fall back to defaults.

## 5. Theming

Explicit light and dark `ColorScheme`s (not seed-generated) so each theme
is independently controllable. `ThemeData(useMaterial3: true)`, M3 type
scale, system font (Roboto on Android — no downloaded fonts, so the APK
never fails on a missing asset). Theme mode follows the Settings choice.

## 6. Data flow (Phase 1)

```
DemoData (static consts) -> screens (read-only)
User taps -> Riverpod Notifier -> local state -> rebuild
Theme/role/onboarding -> PrefsService -> SharedPreferences
```

There is no repository layer yet: Phase 2 adds `data/` (Dio client,
repositories, DTOs) behind the same feature folders, and Phase 2/11 adds
Drift/SQLite for offline persistence. Tasks and attendance state are
in-memory in Phase 1 and are the first candidates for that migration.

## 7. Decisions (with reasons)

| Decision | Reason |
|---|---|
| Riverpod `NotifierProvider` (not Bloc) | Matches the flutter-dev skill's simple-state pattern; less boilerplate for Phase 1 scope |
| GoRouter `StatefulShellRoute` | Keeps each tab's state alive across tab switches |
| Explicit ColorSchemes | Light/dark must diverge (navy dark theme), seed colours cannot express that |
| No Drift in Phase 1 | Task brief defers SQLite to Phase 2/11; SharedPreferences covers theme/role/onboarding |
| No custom font | Avoids asset/download failure modes; Roboto is the Android default |
| Demo data in one file | Single deletion point when the backend lands; screens cannot hide invented values |
| `Size(0, 48)` button minimums | `Size.fromHeight` sets infinite min width and crashes buttons in Rows (found by test) |

## 8. What Phase 1 deliberately does NOT do

- No authentication, no tokens, no API calls, no secrets in source.
- No role enforcement (documented permission notes only; backend RBAC in
  Phase 2 — see SECURITY.md).
- No offline sync engine (manual offline toggle only; real sync in Phase 11).
- No AI provider calls (canned local replies; provider layer in Phase 8).
