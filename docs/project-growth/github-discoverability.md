# Student OS — GitHub discoverability

> Prepared 2026-12-09 (Stage 8, Phase 1.7 prep) for owner approval.
> Nothing in this file has been posted or published anywhere.
> All metrics below were read live from the GitHub API on 2026-12-09;
> nothing is estimated or invented.

## 1. Current state (verified 2026-12-09 via `gh api`)

| Item | Status |
|---|---|
| Repository | `roventis/student-os`, public since 2026-12-08, default branch `master`, HEAD `07d6466` |
| Description | "Student OS — Roventis Technologies education management + student productivity ecosystem (Flutter, Android-only)." |
| Topics (7) | `android`, `attendance`, `dart`, `education`, `flutter`, `roventis`, `student-management` |
| License | MIT (`LICENSE` present, API reports `spdx_id: MIT`) |
| Issues / PR templates | Present (`.github/ISSUE_TEMPLATE/`, `pull_request_template.md`); Issues enabled, Wiki disabled, Projects enabled |
| Labels | Default set present, including `good first issue` and `help wanted` |
| Releases | `v0.1.0` (2026-12-08), `StudentOS-v0.1.0-release.apk`, 50,177,855 bytes, 2 downloads so far, SHA-256 `76c9f087ec497690b5c753a5855f741ba74397b569e362b7e7235a4399ecec97` |
| Stars / forks / watchers | 0 / 0 / 0 |
| Social preview image | **Not set** — GraphQL `usesCustomOpenGraphImage: false`; the link preview currently falls back to GitHub's auto-generated card + owner avatar |
| Homepage URL | Not set (empty) — nothing to link yet; leave empty until there is a real site/docs page |

Nothing is missing that would block discovery except the social preview
image (manual owner step, §4) and, optionally, a homepage URL later.

## 2. Actual traffic — first 14 days (read 2026-12-09)

GitHub's traffic API returns the last 14 days only. The repo was created
2026-12-08, so the window 2026-11-25 → 2026-12-08 covers its whole life.

- **Views:** 29 total, 1 unique visitor — all 29 on 2026-12-08, zero on
  every other day in the window.
- **Clones:** 21 total, 13 unique cloners — all 21 on 2026-12-08, zero
  on every other day.
- **Referrers:** `github.com` (10 views, 1 unique), `l.meta.ai` (5 views,
  1 unique).
- **Popular pages:** repo overview `/roventis/student-os` (18 views),
  `/releases/tag/v0.1.0` (3), `/tags` (2), plus several Actions run pages
  (1–2 each).

**Honest reading:** this is day-one activity only — the repo going public,
the v0.1.0 release, and the owner's own verification (release download,
CI checks). There is no evidence of any outside audience yet: 1 unique
visitor, 0 stars, 0 forks. Do not present these numbers as traction.
The next snapshot will show whether anything changes after the social
preview and the first approved shares.

## 3. How to check traffic (owner, any time)

1. On GitHub: repo → **Insights** → **Traffic**.
2. Read: Views (total + unique visitors), Clones (total + unique cloners),
   Referring sites, Popular content — all last-14-days only.
3. Same data via CLI (needs repo push/admin access):
   `gh api repos/roventis/student-os/traffic/views`,
   `.../traffic/clones`, `.../traffic/popular/referrers`,
   `.../traffic/popular/paths`.
4. Note: GitHub counts only some traffic; numbers are a rough signal,
   not analytics. Stars/forks are on the repo header, not in Insights.

## 4. Social preview — MANUAL OWNER STEP (no API exists)

