import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/app/app.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/onboarding_provider.dart';
import 'package:student_os/core/providers/role_provider.dart';
import 'package:student_os/core/providers/schedule_provider.dart';
import 'package:student_os/core/providers/theme_provider.dart';
import 'package:student_os/shared/widgets/cards.dart';
import 'package:student_os/shared/widgets/surface/surface.dart';

import 'test_helpers.dart';

/// Wave 3b (2026-12-09) UI tests: global search, dashboard
/// personalization, advanced filters, rebuilt settings, and the
/// wave-3a leftover "no more classes today" empty state.
///
/// Helpers here use [pumpApp]/[tapNav] from test_helpers.dart. The
/// custom [pumpWave3b] exists only for the cases pumpApp cannot
/// express (a clock past 12:30, a dark theme, a text-scale factor,
/// the unseen-onboarding flow).
/// NotifierProvider has no overrideWithValue in this Riverpod
/// version, so the fixed-value overrides are tiny subclasses (the
/// same pattern test_helpers.dart uses for its private helpers).
class _SeenOnboarding3b extends OnboardingNotifier {
  @override
  bool build() => true;
}

class _UnseenOnboarding3b extends OnboardingNotifier {
  @override
  bool build() => false;
}

class _FixedRole3b extends RoleNotifier {
  _FixedRole3b(this.role);
  final UserRole? role;
  @override
  UserRole? build() => role;
}

class _FixedTheme3b extends ThemeNotifier {
  _FixedTheme3b(this.mode);
  final AppThemeMode mode;
  @override
  AppThemeMode build() => mode;
}

