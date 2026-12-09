#!/usr/bin/env bash
# Cloud emulator QA sequence for Student OS.
#
# Run by .github/workflows/android-emulator-qa.yml inside the
# ReactiveCircus android-emulator-runner step, with the emulator already
# booted and adb connected. The APK (StudentOS-0.1.0-glassmorphic-debug.apk)
# is built earlier in the same job.
#
# NOTE: this lives in a file instead of an inline `script:` block because
# the emulator-runner action executes the script line by line, each as its
# own `sh -c` invocation — multi-line shell constructs (if/fi blocks) fail
# with: /usr/bin/sh: Syntax error: end of file unexpected (expecting "fi")
# (first seen in run 48323431770, which died at the pidof check after all
# 28 integration tests and the 12-stop screenshot walk had passed). A
# single `bash scripts/emulator-qa.sh` line avoids that entirely.
set -euo pipefail

mkdir -p screenshots

# (a) Integration tests on the emulator (functional flows: onboarding,
# 7 roles, glass/theme, schedule, tasks, AI, notifications,
# profile/settings, attendance).
flutter test integration_test/app_test.dart

# (a2) Screenshot walk. Plain `flutter test integration_test` does NOT
# write screenshot files — `takeScreenshot(name)` only embeds base64
# PNGs in the test result. Only `flutter drive` with the extended
# driver (test_driver/integration_driver.dart) writes one PNG per name
# into screenshots/ (verified against Flutter 3.35.7's integration_test
# package).
flutter drive --driver=test_driver/integration_driver.dart --target=integration_test/screenshots_test.dart

# (b) Install the debug APK built earlier in this job.
adb install -r StudentOS-0.1.0-glassmorphic-debug.apk

# (c) Launch the app and prove its process is alive.
adb shell am start -n com.roventis.student_os/.MainActivity
sleep 10
APP_PID="$(adb shell pidof com.roventis.student_os)"
if [ -z "$APP_PID" ]; then
  echo "::error::Student OS process is not running after launch"
  adb logcat -d > logcat.txt || true
  exit 1
fi
echo "Student OS is running (pid $APP_PID)"

# (d) Real launch capture — the first on-device screenshot.
adb exec-out screencap -p > screenshots/launch.png

# (e) Startup-crash check. Must fail the step if a crash is found.
# logcat is captured HERE, inside the script, because the emulator is
# killed as soon as this step ends — a later step cannot run `adb logcat`.
if adb logcat -d | grep -q "FATAL EXCEPTION"; then
  echo "::error::Startup crash found in logcat (FATAL EXCEPTION)"
  adb logcat -d > logcat.txt || true
  exit 1
fi

# Always keep a full logcat for the artifacts, even on success.
adb logcat -d > logcat.txt || true

# (f) Device facts for the QA record.
{
  echo "== wm size =="
  adb shell wm size
  echo "== wm density =="
  adb shell wm density
  echo "== android version =="
  adb shell getprop ro.build.version.release
  adb shell getprop ro.build.version.sdk
  echo "== displays (first 40 lines) =="
  adb shell dumpsys window displays | head -40
} > qa-info.txt
cat qa-info.txt
