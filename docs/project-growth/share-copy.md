# Student OS — share-ready copy

> **DRAFT — not published.** Prepared 2026-12-09 for owner approval.
> Post only after the owner approves the exact text and the channel.
> Nothing here has been posted. No numbers are invented: the repo has
> 0 stars / 0 forks as of 2026-12-09, and no copy below claims otherwise.
>
> Repo link for every post: https://github.com/roventis/student-os
> Release APK: https://github.com/roventis/student-os/releases/tag/v0.1.0

## X / Twitter

Student OS v0.1.0 — our Flutter education app just got a full glassmorphic
redesign: 7 role dashboards, dark + light glass themes, reduced-blur
fallback, 212 tests passing.

Demo data only, no backend yet — honest preview, Android APK on Releases.

https://github.com/roventis/student-os

---

We rebuilt our Flutter student app's UI in frosted glass — dark + light
themes designed separately, one BackdropFilter per surface, WCAG AA
contrast checked numerically.

Before/after shots in the repo. Feedback welcome.

https://github.com/roventis/student-os

## LinkedIn

Student OS v0.1.0 — glassmorphic redesign (Phase 1.6)

We rebuilt the UI of Student OS, our Flutter Android app for education
management and student productivity, in a frosted-glass design system:
seven role dashboards, separately designed dark and light glass themes,
a reduced-blur accessibility fallback, and 212 automated tests passing.

Honest scope: this is a UI milestone. The build runs on clearly-labelled
demo data — there is no backend, login, or real records yet, and Phase 2
(auth + backend) is still to come. The v0.1.0 APK is available on GitHub
Releases for anyone who wants to try the design.

https://github.com/roventis/student-os

## Reddit — r/FlutterDev

Title: Student OS v0.1.0 — glassmorphic redesign of a Flutter education app (7 role dashboards, dark + light glass)

Hi all — sharing a UI milestone from Student OS, an open-source Flutter
app (Android-only) for education management + student productivity.

Phase 1.6 rebuilt the whole UI in frosted glass: dark + light glass
themes designed separately, three glass variants (σ20 / σ12 / σ24), one
scoped BackdropFilter per surface enforced by a test, a reduced-blur
fallback setting, and WCAG 2.2 AA contrast verified numerically. 214
tests, 212 passing, 0 failing. Before/after comparisons are in
docs/phases/phase-1.6/screenshots/.

Honest scope: demo data only, no backend yet, AI assistant is canned
local replies, APK is debug-signed. Phase 2 (auth + backend) hasn't
started. Happy to hear what you'd do differently on the glass system —
especially blur cost on low-end Android, which we haven't measured yet.

Repo: https://github.com/roventis/student-os
APK: https://github.com/roventis/student-os/releases/tag/v0.1.0

## dev.to

Title: Rebuilding a Flutter education app in frosted glass — Student OS v0.1.0

Student OS is an open-source Flutter app (Android-only) for education
management and student productivity. Its Phase 1.6 milestone rebuilt the
entire UI in a glassmorphic design system:

- Dark glass showcase theme (#080D20 / #101A35, indigo/violet/cyan) and a
  separately designed light glass theme.
- Three glass variants (primary σ20, secondary σ12, floating σ24), one
  scoped BackdropFilter per surface — enforced by a regression test.
- All 7 role dashboards redesigned; completed tasks fixed to stay
  visible, toggleable, and deletable.
- Reduced-blur / opaque fallback via a persisted setting; contrast
  verified numerically against WCAG 2.2 AA.
- 214 tests (212 passed, 2 skipped on documented test-font artifacts).

What it is not (yet): the build runs on clearly-labelled demo data. No
backend, no login, no real records; the AI assistant gives canned local
replies. The v0.1.0 APK is debug-signed. Phase 2 (auth + backend) has
not started, and the UI has only been verified via golden renders so
far — no on-device testing yet, and no measured frame times for the blur
on low-end hardware.

If you build glass UIs in Flutter, I'd welcome critique — especially on
keeping blur cheap. Before/after shots and the full report are in the
repo: https://github.com/roventis/student-os

## Notes for the owner

- Post at most one channel per day; don't blast all four at once.
- Reply to every comment/question within 24h; link issues back to the repo.
- Never edit these posts to add star/fork/download counts unless they are
  read from GitHub at that moment.
- If a post gets no traction, leave it — do not repost the same copy, do
  not cross-post to unrelated subreddits, and do not pay for promotion
  without a separate decision.
