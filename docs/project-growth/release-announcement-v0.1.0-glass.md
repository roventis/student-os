# Student OS v0.1.0 — Glassmorphic UI (Phase 1.6)

> **DRAFT — not published.** Prepared 2026-12-09 for owner approval before posting anywhere.

## What this is

Student OS is an Android-only education management + student productivity app
built with Flutter by Roventis Technologies. Phase 1.6 is a complete
glassmorphic UI/UX redesign of the app that shipped in v0.1.0.

Repo: https://github.com/roventis/student-os
Release APK: https://github.com/roventis/student-os/releases/tag/v0.1.0

## What changed in Phase 1.6

- New frosted-glass design system: dark glass showcase theme
  (`#080D20` / `#101A35`, indigo `#5146D8`, violet `#8378FF`, cyan `#54C8E8`)
  plus a separately designed light glass theme — not an inversion of the dark one.
- Glass component library with three variants (primary σ20, secondary σ12,
  floating σ24); one scoped `BackdropFilter` per surface, enforced by test.
- All 7 role dashboards redesigned in glass (Super Admin, Institution Admin,
  Principal, HOD, Faculty, Student, Parent) and all screens redesigned.
- Reduced-blur / opaque fallback via a persisted GlassMode setting, with a new
  Settings control ("Glass effect: Full / Reduced"). Contrast verified
  numerically against WCAG 2.2 AA.
- Fixed: completed tasks now stay visible, toggleable, and deletable
  (previously the "all done" state hid them) — covered by a regression test.
- Charts are Flutter-native; no new dependencies were added.

## What the app does today (honest scope)

- Onboarding + 7-role picker; role dashboards for Student, Faculty,
  Institution Admin, and Parent.
- Schedule (daily/weekly), Tasks, AI study assistant, attendance marking,
  Profile, Settings, Notifications.
- Material 3 light + dark themes; 214 automated tests (212 passed, 2 skipped
  on documented test-font artifacts, 0 failed); CI green.
- Before/after comparisons for the redesign live under
  `docs/phases/phase-1.6/screenshots/`.

## What it does NOT do yet — please read before installing

- **Demo data only.** The build shows clearly-labelled demo data. There is
  no backend yet: no login, no real records, no sync, no real AI.
  The AI assistant gives canned local demo replies.
- **No release keystore yet.** The v0.1.0 APK is signed with the debug
  keystore (Flutter fallback). Treat it as a demo/preview build, not a
  production release.
- **Android only.** No iOS, web, or desktop build.
- **No on-device verification yet.** Screenshots are golden renders from
  automated tests; the UI has not yet been verified on a physical device,
  and TalkBack behaviour is asserted in tests only. Frame times on low-end
  Android have not been measured (blur cost is governed by a design
  contract, not measured).

## Install (Android)

1. Download `StudentOS-v0.1.0-release.apk` from
   [GitHub Releases](https://github.com/roventis/student-os/releases/tag/v0.1.0).
2. On your Android phone, allow installs from your browser/files app, then
   open the APK. Or: `adb install StudentOS-v0.1.0-release.apk`

Verify before installing:

- Package: `com.roventis.student_os`
- Size: 50,177,855 bytes
- SHA-256: `76c9f087ec497690b5c753a5855f741ba74397b569e362b7e7235a4399ecec97`

## What's next

Phase 2 (auth + backend) has **not** started and needs separate owner
authorization. The roadmap in the README (Phases 0–12) is the governing plan.

## Feedback welcome

Issues and pull requests are open on the repo. Please read
`CONTRIBUTING.md` first, and note the good-first-issue label for small
starter tasks. No fake growth, no bots — real feedback only, please.
