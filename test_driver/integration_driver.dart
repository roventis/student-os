// Host-side driver for the Student OS screenshot walk.
//
// Run with:
//   flutter drive --driver=test_driver/integration_driver.dart \
//     --target=integration_test/screenshots_test.dart
//
// Writes one PNG per screenshot name into screenshots/ (the 12 names are
// the contract in integration_test/screenshots_test.dart). This driver is
// required because plain `flutter test integration_test` does NOT write
// screenshot files — `binding.takeScreenshot(name)` only embeds base64
// PNGs in the test result's reportData. Only `flutter drive` with the
// extended driver produces per-name PNGs (verified against Flutter
// 3.35.7's integration_test package).
//
// NOTE: in Flutter 3.35.7 the extended driver's entry point is named
// `integrationDriver` (not `integrationDriverExtended`) and lives in
// package:integration_test/integration_test_driver_extended.dart — the
// function takes the same `onScreenshot` callback. Returning false from
// onScreenshot fails the test, so the callback returns true only after
// the file is written.

import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final FlutterDriver driver = await FlutterDriver.connect();
  await integrationDriver(
    driver: driver,
    onScreenshot:
        (String name, List<int> image, [Map<String, Object?>? args]) async {
          final file = File('screenshots/$name.png');
          await file.create(recursive: true);
          await file.writeAsBytes(image);
          return true;
        },
  );
}
