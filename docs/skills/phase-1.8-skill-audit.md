# Phase 1.8 Skill Audit — Student OS

**Purpose:** the complete record of every skill researched and installed
for the Phase 1.8 redesign (master directive Section 03). Two
collections were researched: `ui-ux-pro-max` (design-intelligence
database, installed in wave 1) and `thienqo/flutter-skills` (41
focused Flutter agent skills, inspected and installed in wave 4).
Nothing in this file claims a skill was applied unless it was
actually inspected and used; "read" and "used" are different
columns below.

**Audit date:** 2026-12-09. **Auditor:** wave-4 QA agent.
**Repo HEAD at audit:** `647338e` (master). **License note:** both
collections are permissively licensed (ui-ux-pro-max: MIT;
thienqo/flutter-skills: BSD-3-Clause) — see §4.

---

## 1. ui-ux-pro-max — installed, verified, used for the direction

| Item | Value |
|---|---|
| Source | `~/workspace/custom-skills/ui-ux-pro-max/` (local custom skill) |
| Version | v2.0, commit `9ea32ac` |
| Verification | `INSTALL_VERIFIED.md` present in the skill dir; digest at `docs/design/skill-ui-ux-pro-max-digest.md` |
| What it is | Searchable local design-intelligence database: 80 searchable styles / 51 active, 194 product palettes + reasoning profiles, 74 font pairings, 141 UX guidelines, 105 icons, 25 chart types, 23 stacks; stdlib-only Python search engine (`scripts/search.py`). Guidance and rules only — **not** a component library, **not** Flutter code. |
| How it was used | Wave 2 design decisions: style search `"minimal calm premium academic"` → Minimalism & Swiss Style (active, light + dark, low accessibility risk); LMS product row No. 179 ("Flat Design + Accessible & Ethical") anchored the palette; `references/quick-reference.md` + `references/pro-rules.md` read before delivery. Every token value was decided in-repo and justified against the skill's rules; where the skill gave no finished light+dark values or Flutter code, both were designed here and verified numerically (contrast tests). |
| Deliberate override | The skill's literal answer for this app is **Claymorphism + Baloo 2 / Comic Neue** (its education default for children's apps) — rejected: playful/toy-like, conflicts with the brief (professional, not artificial/AI-generated). The skill's Swiss rule (`--border-radius: 0px`, `--shadow: none`) was adapted, not copied: mobile cards need small radii and the brief requires a surface-based (not flat) system, so radii 12–16dp + a small restrained shadow scale. Recorded in the phase report §2. |
| Status | **Installed, verified, applied** (direction + rules; code written in-repo). |

---

## 2. thienqo/flutter-skills — inspected, installed, cross-checked

