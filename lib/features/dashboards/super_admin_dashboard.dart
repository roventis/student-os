import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import 'dashboard_widgets.dart';

/// Super admin dashboard: platform-management concept only. Institution
/// overview, platform-health placeholder, institution onboarding overview,
/// user-management entry point and system announcements.
///
/// This is NOT a working backend dashboard: no live services are connected
/// in Phase 1, so platform health, onboarding and user management are
/// honest placeholders that say what arrives in Phase 2. Every value is
/// demo data from [DemoData], labelled by [DemoBanner] and by "demo"
/// wording on the cards themselves.
class SuperAdminDashboard extends StatelessWidget {
  const SuperAdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalUsers = DemoData.totalStudents + DemoData.totalFaculty;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DashboardHeader(
            eyebrow: 'Super Admin',
            title: 'Good morning, Super Admin',
            contextLine: 'Platform overview · All institutions',
          ),
          const SizedBox(height: AppTokens.headerSpacing),
          const DemoBanner(),
          const SizedBox(height: AppTokens.headerSpacing),
          Row(
            children: [
              Expanded(
                child: SurfaceMetricCard(
                  label: 'Institutions',
                  value: '1',
                  icon: Icons.domain_outlined,
                  subtext: 'Demo institution onboarded',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SurfaceMetricCard(
                  label: 'Total users',
                  value: NumberFormat.decimalPattern(
                    'en_IN',
                  ).format(totalUsers),
                  icon: Icons.group_outlined,
                  subtext: 'Demo institution users',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              Expanded(
                child: SurfaceMetricCard(
                  label: 'Total students',
                  value: NumberFormat.decimalPattern(
                    'en_IN',
                  ).format(DemoData.totalStudents),
                  icon: Icons.school_outlined,
                  subtext: DemoData.institutionName,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SurfaceMetricCard(
                  label: 'Faculty',
                  value: '${DemoData.totalFaculty}',
                  icon: Icons.badge_outlined,
                  subtext: 'Across 6 departments',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SurfaceSectionHeader(title: 'Platform health'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Phase 1.8 wave 3a: Wrap, not Row — the two badges
                // overflow by 5.5px at 320dp in Roboto as a Row (the
                // regression test pins this); they wrap to a second
                // line instead of clipping.
                const Wrap(
                  spacing: AppTokens.space8,
                  runSpacing: AppTokens.space8,
                  children: [
                    SurfaceStatusBadge(
                      tone: BadgeTone.info,
                      label: 'Not connected',
                    ),
                    SurfaceStatusBadge(
                      tone: BadgeTone.neutral,
                      label: 'Demo placeholder',
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                Text(
                  'Platform health monitoring arrives with the Phase 2 '
                  'backend. No live services are connected in Phase 1 — '
                  'there is no uptime, latency or error rate to report '
                  'yet.',
                  style: AppTypography.body.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Institution onboarding'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '1 institution onboarded (demo)',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    Text(
                      DemoData.institutionName,
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'Self-service institution onboarding arrives in '
                  'Phase 2. New institutions cannot be added from this '
                  'demo build.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SurfaceChartContainer(
            title: 'Demo users by role',
            subtitle: 'Users (count) · demo institution',
            child: SurfaceBarChart(
              maxValue: DemoData.totalStudents.toDouble(),
              semanticSummary:
                  'Demo users by role: ${DemoData.totalStudents} students, '
                  '${DemoData.totalFaculty} faculty.',
              bars: [
                SurfaceBarData(
                  label: 'Students',
                  value: DemoData.totalStudents.toDouble(),
                  displayValue: NumberFormat.decimalPattern(
                    'en_IN',
                  ).format(DemoData.totalStudents),
                ),
                SurfaceBarData(
                  label: 'Faculty',
                  value: DemoData.totalFaculty.toDouble(),
                  displayValue: '${DemoData.totalFaculty}',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'User management'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${NumberFormat.decimalPattern('en_IN').format(totalUsers)} demo users',
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  '${NumberFormat.decimalPattern('en_IN').format(DemoData.totalStudents)} students · '
                  '${DemoData.totalFaculty} faculty · '
                  'Roventis Institute of Technology',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'The user management console arrives in Phase 2. '
                  'No user accounts can be created, edited or removed '
                  'from this demo build.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Platform configuration'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SurfaceStatusBadge(
                  tone: BadgeTone.info,
                  label: 'Backend not connected yet',
                ),
                const SizedBox(height: AppTokens.space12),
                Text(
                  'Platform configuration (roles, permissions, feature '
                  'flags) arrives with the Phase 2 backend. Nothing here '
                  'changes a live system — there is none connected in '
                  'Phase 1.',
                  style: AppTypography.body.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.sectionSpacing),
          SurfaceSectionHeader(
            title: 'System announcements',
            actionLabel: 'All',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfaceAnnouncementRow(
                title: announcement.title,
                body: announcement.body,
                date: announcement.date,
                category: announcement.tag,
                onTap: () => context.push('/notifications'),
              ),
            ),
          // Phase 1.8 wave 3a — admin options (brief §6): platform
          // settings and system announcements, the only admin actions
          // that exist in this demo build. Nothing here touches
          // institution data — the super admin never sees a private
          // institution record (see the class doc).
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Quick actions'),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              SurfaceQuickActionTile(
                icon: Icons.settings_outlined,
                label: 'Settings',
                onTap: () => context.push('/settings'),
              ),
              const SizedBox(width: AppTokens.space12),
              SurfaceQuickActionTile(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                onTap: () => context.push('/notifications'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
