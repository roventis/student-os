# Contributing to Student OS

Thanks for helping build Student OS. A few rules keep the project clean:

## Workflow

1. Fork the repo (or branch off `master` if you have access).
2. One focused change per branch / pull request.
3. Before opening a PR, run:
   ```bash
   flutter analyze   # must report: No issues found
   flutter test      # all tests must pass
   ```
4. Describe what changed and how you verified it in the PR. CI runs the
   same checks plus a debug APK build on every push.

## Rules that matter here

- **Android smartphones only.** Do not add iOS, web, desktop or second-app targets.
- **Demo data stays clearly labelled.** All demo values live in
  `lib/core/demo_data.dart` and every dashboard keeps its
  "DEMO DATA — not real records" chip. Never present demo values as real
  attendance, marks, fees or notices.
- **AI must never fabricate official records.** The assistant refuses
  questions about grades, attendance, exam dates, fee records or notices.
- **No secrets in the repo.** No API keys, passwords, keystores or tokens
  — in code, config or commit history. AI provider credentials stay
  server-side (future phase).
- **No card numbers, CVV, banking passwords or UPI PINs** — ever, in any
  form (future fees module included).
- **Meaningful commits.** Small, focused, with a clear message. Do not
  rewrite published history.

## Reporting bugs / requesting features

Use the issue templates (Bug report / Feature request). Include steps to
reproduce, the device/Android version, and what you expected to see.