**Verdict (checked 2026-12-09 against GitHub docs and multiple sources):
there is no REST or GraphQL endpoint to set a repository social-preview
image.** `PATCH /repos/{owner}/{repo}` has no such field, `gh repo edit`
has no flag, and GraphQL exposes `openGraphImageUrl` /
`usesCustomOpenGraphImage` as read-only. The image can only be uploaded
in the web UI. (Ignore third-party pages claiming an `og_image` PATCH
field — it does not exist in GitHub's API.)

Artwork is ready in this repo: `docs/project-growth/social-preview.png`
— 1280×640 PNG, 205,631 bytes (under GitHub's 1 MB limit), composed from
the Phase 1.6 golden renders (student dashboard dark + light) with the
product name, tagline, and repo URL. Verified visually on 2026-12-09.

**Owner steps:**

1. Open https://github.com/roventis/student-os/settings
2. Scroll to **General → Social preview** → **Edit** (or **Upload an image**).
3. Upload `docs/project-growth/social-preview.png` from this repo.
4. Save, then verify: `gh api graphql -f query='query {
   repository(owner: "roventis", name: "student-os") {
   openGraphImageUrl usesCustomOpenGraphImage } }'`
   — expect `usesCustomOpenGraphImage: true`.
5. Link unfurls (X, Slack, Discord, etc.) may cache the old card for
   hours; that is normal and not a defect.

## 5. Showcase clip — BUILT

`docs/project-growth/showcase-clip.mp4` — built locally with ffmpeg
8.1.2 (already on the VM; no install, no video-generation service used).

- 1920×1080, H.264, 30 fps, 17.53 s, 705,768 bytes.
- 6 slides, 3.5 s each with 0.7 s crossfades: student dashboard dark,
  student dashboard light, faculty dashboard, onboarding, schedule,
  tasks — each captioned, with the repo URL on every slide.
- Source frames are the Phase 1.6 golden renders; verified by extracting
  frames and viewing them.
- Known limitation (inherited from the source renders, not introduced
  here): the golden renders show placeholder square glyphs where icon
  fonts would be — a documented Phase 1.6 test-font artifact. The clip
  is a draft for owner review; re-render from on-device screenshots
  once those exist.

Rebuild command (owner, from the repo root, slides in `/tmp/clip_slides`):

```bash
ffmpeg -y -loop 1 -t 3.5 -i slide1.png -loop 1 -t 3.5 -i slide2.png \
  -loop 1 -t 3.5 -i slide3.png -loop 1 -t 3.5 -i slide4.png \
  -loop 1 -t 3.5 -i slide5.png -loop 1 -t 3.5 -i slide6.png \
  -filter_complex "[0][1]xfade=transition=fade:duration=0.7:offset=2.8[x1];[x1][2]xfade=transition=fade:duration=0.7:offset=5.6[x2];[x2][3]xfade=transition=fade:duration=0.7:offset=8.4[x3];[x3][4]xfade=transition=fade:duration=0.7:offset=11.2[x4];[x4][5]xfade=transition=fade:duration=0.7:offset=14.0[x5]" \
  -map "[x5]" -c:v libx264 -pix_fmt yuv420p -r 30 -movflags +faststart \
  docs/project-growth/showcase-clip.mp4
```

## 6. Organic growth strategy (no fake growth, ever)

Hard rules: no bots, no fake stars, no artificial views, no multiple
accounts, no paid exchanges, no spam, no cross-posting the same copy to
unrelated communities. Growth comes from the work being findable and
genuinely useful.

### Presentation (done or ready)

- [x] Public repo, MIT license, clear description, 7 topics.
- [x] README: badges, download link, tech stack, roadmap, screenshots.
- [x] SECURITY.md, CONTRIBUTING.md, issue + PR templates.
- [x] Phase 1.6 gallery + before/after comparisons in
      `docs/phases/phase-1.6/screenshots/`.
- [ ] Social preview image — owner upload (§4).
- [ ] Homepage URL — only when a real docs/site page exists.
- [ ] Architecture overview — the README roadmap points at Phases 0–12;
      a short `docs/architecture.md` (module map, data flow, where the
      backend will plug in) is the next documentation gap and the most
      useful page for a first contributor. Not written in this stage.

### Gallery

- Keep every phase's screenshots under `docs/phases/phase-X.Y/screenshots/`
  with a short README note per phase; link the newest set from the main
  README. Replace golden renders with on-device screenshots when those
  exist (label them as such; never present a render as a device shot).

### Topics

- Current 7 are the right set. Revisit only if the stack changes
  (e.g. add `material-3` or `riverpod`/`bloc` only if actually adopted).
  GitHub caps topics at 20; do not stuff keywords.

### Contribution path

- `CONTRIBUTING.md` already exists — verify it still matches the real
  setup (Flutter version, test command) before inviting contributors.
- `good first issue` and `help wanted` labels already exist. Label plan:
  reserve `good first issue` for small, self-contained, well-specified
  tasks only (docs fixes, a single widget test, a string/localisation
  pass); never label a vague or backend-blocked task as a starter issue.
  Each starter issue must state: exact file(s), expected outcome, and
  how to run the relevant test.
- Reply to every first-time issue/PR within a few days; a silent repo
  kills repeat contributors faster than a missing feature.

### Release cadence

- One tagged release per completed phase (v0.1.0 = Phase 1/1.5/1.6
  line). Each release: APK attached with SHA-256, changelog section in
  the release notes, honest scope (demo data / no backend until Phase 2).
- Do not cut releases for hype; do not re-tag.

### Community sharing cadence (owner approval each time)

- Draft copy ready: `docs/project-growth/share-copy.md` (X, LinkedIn,
  r/FlutterDev, dev.to) and
  `docs/project-growth/release-announcement-v0.1.0-glass.md`.
- At most one channel per day; reply to comments within 24 h; never
  repost identical copy after a quiet response.
- Share real milestones only (a finished phase, a fixed defect with
  proof, a new doc). No "coming soon" teasers, no countdown posts.
- r/FlutterDev and dev.to posts must be technical and honest about
  limits (demo data, no backend, unmeasured blur cost) — that honesty
  is the content, not a disclaimer to hide.

## 7. Weekly snapshot practice

Every Monday, record a dated snapshot (append to a running log, e.g.
`docs/project-growth/traffic-log.md` — not yet created) with:

- Date, stars, forks, watchers, open issues/PRs.
- Traffic API: views (total/unique), clones (total/unique), top 3
  referrers, top 3 pages.
- Release downloads (`gh api repos/roventis/student-os/releases` →
  `assets[].download_count`).
- One line: what changed since last week and what (if anything) was
  shared, so cause and effect stay visible.

Baseline snapshot (2026-12-09, from §2): views 29 / 1 unique, clones
21 / 13 unique, stars 0, forks 0, APK downloads 2 — all activity on
2026-12-08, the repo's first day.

## 8. Files produced in this stage

All under `docs/project-growth/` (uncommitted, awaiting owner review):

- `social-preview.png` — 1280×640, 205,631 bytes.
- `showcase-clip.mp4` — 1920×1080, H.264, 30 fps, 17.53 s.
- `release-announcement-v0.1.0-glass.md` — draft announcement.
- `share-copy.md` — draft posts for X / LinkedIn / r/FlutterDev / dev.to.
- `github-discoverability.md` — this file.

Nothing was posted, starred, or published. No commit was made.
Phase 2 was not started.
