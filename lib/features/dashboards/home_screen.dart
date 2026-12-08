import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/user_role.dart';
import '../../core/providers/role_provider.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/states.dart';
import 'admin_dashboard.dart';
import 'faculty_dashboard.dart';
import 'parent_dashboard.dart';
import 'student_dashboard.dart';

/// Home tab: picks the dashboard for the current role. Shows a brief
/// skeleton while the (demo) dashboard "loads" so the loading state is
/// exercised on every visit.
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
      child: _loading
          ? const LoadingSkeleton(itemCount: 4)
          : _dashboardFor(role),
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
        return const AdminDashboard(
          variant: AdminDashboardVariant.institutionAdmin,
        );
      case UserRole.principal:
        return const AdminDashboard(variant: AdminDashboardVariant.principal);
      case UserRole.hod:
        return const AdminDashboard(variant: AdminDashboardVariant.hod);
      case UserRole.superAdmin:
        return const AdminDashboard(variant: AdminDashboardVariant.superAdmin);
    }
  }
}
