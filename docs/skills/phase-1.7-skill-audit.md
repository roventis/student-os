# Phase 1.7 Skill Audit — Android Release Integration + GitHub Publication

Phase 1.7 is a publication/integration phase, not an implementation phase:
no `lib/` behaviour changed (two whitespace-only formatting fixes), no new
screens, no backend. The skills below were actually read and applied; nothing
is claimed that was not used.

## Skills read and applied

| Skill | Source | How it was applied |
|---|---|---|
| `open-sourcing` | `~/workspace/custom-skills/open-sourcing/SKILL.md` | Stage 8 readiness checklist applied to the already-public repo: README, LICENSE (MIT), CONTRIBUTING, SECURITY.md, CI, tests, semver tag `v0.1.0` all verified present; secrets audit re-confirmed (pre-flip scan 2026-12-08 clean; the one proxy-password incident was local build logs only, deleted, never committed). Its Step 6 ("enforce formatting and linting in CI") is exactly the workflow fix in this phase: `dart format --set-exit-if-changed` added to the debug APK workflow. |
| `securing-github-actions-workflows` | `~/workspace/custom-skills/securing-github-actions-workflows/SKILL.md` | Read before editing `.github/workflows/android-debug-apk.yml`. The edit (a `dart format` run step) adds no new permissions, no secrets, no interpolated expressions, and no new third-party action — so it introduces no new supply-chain surface. The skill's hardening recommendations that were **not** applied are recorded below as open items, not claimed as done. |
| Flutter testing (project skill base) | `docs/skills/skill-audit.md`, `TESTING.md` | Stage 3 test audit: full suite run for real, per-file counts from `--reporter json`, both skips replicated verbatim in a scratch test (outside the repo) to verify the faculty-320 skip is still justified and the institution-admin skip is stale. Findings recorded in `TESTING.md` and the Phase 1.7 report. |

## Skills consulted but not applied (with reason)

| Skill / recommendation | Reason not applied |
|---|---|
| SHA-pinning third-party actions (`securing-github-actions-workflows` Step 1; `open-sourcing` Step 6) | Workflows still use mutable tags (`checkout@v4`, `setup-java@v5`, `upload-artifact@v4`, `flutter-action@v2`). Pinning is a real hardening step but out of scope for a publication phase; recorded as a future item in the Phase 1.7 report. Not claimed as done. |
| Least-privilege `permissions:` blocks (same skills) | The debug workflow has no `permissions:` block (inherits the default); the release workflow has `contents: write` (needed to create releases). Tightening the debug workflow to `contents: read` is a one-line follow-up, not done here. |
| Dependabot for `github-actions` | Not configured; suggested as a follow-up alongside SHA pinning. |
| Branch protection / required status checks (`open-sourcing` Step 7) | Not enabled; needs an owner decision (single-maintainer repo, direct pushes to `master` are the current workflow). Recorded as a recommendation, not applied unilaterally. |
| Coverage gate (`open-sourcing` Step 6) | No coverage measurement exists; not added — a gate without a baseline would be arbitrary. |

## Skills deliberately not used

- Glassmorphism / Flutter UI / animation skills from Phases 1.5–1.6: no UI
  work was done in this phase, so they were not re-applied. Their audits
  remain in `docs/skills/phase-1.5-skill-audit.md` and
  `docs/skills/phase-1.6-skill-audit.md`.
- Video-generation services: blocked for this account; the showcase clip
  was built locally with ffmpeg from existing renders instead.
- Any fake-growth / star / traffic tooling: explicitly refused per the
  brief; no such skill was consulted.

## Outcome

Two skills shaped the phase's actual changes (CI format enforcement and
the discoverability verification). Three hardening recommendations were
read, understood, and deliberately deferred with reasons — they are open
items, not hidden gaps.
