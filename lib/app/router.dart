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
import '../features/notifications/notification_detail_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/role_picker_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/settings_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/search/search_screen.dart';
import '../features/tasks/tasks_screen.dart';
import '../shared/widgets/demo_banner.dart';
import '../shared/widgets/surface/surface.dart';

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
        path: '/notification/:index',
        builder: (context, state) {
          final index = int.tryParse(state.pathParameters['index'] ?? '');
          if (index == null) return const NotificationsScreen();
          return NotificationDetailScreen(index: index);
        },
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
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
    // Surface shell (Phase 1.8): a plain scaffold on the theme
    // background; the navigation bar is an opaque floating surface
    // strip. Navigation, routing and business logic are unchanged —
    // only the surfaces changed.
    //
    // extendBody stays FALSE: with it true, the body (and nested
    // screens' FABs / bottom input rows) extends under the nav bar and
    // the bar covers their taps.
    //
    // Wave 3a — system areas: the shell has no AppBar, so nothing
    // insets the body for the status bar; without the SafeArea below,
    // the dashboard header renders underneath it on a real device.
    // Top only: the bottom is the navigation bar's job — the
    // framework NavigationBar applies its own bottom SafeArea, so the
    // bar clears the gesture navigation area without the body needing
    // bottom padding. Left/right insets stay with the content (the
    // dashboards' 16dp gutters), not the shell.
    return SurfaceScaffold(
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            if (offline) const OfflineBanner(),
            Expanded(child: navigationShell),
          ],
        ),
      ),
      bottomNavigationBar: SurfaceNavigationBar(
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
