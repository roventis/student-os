import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/user_role.dart';
import '../../core/providers/role_provider.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/states.dart';
import 'faculty_dashboard.dart';
import 'hod_dashboard.dart';
import 'institution_admin_dashboard.dart';
import 'parent_dashboard.dart';
import 'principal_dashboard.dart';
import 'student_dashboard.dart';
import 'super_admin_dashboard.dart';

/// Home tab: picks the dashboard for the current role. Shows a brief
/// skeleton while the (demo) dashboard "loads" so the loading state is
/// exercised on every visit; the skeleton cross-fades into content over
/// [AppMotion.screen].
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider);
    return ResponsiveBody(
      child: AnimatedSwitcher(
        duration: AppMotion.screen,
        switchInCurve: AppMotion.emphasizedDecelerate,
        switchOutCurve: AppMotion.emphasizedAccelerate,
        child: _loading
            ? const LoadingSkeleton(key: ValueKey('loading'), itemCount: 4)
            : KeyedSubtree(key: ValueKey(role), child: _dashboardFor(role)),
      ),
    );
  }

  Widget _dashboardFor(UserRole? role) {
    switch (role) {
      case UserRole.student:
      case null:
        return const StudentDashboard();
      case UserRole.faculty:
        return const FacultyDashboard();
      case UserRole.parent:
        return const ParentDashboard();
      case UserRole.institutionAdmin:
        return const InstitutionAdminDashboard();
      case UserRole.principal:
        return const PrincipalDashboard();
      case UserRole.hod:
        return const HodDashboard();
      case UserRole.superAdmin:
        return const SuperAdminDashboard();
    }
  }
}
