# DEVELOPMENT_ROADMAP.md — Student OS

Phases are sequential gates: a phase starts only when the previous one
meets its acceptance criteria (build + tests + docs + review).

## Phase 0 — Discovery & Architecture ✅ COMPLETE (2026-12-08)

- Toolchain verified: Flutter 3.35.7 / Dart 3.9.2, OpenJDK 17.0.21.1,
  Android SDK 34.0.0.
- Skills inspected and selected (see `docs/skills/skill-audit.md`).
- Architecture, entities, permission matrix, plan, risks documented.
- Report: `docs/phases/phase-0-report.md`.

## Phase 1 — Mobile Foundation & Design System ✅ COMPLETE (2026-12-08)

- Android-only Flutter scaffold, premium M3 design system (light/dark),
  reusable components, GoRouter navigation, onboarding, 7-role picker,
  role dashboards (demo data), schedule, tasks, AI placeholder, profile,
  settings, notifications, attendance-marking UI.
- 43 tests passing, `flutter analyze` clean, debug APK built.
- Report: `docs/phases/phase-1-report.md`.

## Phase 2 — Authentication & User Management (NEXT)

- FastAPI + PostgreSQL backend, Alembic migrations, JWT + refresh rotation.
- Login, invitation/registration, forgot password, secure sessions.
- RBAC enforced server-side; tenant isolation; user profiles; institution
  joining workflow. Mobile: Dio client, secure token storage, auth screens.
- Acceptance: login flow end-to-end against the real backend; a student
  role demonstrably cannot call admin endpoints (403).

## Phase 3 — Institution & Student Management

- Institutions, departments, courses, classes, subjects, academic years.
- Student admission/enrollment, faculty records, documents, announcements.

## Phase 4 — Faculty, Timetable & Attendance

- Timetable with conflict detection; fast attendance marking (real API);
  leave workflow; low-attendance warnings.

## Phase 5 — Assignments, Examinations & Results

- Assignment creation/submission; marks entry; configurable grading
  scales; result publication; downloadable reports.

## Phase 6 — Fees & Financial Records

- Fee structures, installments, payment history, receipts, reminders,
  scholarships/concessions. Gateway behind an isolated interface; no card
  data stored.

## Phase 7 — Student Productivity

- Tasks, notes, study planner, flashcards, quizzes, Pomodoro, goals,
  analytics — device-first with sync.

## Phase 8 — AI Study Assistant

- Provider-independent server-side AI layer; explain/summarise/questions/
  flashcards/revision plans; verified-vs-generated labelling; usage limits.

## Phase 9 — Parent Access & Communication

- Parent linking + verification; linked-student-only views; messaging and
  notices.

## Phase 10 — Analytics & Reports

- Institution/faculty/student analytics; exportable reports.

## Phase 11 — Security, Offline Sync & Performance

- Audit pass, Drift/SQLite offline store, sync queue with explicit
  conflict resolution, performance profiling on low-end devices.

## Phase 12 — Final Android Release

- Release signing, R8, Play listing assets, release testing, staged rollout.
