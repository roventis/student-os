import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_os/app/app.dart';
import 'package:student_os/core/models/user_role.dart';
import 'package:student_os/core/providers/onboarding_provider.dart';
import 'package:student_os/core/providers/role_provider.dart';
import 'package:student_os/core/providers/tasks_provider.dart';
import 'package:student_os/core/providers/theme_provider.dart';
import 'package:student_os/core/theme/app_theme.dart';
import 'package:student_os/shared/widgets/glass/glass.dart';

import 'test_helpers.dart';

/// Phase 1.6 widget tests: the glassmorphic redesign — all three glass
/// variants in both modes, the BackdropFilter performance contract at app
/// level, every role dashboard in dark + reduced mode, the full onboarding
/// flow, schedule switching, the tasks All-done regression, attendance,
/// settings (theme + glass + offline), text scaling, small screens,
/// dialogs/sheets, semantics and loading/empty/error states.
///
/// Phase 1.5's tests still cover their own ground (themes, nav, tasks
/// add/toggle/delete, filter sheet, attendance mark-all, settings
/// persistence, responsive sizes); this file adds the glass-specific
/// regression coverage and does not re-assert what 1.5 already proves,
/// except where the glass shell changes the behaviour under test.
///
/// Overflow is asserted implicitly: the framework fails a test on any
/// RenderFlex overflow, so a test that renders without exception proves
/// the layout fits. Every string asserted here was read from the screen
/// it belongs to (no invented copy).

class _SeenOnboarding extends OnboardingNotifier {
  @override
  bool build() => true;
}

class _UnseenOnboarding extends OnboardingNotifier {
  @override
  bool build() => false;
}

class _FixedRole extends RoleNotifier {
  _FixedRole(this.role);
  final UserRole? role;
  @override
  UserRole? build() => role;
}

class _OfflineOn extends OfflineNotifier {
  @override
  bool build() => true;
}

class _FixedTheme extends ThemeNotifier {
  _FixedTheme(this.mode);
  final AppThemeMode mode;
  @override
  AppThemeMode build() => mode;
}

class _LiveTheme extends ThemeNotifier {
  // No build() override: reads the stored mode from PrefsService, like the
  // real provider.
}

class _OfflineOff extends OfflineNotifier {
  @override
  bool build() => false;
}

class _FixedGlassMode extends GlassNotifier {
  _FixedGlassMode(this.mode);
  final GlassMode mode;
  @override
  GlassMode build() => mode;
}

class _LiveGlassMode extends GlassNotifier {
  // No build() override: reads the stored mode from PrefsService, like the
  // real provider.
}

bool _deviceFontLoaded = false;

/// Loads the Roboto fixtures (Regular/Medium/Bold) once per test process.
/// Same fixtures and rationale as test/phase15_helpers.dart — duplicated
/// here so phase16 tests stay self-contained and phase15 files untouched.
Future<void> _loadDeviceFont() async {
  if (_deviceFontLoaded) return;
  final loader = FontLoader('Roboto');
  for (final name in ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold']) {
    final file = File('test/fixtures/$name.ttf');
    if (!file.existsSync()) {
      throw StateError('Missing test font fixture: ${file.path}');
    }
    loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
  }
  await loader.load();
  _deviceFontLoaded = true;
}

