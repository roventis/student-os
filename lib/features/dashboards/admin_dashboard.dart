import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';

/// Which leadership role is viewing the institution dashboard. Principal,
/// HOD and Super Admin reuse the admin shell with their own header and a
/// reduced stat set — documented honestly in the Phase 1 report.
enum AdminDashboardVariant { institutionAdmin, principal, hod, superAdmin }

extension on AdminDashboardVariant {
  String get title {
    switch (this) {
      case AdminDashboardVariant.institutionAdmin:
        return 'Institution Admin';
      case AdminDashboardVariant.principal:
        return 'Principal';
      case AdminDashboardVariant.hod:
        return 'Head of Department';
      case AdminDashboardVariant.superAdmin:
        return 'Super Admin';
    }
  }

  String get subtitle {
    switch (this) {
      case AdminDashboardVariant.institutionAdmin:
        return DemoData.institutionName;
      case AdminDashboardVariant.principal:
        return '${DemoData.institutionName} · Academic oversight';
      case AdminDashboardVariant.hod:
        return 'Computer Science Department';
      case AdminDashboardVariant.superAdmin:
        return 'Platform overview · All institutions';
    }
  }
}

/// Institution dashboard: totals, attendance, fee collection, alerts and
/// announcements. Variant changes the header and which stats are emphasised.
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key, required this.variant});

  final AdminDashboardVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inr = NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹');
    final showFees = variant != AdminDashboardVariant.hod;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Good morning, ${variant.title}',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            variant.subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          const DemoBanner(),
          const SizedBox(height: AppTokens.space16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Total students',
                  value: NumberFormat.decimalPattern(
                    'en_IN',
                  ).format(DemoData.totalStudents),
                  icon: Icons.school_outlined,
                  subtext: DemoData.academicYear,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: 'Faculty',
                  value: '${DemoData.totalFaculty}',
                  icon: Icons.group_outlined,
                  subtext: 'Across 6 departments',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Attendance today',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  icon: Icons.how_to_reg_outlined,
                  subtext: 'Institution average',
                  accent: AppTokens.success,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: showFees ? 'Fee collection' : 'Dept. attendance',
                  value: showFees
                      ? '${DemoData.feeCollectedPercent.toStringAsFixed(0)}%'
                      : '92.4%',
                  icon: Icons.payments_outlined,
                  subtext: showFees
                      ? '${inr.format(DemoData.feeCollectedAmount)} of '
                            '${inr.format(DemoData.feeTargetAmount)}'
                      : 'Computer Science today',
                  accent: AppTokens.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SectionHeader(title: 'Academic alerts'),
          const SizedBox(height: AppTokens.space12),
          ...DemoData.academicAlerts.map(
            (alert) => Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_outlined,
                      color: AppTokens.warning,
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(child: Text(alert)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SectionHeader(
            title: 'Announcements',
            actionLabel: 'All',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppTokens.space12),
          ...DemoData.announcements.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
                onTap: () => context.push('/notifications'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      '${a.tag} · ${a.date}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
