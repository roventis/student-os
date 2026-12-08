# API_CONTRACTS.md — Student OS (PLANNED — not implemented)

> **Status: contract draft only.** Phase 1 ships no backend and no HTTP
> client. These endpoints are the Phase 2 target so mobile and backend work
> can proceed against one contract. Nothing below is callable yet.

## 1. Conventions

- Base: `https://api.studentos.roventis.example/api/v1` (placeholder host —
  real host decided in Phase 2).
- Auth: `Authorization: Bearer <JWT>` (short-lived access token) +
  rotating refresh token (`POST /auth/refresh`). Tokens in secure storage
  on device, never in code.
- All responses: JSON. Errors: `{ "error": { "code", "message" } }`.
- Pagination: `?page=&page_size=`; list responses
  `{ "items": [...], "total": n, "page": p, "page_size": s }`.
- Multi-tenancy: the server derives `institution_id` from the JWT; clients
  never pass another institution's id.
- Versioning: `/api/v1` prefix; breaking changes bump the version.

## 2. Auth & users (Phase 2)

| Method | Endpoint | Notes |
|---|---|---|
| POST | `/auth/login` | email + password → access/refresh tokens |
| POST | `/auth/refresh` | rotate refresh token |
| POST | `/auth/logout` | revoke refresh token |
| POST | `/auth/forgot-password` | email reset link |
| POST | `/auth/reset-password` | token + new password |
| GET | `/auth/me` | current user + role + institution |
| POST | `/auth/invitations` | admin invites a user (role-scoped) |
| POST | `/auth/invitations/{id}/accept` | set password, join institution |
| GET | `/users` | list users (admin; paginated, filters) |
| GET/PATCH | `/users/{id}` | profile read/update (self or admin) |

## 3. Institution structure (Phase 3)

`GET/POST /institutions`, `GET/PATCH /institutions/{id}`,
`GET/POST /institutions/{id}/departments`,
`GET/POST /departments/{id}/courses`,
`GET/POST /courses/{id}/classes`,
`GET/POST /classes/{id}/subjects`,
`GET/POST /institutions/{id}/announcements`,
`GET /academic-years`, `GET /semesters`.

## 4. Students & faculty (Phase 3)

`GET/POST /students` (filters: class, status, search),
`GET/PATCH /students/{id}`, `POST /students/{id}/enroll`,
`GET /students/{id}/attendance`, `GET /students/{id}/results`,
`GET/POST /faculty`, `GET/PATCH /faculty/{id}`,
`GET /faculty/{id}/schedule`.

## 5. Attendance & timetable (Phase 4)

| Method | Endpoint | Notes |
|---|---|---|
| GET | `/timetable?class_id=&week=` | daily/weekly |
| GET | `/timetable/conflicts` | conflict detection report |
| POST | `/attendance/sessions` | open a marking session |
| POST | `/attendance/sessions/{id}/records` | bulk mark (present/absent/late/excused) |
| GET | `/attendance/students/{id}?month=` | history + percentage |
| POST | `/leave-requests` | student applies |
| POST | `/leave-requests/{id}/decide` | faculty approves/rejects |

## 6. Examinations & results (Phase 5)

`POST /examinations`, `POST /examinations/{id}/marks` (bulk entry),
`GET /results/students/{id}`, `GET /results/students/{id}/report`
(downloadable PDF), `GET /grading-scales`, `POST /grading-scales`.

## 7. Fees (Phase 6)

`GET /fee-structures`, `GET /fees/students/{id}`,
`POST /fees/{id}/payments` (gateway reference only — never card data),
`GET /fees/{id}/receipt`, `GET /fees/overview` (admin collection stats).

## 8. Productivity (Phase 7)

`GET/POST/PATCH/DELETE /tasks`, `GET/POST /notes`,
`GET/POST /flashcards`, `POST /study-sessions` — all user-scoped, with
`updated_at`-based sync (device queue wins only for user-owned data).

## 9. AI assistant (Phase 8)

| Method | Endpoint | Notes |
|---|---|---|
| POST | `/ai/chat` | `{ conversation_id?, message }` → reply + `sources[]` + `verified` flag |
| GET | `/ai/conversations` | history list |
| POST | `/ai/summarise` | authorised material only |
| POST | `/ai/practice-questions` | topic → questions |
| POST | `/ai/revision-plan` | exam date + subjects → plan |

Rules: AI keys live server-side; responses label verified institutional
facts vs generated suggestions; the API never returns grades, attendance,
fees or exam dates through the AI path — those come from their own
authorised endpoints.

## 10. Parents, analytics, sync (Phases 9–11)

`GET /parents/linked-students`, `GET /parents/students/{id}/summary`,
`GET /analytics/institution`, `GET /analytics/classes/{id}`,
`POST /sync/push` (device queue), `GET /sync/pull?since=` (delta sync),
`GET /reports/{kind}`.

## 11. Error codes (planned)

`400 validation`, `401 unauthenticated`, `403 forbidden` (incl. wrong
tenant), `404 not_found`, `409 conflict` (stale offline write),
`422 unprocessable`, `429 rate_limited`, `500 internal`.
