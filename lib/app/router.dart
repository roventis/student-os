import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/onboarding_provider.dart';
import '../core/providers/role_provider.dart';
import '../core/providers/router_refresh.dart';
import '../core/providers/tasks_provider.dart';
import '../features/ai_assistant/ai_screen.dart';
import '../features/attendance/attendance_marking_screen.dart';
import '../features/dashboards/home_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/role_picker_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/settings_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/tasks/tasks_screen.dart';
import '../shared/widgets/demo_banner.dart';
import '../shared/widgets/glass/glass.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(routerRefreshProvider);
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final seen = ref.read(onboardingProvider);
      final role = ref.read(roleProvider);
      final at = state.matchedLocation;
      if (!seen && at != '/onboarding') return '/onboarding';
      if (seen && role == null && at != '/role-picker') return '/role-picker';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/role-picker',
        builder: (context, state) => const RolePickerScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (context, state) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tasks',
                builder: (context, state) => const TasksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ai',
                builder: (context, state) => const AiAssistantScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/attendance-mark',
        builder: (context, state) => const AttendanceMarkingScreen(),
      ),
    ],
  );
});

class _AppShell extends ConsumerWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _labels = ['Home', 'Schedule', 'Tasks', 'AI Tutor', 'Profile'];
  static const _icons = [
    Icons.home_outlined,
    Icons.calendar_today_outlined,
    Icons.check_circle_outlined,
    Icons.auto_awesome_outlined,
    Icons.person_outlined,
  ];
  static const _selectedIcons = [
    Icons.home,
    Icons.calendar_today,
    Icons.check_circle,
    Icons.auto_awesome,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(offlineProvider);
    // Glass shell (Phase 1.6): the gradient + orbs background is painted
    // once by GlassScaffold; the navigation bar is a floating glass
    // strip the route shows through frosted. Navigation, routing and
    // business logic are unchanged — only the surfaces changed.
    //
    // extendBody stays FALSE: with it true, the body (and nested
    // screens' FABs / bottom input rows) extends under the nav bar and
    // the bar's blur layer intercepts their taps. The bar still reads
    // as glass — it blurs the gradient behind it.
    return GlassScaffold(
      body: Column(
        children: [
          if (offline) const OfflineBanner(),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: GlassNavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(index),
        destinations: List.generate(
          _labels.length,
          (index) => NavigationDestination(
            icon: Icon(_icons[index]),
            selectedIcon: Icon(_selectedIcons[index]),
            label: _labels[index],
          ),
        ),
      ),
    );
  }
}
