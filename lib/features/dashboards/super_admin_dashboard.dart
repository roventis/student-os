import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/page_header.dart';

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
          PageHeader(
            eyebrow: 'Super Admin',
            title: 'Good morning, Super Admin',
            subtitle: 'Platform overview · All institutions',
            trailing: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              onPressed: () => context.push('/notifications'),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          const DemoBanner(),
          const SizedBox(height: AppTokens.space16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Institutions',
                  value: '1',
                  icon: Icons.domain_outlined,
                  subtext: 'Demo institution onboarded',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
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
                child: StatCard(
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
                child: StatCard(
                  label: 'Faculty',
                  value: '${DemoData.totalFaculty}',
                  icon: Icons.badge_outlined,
                  subtext: 'Across 6 departments',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SectionHeader(title: 'Platform health'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    StatusBadge(tone: BadgeTone.info, label: 'Not connected'),
                    SizedBox(width: AppTokens.space8),
                    StatusBadge(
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
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Institution onboarding'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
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
          const SectionHeader(title: 'User management'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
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
          const SizedBox(height: AppTokens.space12),
          SectionHeader(
            title: 'System announcements',
            actionLabel: 'All',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AnnouncementCard(
                title: announcement.title,
                body: announcement.body,
                date: announcement.date,
                category: announcement.tag,
                onTap: () => context.push('/notifications'),
              ),
            ),
        ],
      ),
    );
  }
}
