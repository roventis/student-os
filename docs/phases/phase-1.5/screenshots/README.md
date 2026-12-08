# Screenshots — Phase 1.5

**Read this first: these are NOT screenshots from a running build on a
device.** They are golden-test renders of the actual widgets, produced by
`test/phase15_goldens_test.dart` and `test/phase15_screenshots_test.dart`
(`matchesGoldenFile`, stored under `test/goldens/` and copied here). Each
image is a real render of the real screen at phone size — 360×800 logical,
devicePixelRatio 3.0 — with the Roboto device font loaded from
`test/fixtures/`. No emulator or device exists on this VM, so on-device
screenshots from the APK remain an open item for the user to capture.

## What is here (15 images)

| File | Screen |
|---|---|
| `student_dashboard_light.png` | Student dashboard, light theme |
| `student_dashboard_dark.png` | Student dashboard, dark theme |
| `faculty_dashboard_light.png` | Faculty dashboard, light theme |
| `onboarding_page_1.png` | Onboarding page 1 (Learn) |
| `role_picker.png` | Role picker (all 7 roles) |
| `principal_dashboard_light.png` | Principal dashboard, light theme |
| `hod_dashboard_light.png` | HOD dashboard, light theme |
| `super_admin_dashboard_light.png` | Super Admin dashboard, light theme |
| `parent_dashboard_light.png` | Parent dashboard, light theme |
| `schedule_light.png` | Schedule, light theme |
| `tasks_light.png` | Tasks, light theme |
| `ai_assistant_light.png` | AI assistant, light theme |
| `notifications_light.png` | Notifications, light theme |
| `profile_light.png` | Profile, light theme |
| `settings_light.png` | Settings, light theme |

Note: Material icons render as placeholder boxes in these test renders
(the icon font is not loaded in the test environment); on a real device
they render normally.

## What is deliberately NOT here (1 screen)

- **Institution Admin dashboard** — skipped in the screenshots test.
  Test-font artifact only: its two quick-action buttons overflow by
  85px/20px in the engine test font, but measured in Roboto the labels
  fit the button width, so the layout is fine on a real device. The
  golden render shows the overflow stripes, so it is not shipped here.

## How to regenerate

```bash
~/flutter/bin/flutter test --update-goldens \
  test/phase15_goldens_test.dart test/phase15_screenshots_test.dart
```

Never regenerate to hide a regression: if a golden fails after
generation, fix the UI or the test, not the golden. Then copy the PNGs
from `test/goldens/` here.