Future<void> pumpWave3b(
  WidgetTester tester, {
  UserRole role = UserRole.student,
  bool onboardingSeen = true,
  DateTime? now,
  AppThemeMode themeMode = AppThemeMode.system,
  Size? surfaceSize,
  double? textScaleFactor,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  Widget app = ProviderScope(
    overrides: [
      onboardingProvider.overrideWith(
        () => onboardingSeen ? _SeenOnboarding3b() : _UnseenOnboarding3b(),
      ),
      roleProvider.overrideWith(() => _FixedRole3b(role)),
      themeProvider.overrideWith(() => _FixedTheme3b(themeMode)),
      scheduleNowProvider.overrideWithValue(
        now ?? DateTime(2026, 12, 9, 8, 33),
      ),
    ],
    child: const StudentOsApp(),
  );
  if (textScaleFactor != null) {
    final base = MediaQueryData.fromView(tester.view);
    app = MediaQuery(
      data: base.copyWith(textScaler: TextScaler.linear(textScaleFactor)),
      child: app,
    );
  }
  await tester.pumpWidget(app);
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

/// Opens the global search screen from the student dashboard header.
Future<void> openSearch(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Search'));
  await tester.pumpAndSettle();
  expect(find.text('Search'), findsOneWidget);
}

/// Opens Settings from the profile tab (the tile sits below the fold
/// once the wave-3b profile grew taller — scroll it into view first).
Future<void> openSettingsFromProfile(WidgetTester tester) async {
  await tapNav(tester, 4);
  await tester.ensureVisible(find.text('Settings'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Settings'));
  await tester.pumpAndSettle();
  expect(find.text('Appearance'), findsOneWidget);
}

/// Opens the notifications screen from the dashboard header button.
Future<void> openNotifications(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Notifications'));
  await tester.pumpAndSettle();
  expect(find.text('Notifications'), findsOneWidget);
}

/// Opens the "Customise dashboard" sheet from the student dashboard.
Future<void> openCustomiseSheet(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Customise dashboard'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Customise dashboard'));
  await tester.pumpAndSettle();
  expect(find.text('Density'), findsOneWidget);
  expect(find.text('Sections'), findsOneWidget);
}

/// The Switch for one section row inside the open customise sheet.
/// Scoped to the bottom sheet: the dashboard behind the sheet shows
/// the same section labels.
Finder sectionSwitch(String label) {
  final row = find.ancestor(
    of: find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text(label),
    ),
    matching: find.byType(SurfacePanel),
  );
  return find.descendant(of: row, matching: find.byType(Switch));
}

/// Font weight of the last 'title' Text in the tree — the topmost
/// route wins, so on the notifications screen this is the list tile,
/// not the dashboard tile behind it.
FontWeight? titleWeight(WidgetTester tester, String title) {
  final text = tester.widget<Text>(find.text(title).last);
  return text.style?.fontWeight;
}

void main() {
  group('wave 3b search', () {
    testWidgets('groups class results by category', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'Data Structures');
      await tester.pumpAndSettle();
      expect(find.text('Classes'), findsOneWidget);
      // The result subtitle carries the day list, which no dashboard
      // row has — it identifies the search result exactly.
      // ('Data Structures' runs on Mon and Thu.)
      expect(find.text('Dr. Meera Nair · LH-204 · Mon · Thu'), findsOneWidget);
      expect(find.textContaining('Dr. Meera Nair'), findsWidgets);
    });

    testWidgets('groups task results by category', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'binary trees');
      await tester.pumpAndSettle();
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsOneWidget);
    });

    testWidgets('groups announcement results by category', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'Mid-term');
      await tester.pumpAndSettle();
      expect(find.text('Announcements'), findsOneWidget);
      expect(find.text('Mid-term timetable published'), findsOneWidget);
    });

    testWidgets('no-results empty state with Clear search', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'zzzzqqq');
      await tester.pumpAndSettle();
      expect(find.text('No results for "zzzzqqq"'), findsOneWidget);
      await tester.tap(find.text('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Try searching for'), findsOneWidget);
    });

    testWidgets('class result navigates to the schedule', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'Data Structures');
      await tester.pumpAndSettle();
      // .last: the topmost route's result row wins over the search
      // field text and the dashboard row behind it.
      await tester.tap(find.text('Data Structures').last);
      await tester.pumpAndSettle();
      expect(find.text('Daily'), findsOneWidget);
    });

    testWidgets('task result navigates to the tasks screen', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'binary trees');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Revise binary trees').last);
      await tester.pumpAndSettle();
      expect(find.text('Filter'), findsOneWidget);
    });

    testWidgets('announcement result opens the detail screen', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'Fee installment');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fee installment 2 due 15 Dec').last);
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Second installment of semester fees is due 15 Dec',
        ),
        findsOneWidget,
      );
    });

    testWidgets('recent searches are saved and cleared', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.enterText(find.byType(TextField), 'Mid-term');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await openSearch(tester);
      expect(find.text('Recent searches'), findsOneWidget);
      // One match is the 'Mid-term' suggestion chip; the second is the
      // saved recent row.
      expect(find.text('Mid-term'), findsNWidgets(2));
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Recent searches'), findsNothing);
      expect(find.text('Mid-term'), findsOneWidget);
    });

    testWidgets('suggestion chip fills the query', (tester) async {
      await pumpApp(tester);
      await openSearch(tester);
      await tester.tap(find.text('Fee installment'));
      await tester.pumpAndSettle();
      expect(find.text('Announcements'), findsOneWidget);
      expect(find.text('Fee installment 2 due 15 Dec'), findsOneWidget);
    });
  });

  group('wave 3b dashboard personalization', () {
    testWidgets('customise sheet opens from the student dashboard', (
      tester,
    ) async {
      await pumpApp(tester);
      await openCustomiseSheet(tester);
      // Scoped to the sheet: the dashboard behind it shows the same
      // section labels.
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text('Up next')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheet, matching: find.text('Study planner')),
        findsOneWidget,
      );
    });

    testWidgets('hiding a section removes it, showing restores it', (
      tester,
    ) async {
      await pumpApp(tester);
      await openCustomiseSheet(tester);
      await tester.ensureVisible(sectionSwitch('Study planner'));
      await tester.pumpAndSettle();
      await tester.tap(sectionSwitch('Study planner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Study planner'), findsNothing);

      await openCustomiseSheet(tester);
      await tester.ensureVisible(sectionSwitch('Study planner'));
      await tester.pumpAndSettle();
      await tester.tap(sectionSwitch('Study planner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Study planner'), findsOneWidget);
    });

    testWidgets('reordering moves a section above its neighbour', (
      tester,
    ) async {
      await pumpApp(tester);
      // Announcements sits below the AI card in the default order.
      final beforeAi = tester.getTopLeft(find.text('AI Study Assistant')).dy;
      final beforeAnnouncements = tester
          .getTopLeft(find.text('Announcements'))
          .dy;
      expect(beforeAnnouncements, greaterThan(beforeAi));

      await openCustomiseSheet(tester);
      await tester.ensureVisible(find.byTooltip('Move Announcements up'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Move Announcements up'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      final afterAi = tester.getTopLeft(find.text('AI Study Assistant')).dy;
      final afterAnnouncements = tester
          .getTopLeft(find.text('Announcements'))
          .dy;
      expect(afterAnnouncements, lessThan(afterAi));
    });

    testWidgets('reset restores the default layout', (tester) async {
      await pumpApp(tester);
      await openCustomiseSheet(tester);
      await tester.ensureVisible(sectionSwitch('Study planner'));
      await tester.pumpAndSettle();
      await tester.tap(sectionSwitch('Study planner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Study planner'), findsNothing);

      await openCustomiseSheet(tester);
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Study planner'), findsOneWidget);
    });

    testWidgets('compact density applies from the sheet', (tester) async {
      await pumpApp(tester);
      await openCustomiseSheet(tester);
      await tester.tap(find.text('Compact'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      final context = tester.element(find.text("Today's classes"));
      expect(Theme.of(context).visualDensity, VisualDensity.compact);
    });

    testWidgets('faculty dashboard supports customise too', (tester) async {
      await pumpApp(tester, role: UserRole.faculty);
      await openCustomiseSheet(tester);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Students in Section A'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('parent dashboard does not offer customise', (tester) async {
      await pumpApp(tester, role: UserRole.parent);
      expect(find.text('Customise dashboard'), findsNothing);
    });
  });

  group('wave 3b tasks filters', () {
    Future<void> openFilterSheet(WidgetTester tester) async {
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Priority'), findsOneWidget);
      expect(find.text('Due date'), findsOneWidget);
    }

    Future<void> applySheet(WidgetTester tester) async {
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
    }

    testWidgets('status filter shows only done tasks', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 2);
      await openFilterSheet(tester);
      await tester.tap(find.text('Done'));
      await applySheet(tester);
      expect(find.text('Status: Done'), findsOneWidget);
      expect(find.text('Read OS chapter 4'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsNothing);
    });

    testWidgets('due filter shows only tasks due today', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 2);
      await openFilterSheet(tester);
      // The Due date group sits below the fold in the sheet.
      await tester.ensureVisible(find.text('Due today'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Due today'));
      await applySheet(tester);
      expect(find.text('Due: Due today'), findsOneWidget);
      expect(find.text('Read OS chapter 4'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsNothing);
    });

    testWidgets('priority filter shows only high-priority tasks', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapNav(tester, 2);
      await openFilterSheet(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('High'),
        ),
      );
      await applySheet(tester);
      expect(find.text('Priority: High'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsOneWidget);
      expect(find.text('Finish DBMS ER diagram'), findsNothing);
    });

    testWidgets('clear-all chip removes every active filter', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 2);
      await openFilterSheet(tester);
      await tester.tap(find.text('Done'));
      await applySheet(tester);
      expect(find.text('Status: Done'), findsOneWidget);
      // The delete button is reached by its tooltip ('Clear Clear
      // all', from the chip's deleteButtonTooltipMessage) — the
      // rendered delete icon is not findable via find.byIcon.
      await tester.tap(find.byTooltip('Clear Clear all'));
      await tester.pumpAndSettle();
      expect(find.text('Status: Done'), findsNothing);
      expect(find.text('Revise binary trees'), findsOneWidget);
    });

    testWidgets('add task with High priority shows the High badge', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapNav(tester, 2);
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Prepare physics notes');
      await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('High')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Prepare physics notes'), findsOneWidget);
      // The seeded 'Revise binary trees' is also High.
      expect(find.text('High'), findsNWidgets(2));
    });

    testWidgets('clear completed removes done tasks after confirming', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapNav(tester, 2);
      await openFilterSheet(tester);
      // The clear-completed button sits below the fold in the sheet.
      await tester.ensureVisible(find.text('Clear completed (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear completed (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Clear completed tasks?'), findsOneWidget);
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Read OS chapter 4'), findsNothing);
      expect(find.text('Revise binary trees'), findsOneWidget);
    });
  });

  group('wave 3b schedule filter', () {
    testWidgets('subject chip filters the daily view', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 1);
      // Tap the chip, not the class row: both render the subject name.
      await tester.tap(find.widgetWithText(FilterChip, 'Data Structures'));
      await tester.pumpAndSettle();
      expect(find.text('Data Structures'), findsWidgets);
      expect(find.text('Prof. Arjun Rao · Lab 3'), findsNothing);
      await tester.tap(find.widgetWithText(FilterChip, 'All subjects'));
      await tester.pumpAndSettle();
      expect(find.text('Prof. Arjun Rao · Lab 3'), findsOneWidget);
    });

    testWidgets('subject chip filters the weekly view', (tester) async {
      await pumpApp(tester);
      await tapNav(tester, 1);
      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      // The subject row scrolls horizontally; bring the chip in.
      await tester.ensureVisible(
        find.widgetWithText(FilterChip, 'Mathematics IV'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Mathematics IV'));
      await tester.pumpAndSettle();
      expect(find.text('Tue'), findsOneWidget);
      expect(find.text('No Mathematics IV'), findsWidgets);
    });
  });

  group('wave 3b attendance filters', () {
    Future<void> openMarking(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Mark').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark').first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Data Structures').first);
      await tester.pumpAndSettle();
      expect(find.text('Aarav Sharma'), findsOneWidget);
    }

    testWidgets('name search filters the roster', (tester) async {
      await pumpApp(tester, role: UserRole.faculty);
      await openMarking(tester);
      await tester.enterText(find.byType(TextField), 'Diya');
      await tester.pumpAndSettle();
      expect(find.text('Diya Patel'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsNothing);
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.text('Aarav Sharma'), findsOneWidget);
    });

    testWidgets('absent-only chip shows the empty state, then clears', (
      tester,
    ) async {
      await pumpApp(tester, role: UserRole.faculty);
      await openMarking(tester);
      await tester.ensureVisible(find.text('Absent only'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Absent only'));
      await tester.pumpAndSettle();
      expect(find.text('No matching students'), findsOneWidget);
      await tester.tap(find.text('Clear search and filter'));
      await tester.pumpAndSettle();
      expect(find.text('Aarav Sharma'), findsOneWidget);
    });
  });

  group('wave 3b notifications', () {
    testWidgets('category chip filters the list', (tester) async {
      await pumpApp(tester);
      await openNotifications(tester);
      // Tap the chip, not the group header: both render the tag name.
      await tester.tap(find.widgetWithText(FilterChip, 'Fees'));
      await tester.pumpAndSettle();
      // Scoped to NotificationItem tiles: the dashboard behind the
      // route shows the same announcement titles.
      expect(
        find.widgetWithText(NotificationItem, 'Fee installment 2 due 15 Dec'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(NotificationItem, 'Mid-term timetable published'),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(NotificationItem, 'Mid-term timetable published'),
        findsOneWidget,
      );
    });

    testWidgets('opening a detail marks that announcement read', (
      tester,
    ) async {
      await pumpApp(tester);
      await openNotifications(tester);
      // Unread titles are bold (w700); read titles are semibold (w600).
      expect(
        titleWeight(tester, 'Mid-term timetable published'),
        FontWeight.w700,
      );
      await tester.tap(
        find.widgetWithText(NotificationItem, 'Mid-term timetable published'),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('mid-term examinations begin'),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        titleWeight(tester, 'Mid-term timetable published'),
        FontWeight.w600,
      );
      // The other two announcements are still unread.
      expect(titleWeight(tester, 'Library hours extended'), FontWeight.w700);
      expect(
        titleWeight(tester, 'Fee installment 2 due 15 Dec'),
        FontWeight.w700,
      );
    });

    testWidgets('mark all read clears every unread dot', (tester) async {
      await pumpApp(tester);
      await openNotifications(tester);
      expect(
        titleWeight(tester, 'Mid-term timetable published'),
        FontWeight.w700,
      );
      await tester.tap(find.byTooltip('Mark all read'));
      await tester.pumpAndSettle();
      expect(
        titleWeight(tester, 'Mid-term timetable published'),
        FontWeight.w600,
      );
      expect(titleWeight(tester, 'Library hours extended'), FontWeight.w600);
      expect(
        titleWeight(tester, 'Fee installment 2 due 15 Dec'),
        FontWeight.w600,
      );
    });

    testWidgets('all categories off shows the empty state', (tester) async {
      await pumpApp(tester);
      await openSettingsFromProfile(tester);
      for (final tag in ['Exams', 'Campus', 'Fees']) {
        await tester.ensureVisible(find.text(tag));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.widgetWithText(SwitchListTile, tag),
            matching: find.byType(Switch),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('$tag notifications off'), findsOneWidget);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications are off'), findsOneWidget);
      expect(find.text('Open settings'), findsOneWidget);
    });
  });

  group('wave 3b settings', () {
    testWidgets('rebuilt sections render', (tester) async {
      await pumpApp(tester);
      await openSettingsFromProfile(tester);
      expect(find.text('Display'), findsOneWidget);
      expect(find.text('Accessibility'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Device default'), findsOneWidget);
      expect(find.text('Reduced motion'), findsOneWidget);
      expect(find.text('Screen reader (TalkBack)'), findsOneWidget);
    });

    testWidgets('density switch applies and reports back', (tester) async {
      await pumpApp(tester);
      await openSettingsFromProfile(tester);
      await tester.tap(find.text('Compact'));
      await tester.pumpAndSettle();
      expect(find.text('Density set to Compact'), findsOneWidget);
      final context = tester.element(find.text('Settings'));
      expect(Theme.of(context).visualDensity, VisualDensity.compact);
      await tester.tap(find.text('Comfortable'));
      await tester.pumpAndSettle();
      expect(find.text('Density set to Comfortable'), findsOneWidget);
    });

    testWidgets('large text size applies a 1.3x floor', (tester) async {
      await pumpApp(tester);
      await openSettingsFromProfile(tester);
      await tester.ensureVisible(find.text('Large'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      expect(find.text('Text size set to Large'), findsOneWidget);
      final context = tester.element(find.text('Settings'));
      expect(MediaQuery.textScalerOf(context).scale(10), closeTo(13, 0.001));
    });

    testWidgets('reduced motion toggle reports back', (tester) async {
      await pumpApp(tester);
      await openSettingsFromProfile(tester);
      await tester.ensureVisible(find.text('Reduced motion'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(SwitchListTile, 'Reduced motion'),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reduced motion on'), findsOneWidget);
    });

    testWidgets('switching a category off hides it from notifications', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettingsFromProfile(tester);
      await tester.ensureVisible(find.text('Exams'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(SwitchListTile, 'Exams'),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Exams notifications off'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      // Back from Settings lands on the profile tab — the
      // notifications button lives on the dashboard header.
      await tapNav(tester, 0);
      await openNotifications(tester);
      expect(
        find.widgetWithText(NotificationItem, 'Mid-term timetable published'),
        findsNothing,
      );
      expect(
        find.widgetWithText(NotificationItem, 'Fee installment 2 due 15 Dec'),
        findsOneWidget,
      );
    });
  });

  group('wave 3b no more classes today (wave 3a leftover)', () {
    testWidgets('student dashboard shows the empty state after 12:30', (
      tester,
    ) async {
      await pumpWave3b(tester, now: DateTime(2026, 12, 9, 13, 0));
      expect(find.text('No more classes today'), findsOneWidget);
    });
  });

  group('wave 3b onboarding', () {
    testWidgets('pages scroll and Back returns to the previous page', (
      tester,
    ) async {
      await pumpWave3b(tester, onboardingSeen: false);
      expect(find.text('Learn'), findsOneWidget);
      expect(find.text('Back'), findsNothing);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Organise'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Learn'), findsOneWidget);
      expect(find.text('Back'), findsNothing);
    });
  });

  group('wave 3b responsive', () {
    testWidgets('search at 320dp, 1.5x text, dark theme', (tester) async {
      await pumpWave3b(
        tester,
        surfaceSize: const Size(320, 568),
        textScaleFactor: 1.5,
        themeMode: AppThemeMode.dark,
      );
      await openSearch(tester);
      expect(find.text('Try searching for'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tasks at 430dp, 1.0x text, light theme', (tester) async {
      await pumpApp(tester, surfaceSize: const Size(430, 932));
      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('settings at 375dp, 1.3x text', (tester) async {
      await pumpWave3b(
        tester,
        surfaceSize: const Size(375, 667),
        textScaleFactor: 1.3,
      );
      await openSettingsFromProfile(tester);
      expect(find.text('Appearance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('schedule at 360dp', (tester) async {
      await pumpApp(tester, surfaceSize: const Size(360, 640));
      await tapNav(tester, 1);
      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      expect(find.text('Tue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('notifications at 393dp', (tester) async {
      await pumpApp(tester, surfaceSize: const Size(393, 852));
      await openNotifications(tester);
      expect(find.text('Mid-term timetable published'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('profile at 360dp, 1.3x text', (tester) async {
      await pumpWave3b(
        tester,
        surfaceSize: const Size(360, 640),
        textScaleFactor: 1.3,
      );
      await tapNav(tester, 4);
      expect(find.text('Fee balance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AI assistant at 375dp', (tester) async {
      await pumpApp(tester, surfaceSize: const Size(375, 667));
      await tapNav(tester, 3);
      expect(find.text('AI Study Assistant'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