| Item | Value |
|---|---|
| Source | https://github.com/thienqo/flutter-skills — public repo, default branch `main`, HEAD commit `a696db8a7768d37c47a3f7d63d8dbf083ddc8b47` (126 commits, 21 stars, 19 releases/tags), BSD-3-Clause, created 2026-08-22. Not affiliated with or endorsed by Google / the Flutter team. |
| Catalog | **41 skills** (see §2.1). Each skill is a `SKILL.md` front-matter file (name + description) plus `references/*.md`; no Dart/Flutter code, no pub dependencies. |
| Install instructions (as published) | `npx @thiennc/flutter-skills` (interactive; installs into the current project), `--global` for the user account; presets `core`, `ui`, `data`, `ship`, `platform`, `full`, `auto`; `status` / `update` / `remove --all` subcommands; Codex + Claude Code plugin routes (`codex plugin marketplace add thienqo/flutter-skills`, `/plugin marketplace add thienqo/flutter-skills`); VS Code Marketplace extension. Package `@thiennc/flutter-skills` v0.16.0, Node `>=22.20.0`, one runtime dependency (`skills` 1.5.23). |
| Install scripts inspected | `cli/flutter-skills.mjs` (5-line shim → `../lib/cli.mjs`); `lib/cli.mjs` (15,567 B — arg parsing, preset resolution, calls the `skills` package for agent handling); `lib/detect.mjs` (6,988 B — pubspec.yaml auto-detection); `lib/presets.mjs` (3,194 B — preset → skill-name maps); `lib/lockfile.mjs` (2,620 B). The installer delegates agent targeting to the upstream `skills` package; the repo's own code hardcodes no agent paths. **The `npx` installer was NOT run.** |
| Why the `npx` route was not run | (1) It targets Claude Code / Codex / VS Code / Cursor / Gemini CLI / Antigravity / Tessl (plugin dirs `.claude-plugin`, `.codex-plugin`, `.cursor-plugin`, `.vscode`, `.agents/plugins`, `.antigravity-plugin`, `.tessl-plugin` in the repo root). **There is no Muse target** — running it would install skills for agents this environment does not use, or fail to find a supported agent. (2) It executes remote code (`npx` downloads and runs the package) and writes into project/user skill dirs; the Markdown content is fully usable without it. (3) Node v24.22.1 is installed here, so the engine requirement (`>=22.20.0`) is met — the blocker is the missing Muse target, not the runtime. |
| Install method actually used | **Manual copy (read-only fetch, no code executed):** `SKILL.md` + `references/*.md` for each selected skill fetched via the GitHub API and copied to `~/workspace/custom-skills/thienqo-<skill>/`. Each installed `SKILL.md` was verified byte-identical to the fetched original (`diff`, 11/11 OK) and its front-matter `name:` matches the directory. Total: 11 skills, 41 files. `scripts/` was **not** copied: the only script in the selected set is `flutter-device-testing/scripts/run_lifecycle_matrix.py`, which was inspected by name only — it is a lifecycle runner for a workflow this project does not use (the project's own integration harness is the adopted tool), so copying it would add an unreviewed executable with no consumer. |
| References | `SKILL.md` files were read in full (10 files, 6,139 words total — see §2.2). The `references/*.md` files were listed and copied, but **not read in full**; they are load-conditionally by design (each `SKILL.md` says when to load which reference). No claim in this audit rests on a reference file. |

### 2.1 Catalog (41 skills) — disposition

Relevant to this redesign (Section 03 scope: Flutter UI design,
responsive layouts, navigation, widget architecture, accessibility,
animations, performance, device testing, testing/release workflows):

| Skill | Words (SKILL.md) | Read? | Installed? | Used in wave 4? |
|---|---|---|---|---|
| `flutter-ui-design` | 972 | Full | Yes | **Cross-check** — see §3 |
| `flutter-responsive-layout` | 316 | Full | Yes | **Cross-check** — see §3 |
| `flutter-navigation` | 253 | Full | Yes | **Cross-check** — see §3 |
| `flutter-accessibility` | 254 | Full | Yes | **Cross-check** — see §3 |
| `flutter-animation` | 277 | Full | Yes | **Cross-check** — see §3 |
| `flutter-performance` | 259 | Full | Yes | **Cross-check** — see §3 |
| `flutter-device-testing` | 664 | Full | Yes | **Cross-check** — see §3 |
| `flutter-ui-patterns` | 340 | Full | Yes | **Cross-check** — see §3 |
| `flutter-testing` | 548 | Full | Yes | **Cross-check** — see §3 |
| `flutter-build-release` | 323 | Full | Yes | **Cross-check** — see §3 |
| `flutter-ci-cd` | 488 | Full | Yes | **Cross-check** — see §3 |

Not installed — catalogued, description-level inspection only, no
`SKILL.md` read, no use claimed:

| Skill | Reason not installed |
|---|---|
| `flutter-text-rendering` (568 w) | Font shaping/localisation rendering; the app uses the native system font only (no font assets, no custom shaping). No gap it would close. |
| `flutter-visual-effects` (877 w) | Blur, refraction, shaders, optical materials — the material the redesign **removed**. Its domain is the old glass system, not the surface system. |
| `flutter-figma-workflow` | No Figma source exists for this project; nothing to translate. |
| `flutter-architecture`, `flutter-state-management`, `dart-language`, `dart-concurrency`, `flutter-app-workflow`, `flutter-code-review`, `flutter-runtime-debugging`, `flutter-observability`, `flutter-security`, `flutter-localization`, `flutter-dependency-upgrades` | Architecture/state/language/workflow/review/debugging — outside the Section 03 scope for this redesign wave, and the redesign did not change architecture, state management, or dependencies. |
| `flutter-networking`, `flutter-openapi-client`, `flutter-persistence`, `flutter-ai-integration`, `flutter-authentication`, `flutter-in-app-purchases`, `flutter-payments-checkout`, `flutter-product-analytics`, `flutter-remote-config`, `flutter-location-maps`, `flutter-media`, `flutter-notifications`, `flutter-background-execution`, `flutter-platform-integration`, `flutter-package-development`, `flutter-webview` | Backend/data/platform features — out of scope for Phase 1.8 (no backend/auth; Phase 2 is gated and not started). Installing them now would be speculative. |

### 2.2 What "used" means here — honest scope

The redesign itself (waves 2–3b) was already built and verified
before the thienqo inspection, using `ui-ux-pro-max` + the repo's
own design system. The thienqo skills were **not** used to design
or build any screen. Their genuine use in wave 4 is a
**retrospective verification cross-check**: each selected
`SKILL.md` was read in full and its rules/verification section
was checked against the evidence wave 4 already held (widget
tests, goldens, emulator captures, APK verification, CI runs).
Where a skill's rule exposed a gap, the gap is recorded as a known
limitation (§3) — no defect was hidden, and no new code was written
to satisfy a skill. The cross-check changed no shipped pixel; it
changed what is *claimed* about the shipped UI. That is the full
extent of thienqo use in Phase 1.8, stated plainly.

---

## 3. Cross-check results (per skill, wave 4)

| Skill | Cross-check against wave-4 evidence | Verdict |
|---|---|---|
| `flutter-ui-design` | Verification matrix demanded: populated primary state + most important edge state, light + dark, normal + enlarged text, real contrast checks, compact + wide form factors; "do not stop after the first successful render". Wave 4 holds: light + dark student dashboard (emulator), enlarged text via widget tests (1.3×/1.5×), numeric contrast (`surface_contrast_test.dart`), compact 320dp + wide 430dp, and **three** review iterations (review log passes 1–2 + golden re-render; before-after review doc §2). Edge states (empty/loading/error/offline) covered by `phase15_test.dart` state groups. | **Confirms** the evidence standard. No new defect. |
| `flutter-responsive-layout` | Rules: flexible constraints / wrapping / scrolling over fixed patches; content-driven breakpoints; boundary widths just below/above each breakpoint; long strings; large text; landscape; desktop/web sizes. Wave 4: all fixes are wrap/flex/scroll (no fixed patches); thresholds are content-driven (300dp panel width); boundary widths 320–430 exercised; landscape **NOT TESTED** (portrait-only per brief — recorded limitation, not a defect); long localized strings **not exercised** (English demo copy only — limitation); desktop/web N/A (Android-only). | **Confirms** except landscape + long-string coverage, both recorded as limitations. |
| `flutter-navigation` | Rules: typed route params, deterministic redirects, back behaviour across system back / nested navigators / modals, side effects out of `build`. Wave 4 did not re-verify routing beyond the existing suites (`app_test.dart` navigation group, shell tests) — deep links and restoration are not implemented in Phase 1 (no deep-link handling exists), so the skill's cold/warm-link + restoration verification is **not applicable**; tab back behaviour is covered only by the owner's device checklist (check 19), pending. | **Partially applicable.** No defect found; deep-link/restoration verification deferred to the phase that implements deep links. |
| `flutter-accessibility` | Rules: semantic built-ins first, aligned visual/semantic/focus order, text scales without clipping essential actions, target sizes, never colour alone, reduced motion preserved, async announcements without noise. Wave 4: contrast numeric, 48dp targets, semantics asserted in `phase15/phase16/surface` tests, reduced-motion render tested in widget tests. The skill requires TalkBack/VoiceOver testing of the changed flow — **NOT TESTED** (no device on the build VM; owner's checklist check 20, pending). | **Confirms** except TalkBack, honestly NOT TESTED. |
| `flutter-animation` | Rules: implicit for small property changes, explicit controller only with ownership; dispose correctly; reduced motion replaces nonessential motion; test initial/in-progress/completed/reversed/interrupted/reduced-motion states; check ticker leaks. Wave 4 check: exactly two `AnimationController` sites exist (`lib/shared/widgets/motion.dart`, `lib/features/ai_assistant/ai_screen.dart`) and **all three `dispose()` sites dispose their controllers**; reduced-motion render covered by widget tests; interrupted/reversed states not exercised (entrance + typing-indicator animations only — low risk, noted). | **Confirms.** No ticker leak. |
| `flutter-performance` | Rule: "Debug-mode timing is not release-performance evidence"; profile-mode evidence on representative hardware before any performance claim. Wave 4: **no frame times, no profile-mode run, no release-mode measurement** — real-device performance is NOT TESTED and no performance claim is made anywhere in the phase report. The skill's standard is exactly why the report refuses numbers. | **Confirms the limitation.** No profiling done in this phase (correctly — the redesign did not change hot paths; profiling a debug build on SwiftShader would be meaningless). |
| `flutter-device-testing` | Rules: smallest target matrix that proves the behaviour; report target kind + OS + build mode + flavor + flow + data source + assertions + artifacts + skipped boundaries; "emulator behavior is functional evidence, not physical-hardware performance"; prefer the project's adopted harness over introducing a new framework. Wave 4: Pixel 6 / API 36 / SwiftShader / debug / no flavor, 12-stop walk + 28 integration tests, screenshots + logcat (0 FATAL EXCEPTION), artifact + expiry recorded, skipped boundaries stated (physical device, profile/release mode, 3-button vs gesture nav). No new framework introduced. | **Confirms.** Evidence standard met; physical-device gap stated. |
| `flutter-ui-patterns` | Rules: extract widgets by concept/reuse/state/test value; split by responsibility; `const` where valid; side effects out of `build`; theme tokens not literals; controllers disposed in owning lifecycle; forms with explicit validation/focus/submission/error. Wave 4 check: the surface library follows this (one `Surface*` widget per concept, token-driven, controllers disposed — see animation row); the tasks add dialog keeps entered values on failed submit; no new pattern violations introduced in wave 4 (wave 4 changed layout only). | **Confirms.** No violation found. |
| `flutter-testing` | Rules: cheapest layer that gives confidence; goldens only where platform/font control makes comparison meaningful; "update a golden only after reviewing the rendered difference"; report execution surface + data source independently; report skipped platforms. Wave 4: 3 goldens regenerated only after visual inspection of the rendered difference; widget vs integration layers kept separate; skipped platforms (physical device, 480dp re-run) reported, not treated as success. | **Confirms.** Golden-update discipline followed. |
| `flutter-build-release` | Rules: explicit authorization before store upload / signing-credential mutation / tagging / publishing; verify artifact signature without uploading; record artifact path/version/flavor. Wave 4: **no release created, no tag, no upload** — the parent published the wave-3b APK as pre-release `phase-1.8-wave3b`; the wave-4 final APK is reported (aapt2 + SHA-256) and its publication is the parent's decision. Debug APK: signature verification is N/A (debug key); aapt2 badging is the brief's required check and was done. | **Confirms.** No unauthorized publication. |
| `flutter-ci-cd` | Rules: "a passing CI job may prove checks and artifact creation; it does not authorize tagging, store upload, production deployment"; pin tool versions where practical; never weaken a gate to turn the pipeline green. Wave 4: CI green on 647338e (APK 48403544829, QA 48403544702); no gate weakened (3 goldens regenerated, not deleted; no test skipped); **maintenance gap noted**: the debug-APK workflow still uses unpinned `actions/checkout@v4` / `setup-java@v5` / `subosito/flutter-action@v2` / `upload-artifact@v4` while the emulator-QA workflow pins SHAs — recorded in the phase report §12, not fixed in this wave (pipeline change without a defect, out of wave-4 scope). | **Confirms**, with the unpinned-actions item carried as maintenance. |

---

## 4. Licenses + provenance

- `ui-ux-pro-max`: MIT (skill dir contains `LICENSE`).
- `thienqo/flutter-skills`: BSD-3-Clause (`LICENSE` in the repo
  root). The 11 installed skills are verbatim copies of the
  upstream `SKILL.md` + `references/*.md` at commit `a696db8`;
  no file was modified. Attribution: "Flutter Skills" by
  thienqo (thienngo.tech@gmail.com), independent project, not
  affiliated with or endorsed by Google or the Flutter team.
- No Dart/Flutter package was added, no `pubspec.yaml` change,
  no dependency installed, no code executed from either
  collection during this audit (the `npx` installer and the
  `run_lifecycle_matrix.py` script were read/inspected, never run).

---

## 5. What was NOT done (explicit)

- The remaining 30 thienqo skills were **not** installed, **not**
  read beyond their catalog descriptions, and **no claim** is made
  about them.
- The thienqo `references/*.md` files (30 files across the 11
  installed skills) were **not read in full** — they are
  load-conditionally by design.
- No thienqo skill was used to design, build, or change any screen
  in Phase 1.8. Their role was the wave-4 verification cross-check
  in §3.
- No skill — ui-ux-pro-max or thienqo — was used to write, run, or
  alter any test, CI workflow, or APK in this phase beyond the
  cross-check recorded here.
