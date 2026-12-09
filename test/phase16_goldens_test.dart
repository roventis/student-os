import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/theme/app_theme.dart';
import 'package:student_os/shared/widgets/cards.dart';
import 'package:student_os/shared/widgets/glass/glass.dart';

/// Phase 1.6 component goldens: pixel captures of the stable glass
/// components on the glass background, at phone size (360x800 logical,
/// DPR 3.0) with the Roboto device font.
///
/// NEVER regenerate these to hide a regression: if a golden fails after
/// generation, fix the UI or the test, not the golden. These cover
/// components only — screens are captured by
/// test/phase16_screenshots_test.dart.
void main() {
  bool deviceFontLoaded = false;

  Future<void> loadDeviceFont() async {
    if (deviceFontLoaded) return;
    final loader = FontLoader('Roboto');
    for (final name in ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold']) {
      final file = File('test/fixtures/$name.ttf');
      if (!file.existsSync()) {
        throw StateError('Missing test font fixture: ${file.path}');
      }
      loader.addFont(
        Future.value(ByteData.view(file.readAsBytesSync().buffer)),
      );
    }
    await loader.load();
    deviceFontLoaded = true;
  }

  Future<void> pumpComponent(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(360 * 3.0, 800 * 3.0);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await loadDeviceFont();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Roboto'),
          child: GlassScaffold(body: Center(child: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('golden: glass card, primary variant', (tester) async {
    await pumpComponent(
      tester,
      const GlassCard(
        variant: GlassVariant.primary,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Primary glass card'),
            SizedBox(height: 8),
            Text('The prominent dashboard panel surface.'),
          ],
        ),
      ),
    );
    await capture(tester, 'phase16_glass_card_primary');
  });

  testWidgets('golden: glass card, secondary variant', (tester) async {
    await pumpComponent(
      tester,
      const GlassCard(
        variant: GlassVariant.secondary,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Secondary glass card'),
            SizedBox(height: 8),
            Text('The calmer surface for tiles and list rows.'),
          ],
        ),
      ),
    );
    await capture(tester, 'phase16_glass_card_secondary');
  });

  testWidgets('golden: glass card, floating variant', (tester) async {
    await pumpComponent(
      tester,
      const GlassCard(
        variant: GlassVariant.floating,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Floating glass card'),
            SizedBox(height: 8),
            Text('Navigation, dialogs and sheets use this surface.'),
          ],
        ),
      ),
    );
    await capture(tester, 'phase16_glass_card_floating');
  });

  testWidgets('golden: glass metric card', (tester) async {
    await pumpComponent(
      tester,
      const GlassMetricCard(
        icon: Icons.school,
        label: 'Attendance',
        value: '92%',
        subtext: 'This month',
        delta: '+4%',
        deltaTone: BadgeTone.success,
      ),
    );
    await capture(tester, 'phase16_glass_metric_card');
  });

  testWidgets('golden: glass status badges, all tones', (tester) async {
    await pumpComponent(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: BadgeTone.values
            .map(
              (tone) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassStatusBadge(tone: tone, label: tone.name),
              ),
            )
            .toList(),
      ),
    );
    await capture(tester, 'phase16_glass_status_badges');
  });

  testWidgets('golden: glass circular progress ring', (tester) async {
    await pumpComponent(
      tester,
      const GlassProgressIndicator.circular(value: 0.75, centerLabel: '75%'),
    );
    await capture(tester, 'phase16_glass_progress_ring');
  });

  testWidgets('golden: glass dialog', (tester) async {
    await pumpComponent(
      tester,
      Builder(
        builder: (context) {
          return TextButton(
            onPressed: () {
              GlassDialog.show<void>(
                context,
                title: const Text('Delete task?'),
                content: const Text(
                  '"Revise binary trees" will be removed from your list.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Delete'),
                  ),
                ],
              );
            },
            child: const Text('Open dialog'),
          );
        },
      ),
    );
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Delete task?'), findsOneWidget);
    await capture(tester, 'phase16_glass_dialog');
  });
}
