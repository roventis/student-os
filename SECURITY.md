# SECURITY.md — Student OS

## 1. Phase 1 posture (what is true today)

- **No backend, no network calls, no secrets.** The APK contains no API
  keys, tokens, passwords or credentials of any kind. The only persisted
  values are theme choice, role choice and onboarding state in
  SharedPreferences (non-sensitive).
- **No real personal data.** All displayed people, marks, fees and
  attendance are invented demo values in `lib/core/demo_data.dart`,
  labelled as such in the UI.
- **`flutter_secure_storage` is declared but unused** — it exists so Phase 2
  has a pinned token-storage dependency; no code path writes secrets yet.
- **Input validation** exists where input exists: task names are validated
  non-empty; destructive actions require confirmation.
- **No payment data** is collected, stored or displayed beyond a demo fee
  balance figure. No card numbers, CVVs, banking passwords or UPI PINs
  anywhere in the codebase (and none may ever be added).

## 2. What is NOT secure yet (honest gaps)

- **Roles are not enforced.** The role picker is local UI state; any user
  can view any dashboard. Permission notes in `user_role.dart` are
  documentation only. Backend RBAC is a Phase 2 deliverable and is the
  single most important security milestone.
- **No authentication.** There is no login, session, token or revocation.
- **No tenant isolation.** There is no backend, so there is no cross-
  institution data to isolate yet — but also no protection. Multi-tenancy
  arrives with the Phase 2/3 backend.
- **Offline simulation is manual.** No real connectivity detection; the
  offline toggle is a demo switch.
- **No audit logging, no rate limiting, no encryption at rest** beyond what
  the platform provides. All arrive with the backend phases.

Do not treat Phase 1 as production-ready or as handling real student data.

## 3. Phase 2+ security plan

| Control | Phase |
|---|---|
| JWT access + rotating refresh tokens, secure storage | 2 |
| Argon2/bcrypt password hashing (server-side only) | 2 |
| RBAC enforced by the backend on every endpoint; UI hiding is cosmetic only | 2 |
| Institution tenant isolation (row-level / tenant id on every query) | 2–3 |
| HTTPS only, certificate validation, no cleartext traffic | 2 |
| Input validation + parameterised queries (SQLAlchemy) | 2–3 |
| Rate limiting on auth endpoints; session revocation | 2 |
| Audit log for admin actions (marks/attendance/fees changes) | 3–6 |
| AI provider keys server-side only; never in the APK | 8 |
| DPDP Act awareness: minimal collection, parental consent flows for minors, data retention/deletion policy | 2, 9, 11 |
| Offline sync: never silently overwrite server attendance/marks/fees with stale offline data; explicit conflict resolution | 11 |
| Release signing, R8/proguard, Play App Signing | 12 |

## 4. Rules for contributors

1. Never commit a secret (API key, token, password, keystore) — use the
   backend or the platform secure store.
2. Never invent a security claim: a feature is "implemented" only when its
   enforcement is tested (e.g. a student role actually receiving 403 from
   the backend for a marks write).
3. Never log personal data or tokens.
4. Legal compliance (including India's DPDP Act) requires proper legal
   review — this document is an engineering plan, not legal advice.
