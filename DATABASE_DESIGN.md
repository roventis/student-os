# DATABASE_DESIGN.md — Student OS (PLANNED — not implemented)

> **Status: design only.** Phase 1 ships no database. This schema is the
> Phase 3 target for the FastAPI + PostgreSQL backend (server) and the
> Drift/SQLite offline store (device, Phase 2/11). Do not treat any table
> below as existing yet.

## 1. Principles

- **Multi-tenancy first:** every institutional row carries `institution_id`;
  all queries are scoped by it. No endpoint ever returns cross-institution
  rows.
- **Configurable grading:** grading scales are rows, not code. Marks store
  raw scores; grades are derived from the institution's active scale.
- **Official records are append-audited:** attendance, marks and fee
  records are never silently overwritten; corrections are new rows with a
  supersedes link + audit entry.
- **Soft delete** (`deleted_at`) for people-facing records; hard delete only
  via a retention job.

## 2. Core tables (PostgreSQL, Phase 3+)

### Identity & tenancy
- `institutions` — id, name, code, timezone, settings (JSONB), created_at
- `users` — id, institution_id (nullable for platform super admins), email
  (unique per institution), password_hash, role, status, created_at
- `roles` / `permissions` / `role_permissions` — granular RBAC seed data
- `parent_links` — id, parent_user_id, student_id, relationship, verified_at
  (parents see ONLY linked students)

### Academic structure
- `academic_years` — id, institution_id, label, starts_on, ends_on, active
- `semesters` — id, academic_year_id, label, starts_on, ends_on
- `departments` — id, institution_id, name, code, hod_user_id
- `courses` — id, department_id, name, code, duration_years
- `classes` — id, course_id, semester_id, section, room_id
- `subjects` — id, department_id, code, name, credits
- `class_subjects` — id, class_id, subject_id, faculty_user_id
- `rooms` — id, institution_id, label, capacity

### People
- `students` — id, institution_id, user_id, admission_no (unique per
  institution), course_id, class_id, status, joined_on
- `faculty` — id, institution_id, user_id, employee_id, department_id
- `documents` — id, owner_type, owner_id, kind, storage_key, uploaded_by

### Attendance (Phase 4)
- `attendance_sessions` — id, class_subject_id, held_on, marked_by
- `attendance_records` — id, session_id, student_id, state
  (`present|absent|late|excused`), marked_at, source (`online|offline_sync`)
- `leave_requests` — id, student_id, from_date, to_date, reason, status,
  decided_by

### Examinations & results (Phase 5)
- `grading_scales` — id, institution_id, label, bands (JSONB: min %, grade,
  points), active
- `examinations` — id, institution_id, semester_id, title, kind
  (`internal|semester|assignment`), starts_on
- `marks` — id, examination_id, subject_id, student_id, score, max_score,
  entered_by, supersedes_id (nullable), entered_at
- `results` — derived per student/examination (grade, GPA) — computed, not
  hand-edited

### Fees (Phase 6)
- `fee_structures` — id, institution_id, course_id, academic_year_id,
  components (JSONB), total
- `fee_records` — id, student_id, fee_structure_id, total, paid, balance,
  due_date
- `payments` — id, fee_record_id, amount, method, reference, receipt_no,
  paid_at (no card data — gateway references only)
- `concessions` — id, student_id, kind, amount, approved_by

### Productivity (Phase 7, device-first, optional sync)
- `tasks` — id, user_id, title, done, due_at, created_at, updated_at,
  sync_state
- `notes`, `flashcards`, `study_sessions` — user-owned, same sync pattern

### AI (Phase 8)
- `ai_conversations` — id, user_id, title, created_at
- `ai_messages` — id, conversation_id, role, body, sources (JSONB),
  verified_institutional (bool)
- `ai_usage` — id, user_id, tokens, day (rate limiting)

### Comms & audit
- `announcements` — id, institution_id, title, body, audience, published_by
- `audit_log` — id, institution_id, actor_id, action, entity, entity_id,
  before/after (JSONB), at

## 3. Device store (Drift/SQLite, Phase 2/11)

Mirrors of `tasks`, `notes`, cached timetable, cached announcements and
queued mutations (`sync_queue`: id, entity, op, payload, created_at,
conflict_status). Official records (attendance/marks/fees) are cached
read-only on device; the device never overwrites the server copy.

## 4. Migrations

Alembic (server) + Drift migrations (device). Every migration is
reversible and reviewed; no destructive migration without a backup note.
