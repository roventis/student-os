import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/core/theme/app_theme.dart';
import 'package:student_os/core/theme/tokens.dart';
import 'package:student_os/shared/widgets/cards.dart';
import 'package:student_os/shared/widgets/glass/glass.dart';

void _noop(int _) {}

/// Phase 1.6 glass library tests: variants, the reduced-blur fallback,
/// the one-blur-per-surface performance contract, and every component's
/// basic rendering + interaction contract.
void main() {
  Future<void> pumpGlass(
    WidgetTester tester,
    Widget child, {
    ThemeData? theme,
    GlassMode? mode,
  }) async {
    Widget app = MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(body: child),
    );
    if (mode != null) {
      app = GlassModeScope(mode: mode, child: app);
    }
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  group('GlassSurface', () {
    testWidgets('full mode renders one scoped BackdropFilter', (tester) async {
      await pumpGlass(
        tester,
        const GlassSurface(child: Text('hello')),
        mode: GlassMode.full,
      );
      expect(find.text('hello'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsWidgets);
      // The blur is clipped to the surface, not full-screen.
      expect(find.byType(ClipRRect), findsWidgets);
    });

    testWidgets('reduced mode renders no blur filter, opaque fill', (
      tester,
    ) async {
      await pumpGlass(
        tester,
        const GlassSurface(child: Text('hello')),
        mode: GlassMode.reduced,
      );
      expect(find.text('hello'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
      // The surface renders the opaque fallback fill, not a blur.
      final fallback = GlassTokens.fallbackFill(
        GlassVariant.primary,
        Brightness.light,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == fallback,
        ),
        findsOneWidget,
      );
    });

    testWidgets('tap + semantic label work', (tester) async {
      var tapped = false;
      await pumpGlass(
        tester,
        GlassSurface(
          onTap: () => tapped = true,
          semanticLabel: 'Tap me',
          child: const Text('hello'),
        ),
      );
      await tester.tap(find.text('hello'));
      expect(tapped, isTrue);
      expect(tester.getSemantics(find.byType(GlassSurface)), isNotNull);
    });

    testWidgets('scaffold + card composition has exactly one blur', (
      tester,
    ) async {
      // Performance contract: the background paints no blur; each card
      // contributes exactly one filter. A shell with one card = 1 filter.
      await pumpGlass(
        tester,
        const GlassScaffold(body: GlassCard(child: Text('card'))),
        mode: GlassMode.full,
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
    });
  });

  group('GlassModeScope', () {
    testWidgets('defaults to full when no scope is installed', (tester) async {
      late GlassMode seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              seen = GlassModeScope.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen, GlassMode.full);
    });

    testWidgets('a nested scope overrides the mode locally', (tester) async {
      await pumpGlass(
        tester,
        const GlassModeScope(
          mode: GlassMode.reduced,
          child: GlassSurface(child: Text('reduced here')),
        ),
        mode: GlassMode.full,
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('cards', () {
    testWidgets('GlassCard renders child and honours the variant', (
      tester,
    ) async {
      await pumpGlass(
        tester,
        const GlassCard(
          variant: GlassVariant.secondary,
          child: Text('panel content'),
        ),
      );
      expect(find.text('panel content'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('GlassPanel renders as the secondary surface', (tester) async {
      await pumpGlass(tester, const GlassPanel(child: Text('info')));
      expect(find.text('info'), findsOneWidget);
    });

    testWidgets('GlassMetricCard shows label, value and delta', (tester) async {
      await pumpGlass(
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
      expect(find.text('Attendance'), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('+4%'), findsOneWidget);
    });

    testWidgets('GlassChartContainer shows title and child', (tester) async {
      await pumpGlass(
        tester,
        const GlassChartContainer(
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
    testWidgets('GlassAppBar shows its title', (tester) async {
      await pumpGlass(
        tester,
        Scaffold(
          appBar: const GlassAppBar(title: Text('Schedule')),
          body: const SizedBox(),
        ),
      );
      expect(find.text('Schedule'), findsOneWidget);
    });

    testWidgets('GlassNavigationBar selects and reports taps', (tester) async {
      var selected = 0;
      await pumpGlass(
        tester,
        GlassNavigationBar(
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

    testWidgets('GlassNavigationBar.floating renders a pill', (tester) async {
      await pumpGlass(
        tester,
        const GlassNavigationBar.floating(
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

    testWidgets('GlassFloatingActionButton fires onPressed', (tester) async {
      var pressed = false;
      await pumpGlass(
        tester,
        GlassFloatingActionButton(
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
    testWidgets('GlassDialog.show returns the popped value', (tester) async {
      bool? result;
      await pumpGlass(
        tester,
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                result = await GlassDialog.show<bool>(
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

    testWidgets('showGlassBottomSheet shows title, children and Apply', (
      tester,
    ) async {
      var applied = false;
      await pumpGlass(
        tester,
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () {
                showGlassBottomSheet<void>(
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
    testWidgets('GlassSearchField shows a clear button while typing', (
      tester,
    ) async {
      await pumpGlass(tester, const GlassSearchField(hintText: 'Search tasks'));
      expect(find.text('Search tasks'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'math');
      await tester.pump();
      expect(find.byTooltip('Clear search'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.byTooltip('Clear search'), findsNothing);
    });

    testWidgets('GlassInputField shows label and error text', (tester) async {
      await pumpGlass(
        tester,
        const GlassInputField(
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
    testWidgets('GlassStatusBadge renders every tone with icon + text', (
      tester,
    ) async {
      for (final tone in BadgeTone.values) {
        await pumpGlass(tester, GlassStatusBadge(tone: tone, label: tone.name));
        expect(find.text(tone.name), findsOneWidget);
        expect(find.byType(Icon), findsWidgets);
      }
    });

    testWidgets('GlassProgressIndicator shows the percentage', (tester) async {
      await pumpGlass(tester, const GlassProgressIndicator(value: 0.75));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await pumpGlass(
        tester,
        const GlassProgressIndicator.circular(value: 0.75, centerLabel: '75%'),
      );
      expect(find.text('75%'), findsOneWidget);
    });

    testWidgets('GlassNotificationTile marks unread in semantics', (
      tester,
    ) async {
      await pumpGlass(
        tester,
        const GlassNotificationTile(
          title: 'Exam on Monday',
          body: 'Mathematics mid-term.',
          timestamp: '2h ago',
        ),
      );
      expect(find.text('Exam on Monday'), findsOneWidget);
      final semantics = tester.getSemantics(find.byType(GlassNotificationTile));
      expect(semantics.label, contains('Unread'));
    });

    testWidgets('GlassProfileCard shows initials, name and subtitle', (
      tester,
    ) async {
      await pumpGlass(
        tester,
        const GlassProfileCard(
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
    testWidgets('dark glass theme builds the shell', (tester) async {
      await pumpGlass(
        tester,
        const GlassScaffold(body: GlassCard(child: Text('dark card'))),
        theme: AppTheme.dark,
      );
      expect(find.text('dark card'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    test('glass motion tokens sit in the specified bands', () {
      expect(AppMotion.micro.inMilliseconds, inInclusiveRange(120, 180));
      expect(AppMotion.card.inMilliseconds, inInclusiveRange(180, 260));
      expect(AppMotion.screen.inMilliseconds, inInclusiveRange(240, 320));
      expect(AppMotion.hero.inMilliseconds, inInclusiveRange(350, 450));
    });

    test('glass blur radii are ordered secondary < primary < floating', () {
      expect(GlassTokens.blurSecondary, lessThan(GlassTokens.blurPrimary));
      expect(GlassTokens.blurPrimary, lessThan(GlassTokens.blurFloating));
    });
  });
}
