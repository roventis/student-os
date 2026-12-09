import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/theme/app_theme.dart';
import 'package:student_os/core/theme/tokens.dart';
import 'package:student_os/shared/widgets/cards.dart';
import 'package:student_os/shared/widgets/surface/surface.dart';

void _noop(int _) {}

/// Phase 1.8 surface library tests: variants, the zero-blur contract
/// (no BackdropFilter anywhere — the glass system was removed), and
/// every component's basic rendering + interaction contract.
void main() {
  Future<void> pumpSurface(
    WidgetTester tester,
    Widget child, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SurfaceSurface', () {
    testWidgets('renders an opaque fill and zero BackdropFilter', (
      tester,
    ) async {
      await pumpSurface(tester, const SurfaceSurface(child: Text('hello')));
      expect(find.text('hello'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
      // The surface renders the opaque primary fill.
      final fill = SurfaceTokens.fill(SurfaceVariant.primary, Brightness.light);
      expect(fill.a, 1.0); // opaque by design
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == fill,
        ),
        findsOneWidget,
      );
    });

    testWidgets('every variant renders zero BackdropFilter', (tester) async {
      for (final variant in SurfaceVariant.values) {
        await pumpSurface(
          tester,
          SurfaceSurface(variant: variant, child: const Text('hello')),
        );
        expect(find.text('hello'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsNothing);
      }
    });

    testWidgets('tap + semantic label work', (tester) async {
      var tapped = false;
      await pumpSurface(
        tester,
        SurfaceSurface(
          onTap: () => tapped = true,
          semanticLabel: 'Tap me',
          child: const Text('hello'),
        ),
      );
      await tester.tap(find.text('hello'));
      expect(tapped, isTrue);
      expect(tester.getSemantics(find.byType(SurfaceSurface)), isNotNull);
    });

    testWidgets('scaffold + card composition has zero blur', (tester) async {
      // Contract: the background paints no blur and no card contributes
      // a filter — a shell with one card still has zero BackdropFilter.
      await pumpSurface(
        tester,
        const SurfaceScaffold(body: SurfaceCard(child: Text('card'))),
      );
      expect(find.text('card'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('SurfaceMaterial', () {
    testWidgets('fills are opaque and differ between light and dark', (
      tester,
    ) async {
      SurfaceMaterial? light;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              light = SurfaceMaterial.of(context, SurfaceVariant.primary);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      SurfaceMaterial? dark;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) {
              dark = SurfaceMaterial.of(context, SurfaceVariant.primary);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(light, isNotNull);
      expect(dark, isNotNull);
      expect(light!.fill.a, 1.0);
      expect(dark!.fill.a, 1.0);
      expect(light!.fill, isNot(dark!.fill));
    });

    testWidgets('secondary casts no shadow, floating casts the largest', (
      tester,
    ) async {
      SurfaceMaterial? secondary;
      SurfaceMaterial? floating;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              secondary = SurfaceMaterial.of(context, SurfaceVariant.secondary);
              floating = SurfaceMaterial.of(context, SurfaceVariant.floating);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(secondary, isNotNull);
      expect(floating, isNotNull);
      expect(secondary!.shadows, isEmpty);
      expect(floating!.shadows, isNotEmpty);
    });

    testWidgets('SurfaceScaffold alone paints no blur', (tester) async {
      await pumpSurface(
        tester,
        const SurfaceScaffold(body: Text('plain body')),
      );
      expect(find.text('plain body'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('cards', () {
    testWidgets('SurfaceCard renders child and honours the variant', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        const SurfaceCard(
          variant: SurfaceVariant.secondary,
          child: Text('panel content'),
        ),
      );
      expect(find.text('panel content'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('SurfacePanel renders as the secondary surface', (
      tester,
    ) async {
      await pumpSurface(tester, const SurfacePanel(child: Text('info')));
      expect(find.text('info'), findsOneWidget);
    });

    testWidgets('SurfaceMetricCard shows label, value and delta', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        const SurfaceMetricCard(
          icon: Icons.school,
          label: 'Attendance',
          value: '92%',
          subtext: 'This month',
          delta: '+4%',
          deltaTone: BadgeTone.success,
        ),
      );
      expect(find.text('Attendance'), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('+4%'), findsOneWidget);
    });

    testWidgets('SurfaceChartContainer shows title and child', (tester) async {
      await pumpSurface(
        tester,
        const SurfaceChartContainer(
          title: 'Weekly progress',
          subtitle: 'Last 7 days',
          child: Text('chart goes here'),
        ),
      );
      expect(find.text('Weekly progress'), findsOneWidget);
      expect(find.text('Last 7 days'), findsOneWidget);
      expect(find.text('chart goes here'), findsOneWidget);
    });
  });

  group('chrome', () {
    testWidgets('SurfaceAppBar shows its title', (tester) async {
      await pumpSurface(
        tester,
        Scaffold(
          appBar: const SurfaceAppBar(title: Text('Schedule')),
          body: const SizedBox(),
        ),
      );
      expect(find.text('Schedule'), findsOneWidget);
    });

    testWidgets('SurfaceNavigationBar selects and reports taps', (
      tester,
    ) async {
      var selected = 0;
      await pumpSurface(
        tester,
        SurfaceNavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (i) => selected = i,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(
              icon: Icon(Icons.calendar_today),
              label: 'Schedule',
            ),
          ],
        ),
      );
      expect(find.text('Home'), findsOneWidget);
      await tester.tap(find.text('Schedule'));
      expect(selected, 1);
    });

    testWidgets('SurfaceNavigationBar.floating renders a pill', (tester) async {
      await pumpSurface(
        tester,
        const SurfaceNavigationBar.floating(
          selectedIndex: 0,
          onDestinationSelected: _noop,
          destinations: [
            NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(
              icon: Icon(Icons.calendar_today),
              label: 'Schedule',
            ),
          ],
        ),
      );
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('SurfaceFloatingActionButton fires onPressed', (tester) async {
      var pressed = false;
      await pumpSurface(
        tester,
        SurfaceFloatingActionButton(
          icon: Icons.add,
          label: 'Add',
          tooltip: 'Add task',
          onPressed: () => pressed = true,
        ),
      );
      await tester.tap(find.text('Add'));
      expect(pressed, isTrue);
    });
  });

  group('overlays', () {
    testWidgets('SurfaceDialog.show returns the popped value', (tester) async {
      bool? result;
      await pumpSurface(
        tester,
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                result = await SurfaceDialog.show<bool>(
                  context,
                  title: const Text('Delete task?'),
                  content: const Text('This cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Delete'),
                    ),
                  ],
                );
              },
              child: const Text('Open'),
            );
          },
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete task?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('showSurfaceBottomSheet shows title, children and Apply', (
      tester,
    ) async {
      var applied = false;
      await pumpSurface(
        tester,
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () {
                showSurfaceBottomSheet<void>(
                  context,
                  title: 'Filter tasks',
                  children: const [Text('Option A')],
                  onApply: () => applied = true,
                );
              },
              child: const Text('Open'),
            );
          },
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Filter tasks'), findsOneWidget);
      expect(find.text('Option A'), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(applied, isTrue);
    });
  });

  group('fields', () {
    testWidgets('SurfaceSearchField shows a clear button while typing', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        const SurfaceSearchField(hintText: 'Search tasks'),
      );
      expect(find.text('Search tasks'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'math');
      await tester.pump();
      expect(find.byTooltip('Clear search'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.byTooltip('Clear search'), findsNothing);
    });

    testWidgets('SurfaceInputField shows label and error text', (tester) async {
      await pumpSurface(
        tester,
        const SurfaceInputField(
          label: 'Name',
          hint: 'Enter your name',
          errorText: 'Required',
        ),
      );
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
    });
  });

  group('tiles', () {
    testWidgets('SurfaceStatusBadge renders every tone with icon + text', (
      tester,
    ) async {
      for (final tone in BadgeTone.values) {
        await pumpSurface(
          tester,
          SurfaceStatusBadge(tone: tone, label: tone.name),
        );
        expect(find.text(tone.name), findsOneWidget);
        expect(find.byType(Icon), findsWidgets);
      }
    });

    testWidgets('SurfaceProgressIndicator shows the percentage', (
      tester,
    ) async {
      await pumpSurface(tester, const SurfaceProgressIndicator(value: 0.75));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await pumpSurface(
        tester,
        const SurfaceProgressIndicator.circular(
          value: 0.75,
          centerLabel: '75%',
        ),
      );
      expect(find.text('75%'), findsOneWidget);
    });

    testWidgets('SurfaceNotificationTile marks unread in semantics', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        const SurfaceNotificationTile(
          title: 'Exam on Monday',
          body: 'Mathematics mid-term.',
          timestamp: '2h ago',
        ),
      );
      expect(find.text('Exam on Monday'), findsOneWidget);
      final semantics = tester.getSemantics(
        find.byType(SurfaceNotificationTile),
      );
      expect(semantics.label, contains('Unread'));
    });

    testWidgets('SurfaceProfileCard shows initials, name and subtitle', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        const SurfaceProfileCard(
          name: 'Prajwal C',
          initials: 'PC',
          subtitle: 'Student · Grade 10',
        ),
      );
      expect(find.text('PC'), findsOneWidget);
      expect(find.text('Prajwal C'), findsOneWidget);
      expect(find.text('Student · Grade 10'), findsOneWidget);
    });
  });

  group('theme', () {
    testWidgets('dark surface theme builds the shell', (tester) async {
      await pumpSurface(
        tester,
        const SurfaceScaffold(body: SurfaceCard(child: Text('dark card'))),
        theme: AppTheme.dark,
      );
      expect(find.text('dark card'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });

    test('surface motion tokens sit in the specified bands', () {
      expect(AppMotion.micro.inMilliseconds, inInclusiveRange(120, 180));
      expect(AppMotion.card.inMilliseconds, inInclusiveRange(180, 260));
      expect(AppMotion.screen.inMilliseconds, inInclusiveRange(240, 320));
      expect(AppMotion.hero.inMilliseconds, inInclusiveRange(350, 450));
    });

    test('surface shadow scale is ordered secondary < primary < floating', () {
      final secondary = SurfaceTokens.shadows(
        SurfaceVariant.secondary,
        Brightness.light,
      );
      final primary = SurfaceTokens.shadows(
        SurfaceVariant.primary,
        Brightness.light,
      );
      final floating = SurfaceTokens.shadows(
        SurfaceVariant.floating,
        Brightness.light,
      );
      expect(secondary, isEmpty);
      expect(primary, isNotEmpty);
      expect(floating, isNotEmpty);
      expect(floating.first.blurRadius, greaterThan(primary.first.blurRadius));
    });

    test('surface variant fills are all opaque', () {
      for (final variant in SurfaceVariant.values) {
        for (final brightness in Brightness.values) {
          expect(
            SurfaceTokens.fill(variant, brightness).a,
            1.0,
            reason: '${variant.name} / $brightness must be opaque',
          );
        }
      }
    });
  });
}