void main() {
  // -- pump helpers -------------------------------------------------------

  /// Phase 1.6 variant of pumpApp15: same onboarding/role/theme/offline
  /// overrides, plus a glass-mode override. [glassMode] forces the glass
  /// mode; pass null to use the real [glassModeProvider] (reads
  /// SharedPreferences via PrefsService).
  Future<void> pumpApp16(
    WidgetTester tester, {
    bool onboardingSeen = true,
    UserRole? role = UserRole.student,
    bool offline = false,
    AppThemeMode? themeMode = AppThemeMode.system,
    GlassMode? glassMode = GlassMode.full,
    Size? logicalSize,
    double devicePixelRatio = 1.0,
    double? textScaleFactor,
    bool deviceFont = false,
    bool advancePastLoaders = true,
  }) async {
    if (logicalSize != null) {
      tester.view.physicalSize = Size(
        logicalSize.width * devicePixelRatio,
        logicalSize.height * devicePixelRatio,
      );
      tester.view.devicePixelRatio = devicePixelRatio;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
    // All five overrides are always present (even when a value is the
    // default): Riverpod forbids changing the override count when the
    // same ProviderScope element is updated by a second pumpWidget in
    // one test.
    Widget app = ProviderScope(
      overrides: [
        onboardingProvider.overrideWith(
          () => onboardingSeen ? _SeenOnboarding() : _UnseenOnboarding(),
        ),
        roleProvider.overrideWith(() => _FixedRole(role)),
        themeProvider.overrideWith(
          () => themeMode == null ? _LiveTheme() : _FixedTheme(themeMode),
        ),
        offlineProvider.overrideWith(
          () => offline ? _OfflineOn() : _OfflineOff(),
        ),
        glassModeProvider.overrideWith(
          () =>
              glassMode == null ? _LiveGlassMode() : _FixedGlassMode(glassMode),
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
    if (deviceFont) {
      await _loadDeviceFont();
      app = DefaultTextStyle(
        style: const TextStyle(fontFamily: 'Roboto'),
        child: app,
      );
    }
    await tester.pumpWidget(app);
    if (advancePastLoaders) {
      // Advance past the home skeleton timer (600ms) and any delayed loads.
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
    }
  }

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

  group('phase 1.6 glass variants', () {
    for (final variant in GlassVariant.values) {
      testWidgets(
        '${variant.name} renders exactly one BackdropFilter in full mode',
        (tester) async {
          await pumpGlass(
            tester,
            GlassSurface(variant: variant, child: const Text('surface')),
            mode: GlassMode.full,
          );
          expect(find.text('surface'), findsOneWidget);
          expect(find.byType(BackdropFilter), findsOneWidget);
          // The blur is clipped to the surface and isolated from repaints.
          expect(find.byType(ClipRRect), findsWidgets);
          expect(find.byType(RepaintBoundary), findsWidgets);
        },
      );

      testWidgets(
        '${variant.name} renders zero BackdropFilter in reduced mode',
        (tester) async {
          await pumpGlass(
            tester,
            GlassSurface(variant: variant, child: const Text('surface')),
            mode: GlassMode.reduced,
          );
          expect(find.text('surface'), findsOneWidget);
          expect(find.byType(BackdropFilter), findsNothing);
        },
      );

      testWidgets('GlassCard honours the ${variant.name} variant', (
        tester,
      ) async {
        await pumpGlass(
          tester,
          GlassCard(variant: variant, child: const Text('card content')),
          mode: GlassMode.full,
        );
        expect(find.text('card content'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsOneWidget);
      });
    }

    testWidgets('GlassMaterial resolves full vs reduced recipes', (
      tester,
    ) async {
      GlassMaterial? full;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: GlassModeScope(
            mode: GlassMode.full,
            child: Builder(
              builder: (context) {
                full = GlassMaterial.of(context, GlassVariant.primary);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(full, isNotNull);
      expect(full!.isReduced, isFalse);
      expect(full!.blurSigma, greaterThan(0));
      expect(full!.fill.a, lessThan(1.0)); // translucent by design

      GlassMaterial? reduced;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: GlassModeScope(
            mode: GlassMode.reduced,
            child: Builder(
              builder: (context) {
                reduced = GlassMaterial.of(context, GlassVariant.primary);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(reduced, isNotNull);
      expect(reduced!.isReduced, isTrue);
      expect(reduced!.blurSigma, 0);
      expect(reduced!.fill.a, 1.0); // opaque fallback
      expect(
        reduced!.fill,
        GlassTokens.fallbackFill(GlassVariant.primary, Brightness.light),
      );
    });

    testWidgets('GlassMaterial fills differ between light and dark', (
      tester,
    ) async {
      Color? lightFill;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              lightFill = GlassMaterial.of(context, GlassVariant.primary).fill;
              return const SizedBox();
            },
          ),
        ),
      );
      // AnimatedTheme lerps the theme change: settle so the resolved fill
      // is the final one, not the t=0 side of the animation.
      await tester.pumpAndSettle();
      Color? darkFill;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) {
              darkFill = GlassMaterial.of(context, GlassVariant.primary).fill;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(lightFill, isNotNull);
      expect(darkFill, isNotNull);
      expect(lightFill, isNot(darkFill));
    });

    testWidgets('GlassScaffold alone paints no blur', (tester) async {
      await pumpGlass(
        tester,
        const GlassScaffold(body: Text('plain body')),
        mode: GlassMode.full,
      );
      expect(find.text('plain body'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('phase 1.6 glass in the app', () {
    testWidgets('student dashboard renders frosted surfaces in full mode', (
      tester,
    ) async {
      await pumpApp16(tester);
      expect(find.text("Today's classes"), findsOneWidget);
      // The glass shell + dashboard cards each contribute one scoped blur.
      expect(find.byType(BackdropFilter), findsWidgets);
    });

    testWidgets(
      'reduced mode renders zero blur but keeps every dashboard section',
      (tester) async {
        await pumpApp16(tester, glassMode: GlassMode.reduced);
        expect(find.byType(BackdropFilter), findsNothing);
        expect(find.text("Today's classes"), findsOneWidget);
        expect(find.text('AI Study Assistant'), findsOneWidget);
        expect(find.text('Announcements'), findsOneWidget);
        expect(find.text('Upcoming assignments'), findsOneWidget);
      },
    );

    // One testWidgets per role: a second pumpWidget in the same test does
    // NOT swap a ProviderScope override (the first override instance
    // persists), so each role needs its own pump.
    const reducedSections = <UserRole, String>{
      UserRole.student: "Today's classes",
      UserRole.faculty: "Today's teaching schedule",
      UserRole.institutionAdmin: 'Institution overview',
      UserRole.principal: 'Pending institutional actions',
      UserRole.hod: 'Faculty assignments',
      UserRole.superAdmin: 'Platform health',
      UserRole.parent: 'Recent marks',
    };
    for (final entry in reducedSections.entries) {
      testWidgets(
        '${entry.key.displayName} dashboard renders in reduced mode',
        (tester) async {
          await pumpApp16(
            tester,
            role: entry.key,
            glassMode: GlassMode.reduced,
          );
          expect(find.text(entry.value), findsOneWidget);
          expect(find.byType(BackdropFilter), findsNothing);
        },
      );
    }

    // One testWidgets per role (same re-pump rule as above).
    const darkSections = <UserRole, String>{
      UserRole.institutionAdmin: 'Institution overview',
      UserRole.principal: 'Pending institutional actions',
      UserRole.hod: 'Faculty assignments',
      UserRole.superAdmin: 'Platform health',
      UserRole.parent: 'Recent marks',
    };
    for (final entry in darkSections.entries) {
      testWidgets('${entry.key.displayName} dashboard renders in dark theme', (
        tester,
      ) async {
        await pumpApp16(tester, role: entry.key, themeMode: AppThemeMode.dark);
        final context = tester.element(find.text(entry.value));
        expect(Theme.of(context).brightness, Brightness.dark);
      });
    }

    testWidgets('system theme mode renders in the test environment', (
      tester,
    ) async {
      await pumpApp16(tester, themeMode: AppThemeMode.system);
      final context = tester.element(find.text("Today's classes"));
      // The test binding reports a light platform brightness.
      expect(Theme.of(context).brightness, Brightness.light);
    });

    testWidgets('switching glass mode in Settings changes the render', (
      tester,
    ) async {
      await pumpApp16(tester, glassMode: GlassMode.full);
      await tapNav(tester, 4);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsWidgets);

      await tester.tap(find.text('Reduced blur'));
      await tester.pumpAndSettle();
      expect(find.text('Glass set to Reduced blur'), findsOneWidget);
      // The settings screen itself is glass: no blur anywhere now.
      expect(find.byType(BackdropFilter), findsNothing);

      await tester.tap(find.text('Full glass'));
      await tester.pumpAndSettle();
      expect(find.text('Glass set to Full glass'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsWidgets);
    });

    testWidgets(
      'institution admin dashboard renders at 360x800 without overflow',
      (tester) async {
        // Regression: in Phase 1.5 this screen was skipped — its two
        // quick-action buttons overflowed by 85px/20px in the engine test
        // font. The 1.6 redesign rebuilt the dashboard on glass panels
        // and the overflow is gone; this test pins the fix.
        await pumpApp16(
          tester,
          role: UserRole.institutionAdmin,
          logicalSize: const Size(360, 800),
          devicePixelRatio: 3.0,
          deviceFont: true,
        );
        expect(find.text('Institution overview'), findsOneWidget);
      },
    );
  });

  group('phase 1.6 navigation', () {
    testWidgets('bottom nav reaches all five tabs through the glass shell', (
      tester,
    ) async {
      await pumpApp16(tester);
      expect(find.byType(GlassNavigationBar), findsOneWidget);
      expect(find.text("Today's classes"), findsOneWidget);

      await tapNav(tester, 1);
      expect(find.text('Daily'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);

      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);

      await tapNav(tester, 3);
      expect(find.text('AI Study Assistant'), findsOneWidget);

      await tapNav(tester, 4);
      expect(find.text('Switch role'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await tapNav(tester, 0);
      expect(find.text("Today's classes"), findsOneWidget);
    });
  });

  group('phase 1.6 onboarding', () {
    testWidgets('full flow: pages, Get started, role pick, dashboard', (
      tester,
    ) async {
      await pumpApp16(tester, onboardingSeen: false, role: null);
      expect(find.text('Step 1 of 3'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 3'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 3'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(find.text('Who are you?'), findsOneWidget);

      // The role list is scrollable and Student sits below the fold at the
      // default test surface — scroll it into view first, or the tap
      // silently misses its hit test.
      await tester.ensureVisible(find.text('Student'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Student'));
      // Navigation mounts a fresh HomeScreen with its own 600ms skeleton
      // timer. The pick is async, so flush the navigation with a bare pump
      // first — a single long pump advances the clock before the
      // navigation's microtasks run, leaving the timer pending afterwards
      // (pumpAndSettle alone never fires it). Then advance past the timer.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();
      expect(find.text("Today's classes"), findsOneWidget);
    });

    testWidgets('Skip on page 1 goes straight to the role picker', (
      tester,
    ) async {
      await pumpApp16(tester, onboardingSeen: false, role: null);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Who are you?'), findsOneWidget);
      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Faculty'), findsOneWidget);
      expect(find.text('Parent'), findsOneWidget);
    });
  });

  group('phase 1.6 schedule', () {
    testWidgets('daily is the default; weekly switch works both ways', (
      tester,
    ) async {
      await pumpApp16(tester);
      await tapNav(tester, 1);
      // The daily view always shows the fixed demo timetable
      // (DemoData.todaysClasses is a const list), so 'Today' renders on
      // any day; the 'No classes today' empty state cannot occur with
      // the current demo data.
      expect(find.text('Today'), findsOneWidget);

      await tester.tap(find.text('Weekly'));
      await tester.pumpAndSettle();
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Tue'), findsOneWidget);

      await tester.tap(find.text('Daily'));
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsOneWidget);
    });
  });

  group('phase 1.6 tasks', () {
    Future<void> tapTaskCheckbox(WidgetTester tester, String title) async {
      final cardFinder = find.ancestor(
        of: find.text(title),
        matching: find.byType(GlassPanel),
      );
      await tester.tap(
        find.descendant(of: cardFinder, matching: find.byType(Checkbox)),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapTaskDelete(WidgetTester tester, String title) async {
      final cardFinder = find.ancestor(
        of: find.text(title),
        matching: find.byType(GlassPanel),
      );
      await tester.tap(
        find.descendant(
          of: cardFinder,
          matching: find.byTooltip('Delete task'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'REGRESSION (all-done): completed tasks stay visible, toggleable '
      'and deletable when every task is done',
      (tester) async {
        await pumpApp16(tester);
        await tapNav(tester, 2);

        // Two pending seeds; one done seed. Complete both pending tasks.
        await tapTaskCheckbox(tester, 'Revise binary trees');
        await tapTaskCheckbox(tester, 'Finish DBMS ER diagram');

        // The celebration is a header above the list — not a replacement.
        expect(find.text('All done!'), findsOneWidget);
        expect(find.text('0 pending · 3 done'), findsOneWidget);
        expect(find.text('Revise binary trees'), findsOneWidget);
        expect(find.text('Finish DBMS ER diagram'), findsOneWidget);
        expect(find.text('Read OS chapter 4'), findsOneWidget);

        // A completed task toggles back to pending; the banner goes away.
        await tapTaskCheckbox(tester, 'Read OS chapter 4');
        expect(find.text('All done!'), findsNothing);
        expect(find.text('1 pending · 2 done'), findsOneWidget);

        // Complete it again, then delete it while all-done: the dialog
        // still appears and the remaining done tasks stay visible.
        await tapTaskCheckbox(tester, 'Read OS chapter 4');
        expect(find.text('All done!'), findsOneWidget);
        await tapTaskDelete(tester, 'Read OS chapter 4');
        expect(find.text('Delete task?'), findsOneWidget);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.text('Read OS chapter 4'), findsNothing);
        expect(find.text('All done!'), findsOneWidget);
        expect(find.text('0 pending · 2 done'), findsOneWidget);
        expect(find.text('Revise binary trees'), findsOneWidget);
        expect(find.text('Finish DBMS ER diagram'), findsOneWidget);
      },
    );

    testWidgets('add-task dialog rejects an empty name', (tester) async {
      await pumpApp16(tester);
      await tapNav(tester, 2);
      await tester.tap(find.byTooltip('Add task'));
      await tester.pumpAndSettle();
      expect(find.text('Add a task'), findsOneWidget);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a task name'), findsOneWidget);
      // The dialog stays open; the empty task was not added.
      expect(find.text('Add a task'), findsOneWidget);
      expect(find.text('2 pending · 1 done'), findsOneWidget);
    });

    testWidgets('priority filter shows only High tasks', (tester) async {
      await pumpApp16(tester);
      await tapNav(tester, 2);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      // 'High' also labels the t1 priority badge in the list behind the
      // sheet — the sheet's radio is the last match in tree order.
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Filter • active'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsOneWidget);
      expect(find.text('Finish DBMS ER diagram'), findsNothing);
      expect(find.text('Read OS chapter 4'), findsNothing);
    });

    testWidgets('filter sheet Reset clears an active filter', (tester) async {
      await pumpApp16(tester);
      await tapNav(tester, 2);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Filter • active'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsNothing);

      await tester.tap(find.text('Filter • active'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Filter'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsOneWidget);
      expect(find.text('Finish DBMS ER diagram'), findsOneWidget);
      expect(find.text('Read OS chapter 4'), findsOneWidget);
    });

    testWidgets('swipe-to-delete opens the confirmation dialog', (
      tester,
    ) async {
      await pumpApp16(tester);
      await tapNav(tester, 2);
      await tester.drag(
        find.text('Revise binary trees'),
        const Offset(-400, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Delete task?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Revise binary trees'), findsOneWidget);
    });
  });

  group('phase 1.6 attendance', () {
    Future<void> openFirstClass(WidgetTester tester) async {
      await pumpApp16(tester, role: UserRole.faculty);
      await tester.ensureVisible(find.text('Mark').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark').first);
      await tester.pumpAndSettle();
      expect(find.text('Mark attendance'), findsOneWidget);
      await tester.tap(find.textContaining('Data Structures').first);
      await tester.pumpAndSettle();
      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('6 present'), findsOneWidget);
    }

    testWidgets('partial save confirms the marked count', (tester) async {
      await openFirstClass(tester);
      await tester.ensureVisible(find.text('Absent').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Absent').first);
      await tester.pumpAndSettle();
      expect(find.text('5 present'), findsOneWidget);
      await tester.tap(find.text('Save attendance'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Attendance saved locally'), findsOneWidget);
      expect(find.textContaining('5/6 present'), findsOneWidget);
    });

    testWidgets('toggling the same student twice restores the count', (
      tester,
    ) async {
      await openFirstClass(tester);
      await tester.ensureVisible(find.text('Absent').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Absent').first);
      await tester.pumpAndSettle();
      expect(find.text('5 present'), findsOneWidget);
      await tester.tap(find.text('Present').first);
      await tester.pumpAndSettle();
      expect(find.text('6 present'), findsOneWidget);
    });
  });

  group('phase 1.6 settings', () {
    Future<void> openSettings(WidgetTester tester) async {
      await tapNav(tester, 4);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
    }

    testWidgets('theme, glass and offline controls all render', (tester) async {
      await pumpApp16(tester);
      await openSettings(tester);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Glass effect'), findsOneWidget);
      expect(find.text('Full glass'), findsOneWidget);
      expect(find.text('Reduced blur'), findsOneWidget);
      expect(find.text('Frosted panels with blur'), findsOneWidget);
      expect(find.text('Same layout, flat panels, no blur'), findsOneWidget);
      expect(find.text('Connectivity'), findsOneWidget);
      expect(find.text('Simulate offline (demo)'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
      expect(find.text('0.1.0+1 (Phase 1)'), findsOneWidget);
    });

    testWidgets('switching theme to Light renders light immediately', (
      tester,
    ) async {
      await pumpApp16(tester);
      await openSettings(tester);
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(find.text('Theme set to Light'), findsOneWidget);
      final context = tester.element(find.text('Settings'));
      expect(Theme.of(context).brightness, Brightness.light);
    });

    testWidgets('offline toggle shows and hides the banner', (tester) async {
      await pumpApp16(tester);
      await openSettings(tester);
      // The toggle sits below the fold on the 800x600 default test
      // surface — scroll it into view first, or the tap misses.
      await tester.ensureVisible(find.text('Simulate offline (demo)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simulate offline (demo)'));
      await tester.pumpAndSettle();
      expect(find.text('Offline simulation on'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.text(
          'You are offline (demo simulation). Changes will sync later.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Simulate offline (demo)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simulate offline (demo)'));
      await tester.pumpAndSettle();
      expect(find.text('Offline simulation off'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.text(
          'You are offline (demo simulation). Changes will sync later.',
        ),
        findsNothing,
      );
    });
  });

  group('phase 1.6 text scaling', () {
    testWidgets('faculty dashboard renders at 1.3x text scale', (tester) async {
      await pumpApp16(
        tester,
        role: UserRole.faculty,
        textScaleFactor: 1.3,
        deviceFont: true,
      );
      expect(find.text('Pending evaluations'), findsOneWidget);
      expect(find.text('Class performance'), findsOneWidget);
    });

    testWidgets('tasks screen renders at 1.3x text scale', (tester) async {
      await pumpApp16(tester, textScaleFactor: 1.3, deviceFont: true);
      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);
      expect(find.text('Read OS chapter 4'), findsOneWidget);
    });

    testWidgets('settings screen renders at 1.3x text scale', (tester) async {
      await pumpApp16(tester, textScaleFactor: 1.3, deviceFont: true);
      await tapNav(tester, 4);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Glass effect'), findsOneWidget);
      expect(find.text('Full glass'), findsOneWidget);
    });
  });

  group('phase 1.6 responsive layouts', () {
    testWidgets('tasks screen renders at 320x568', (tester) async {
      await pumpApp16(
        tester,
        logicalSize: const Size(320, 568),
        deviceFont: true,
      );
      await tapNav(tester, 2);
      expect(find.text('Revise binary trees'), findsOneWidget);
    });

    testWidgets('schedule screen renders at 320x568', (tester) async {
      await pumpApp16(
        tester,
        logicalSize: const Size(320, 568),
        deviceFont: true,
      );
      await tapNav(tester, 1);
      expect(find.text('Daily'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);
    });

    testWidgets('settings screen renders at 360x640', (tester) async {
      await pumpApp16(
        tester,
        logicalSize: const Size(360, 640),
        deviceFont: true,
      );
      await tapNav(tester, 4);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Glass effect'), findsOneWidget);
    });

    testWidgets('parent dashboard renders at 480x800', (tester) async {
      await pumpApp16(
        tester,
        role: UserRole.parent,
        logicalSize: const Size(480, 800),
        deviceFont: true,
      );
      expect(find.text('Recent marks'), findsOneWidget);
    });
  });

  group('phase 1.6 dialogs and sheets', () {
    testWidgets('add-task dialog Cancel closes without adding', (tester) async {
      await pumpApp16(tester);
      await tapNav(tester, 2);
      await tester.tap(find.byTooltip('Add task'));
      await tester.pumpAndSettle();
      expect(find.text('Add a task'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Add a task'), findsNothing);
      expect(find.text('2 pending · 1 done'), findsOneWidget);
    });

    testWidgets('filter sheet Apply with no changes leaves filter inactive', (
      tester,
    ) async {
      await pumpApp16(tester);
      await tapNav(tester, 2);
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();
      expect(find.text('Filter tasks'), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Filter tasks'), findsNothing);
      expect(find.text('Filter'), findsOneWidget);
      expect(find.text('Revise binary trees'), findsOneWidget);
    });
  });

  group('phase 1.6 accessibility semantics', () {
    testWidgets('tasks FAB and delete buttons expose tooltips', (tester) async {
      await pumpApp16(tester);
      await tapNav(tester, 2);
      expect(find.byTooltip('Add task'), findsOneWidget);
      expect(find.byTooltip('Delete task'), findsWidgets);
      // GlassFloatingActionButton exposes its tooltip as the Semantics
      // *label* on the inner GlassSurface node (via semanticLabel), not
      // on the Tooltip element's node — assert the label exists, which
      // is what a screen reader announces.
      expect(find.bySemanticsLabel('Add task'), findsOneWidget);
      expect(
        tester.getSemantics(find.byTooltip('Delete task').first).tooltip,
        'Delete task',
      );
    });

    testWidgets('dashboard section headers are semantics headers', (
      tester,
    ) async {
      await pumpApp16(tester);
      final semantics = tester.getSemantics(find.text("Today's classes"));
      expect(semantics.flagsCollection.isHeader, isTrue);
      final announcements = tester.getSemantics(find.text('Announcements'));
      expect(announcements.flagsCollection.isHeader, isTrue);
    });

    testWidgets('role picker cards expose semantic labels', (tester) async {
      await pumpApp16(tester, role: null);
      expect(find.text('Who are you?'), findsOneWidget);
      final semantics = tester.getSemantics(find.text('Student'));
      expect(semantics.label, contains('Student'));
    });
  });

  group('phase 1.6 loading, empty and error states', () {
    testWidgets('AI assistant shows its demo greeting and input', (
      tester,
    ) async {
      await pumpApp16(tester);
      await tapNav(tester, 3);
      expect(
        find.textContaining("Hi, I'm your study assistant (demo)"),
        findsOneWidget,
      );
      expect(find.text('Ask a study question…'), findsOneWidget);
    });

    testWidgets('offline pump shows the offline banner on Home', (
      tester,
    ) async {
      await pumpApp16(tester, offline: true);
      expect(
        find.text(
          'You are offline (demo simulation). Changes will sync later.',
        ),
        findsOneWidget,
      );
      expect(find.text("Today's classes"), findsOneWidget);
    });

    testWidgets('notifications load online and show the list', (tester) async {
      await pumpApp16(tester);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text('Mid-term timetable published'), findsOneWidget);
      expect(find.text('Library hours extended'), findsOneWidget);
    });
  });
}
