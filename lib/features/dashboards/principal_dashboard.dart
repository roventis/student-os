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
import '../../shared/widgets/states.dart';

/// Principal dashboard: leadership overview — institution-wide academic
/// summary, attendance overview, faculty activity, performance snapshot,
/// department comparison and pending institutional actions.
///
/// This is a distinct screen, not the admin shell: it leads with oversight
/// (what needs a decision) rather than operations. All values come from
/// [DemoData] and are labelled demo by [DemoBanner]. Trend charts and
/// per-department comparisons do not exist in demo data, so those sections
/// say so honestly instead of inventing numbers.
class PrincipalDashboard extends StatelessWidget {
  const PrincipalDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inr = NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            eyebrow: 'Principal',
            title: 'Good morning, Principal',
            subtitle: '${DemoData.institutionName} · Academic oversight',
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
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: 'Fee collection',
                  value: '${DemoData.feeCollectedPercent.toStringAsFixed(0)}%',
                  icon: Icons.payments_outlined,
                  subtext:
                      '${inr.format(DemoData.feeCollectedAmount)} of '
                      '${inr.format(DemoData.feeTargetAmount)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SectionHeader(title: 'Pending institutional actions'),
          const SizedBox(height: AppTokens.space12),
          for (final alert in DemoData.academicAlerts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_outlined,
                      color: theme.colorScheme.tertiary,
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(child: Text(alert, style: AppTypography.body)),
                    const SizedBox(width: AppTokens.space8),
                    const StatusBadge(
                      tone: BadgeTone.warning,
                      label: 'Action needed',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Faculty activity'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${DemoData.totalFaculty} faculty · 6 departments',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    const StatusBadge(
                      tone: BadgeTone.warning,
                      label: '2 leave requests',
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  '2 faculty leave requests are awaiting approval and '
                  'mid-term hall allocation is pending for 6 rooms. '
                  'Approvals arrive with the Phase 2 backend.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Performance trends'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              children: [
                _SummaryBar(
                  label: 'Institution attendance',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  progress: DemoData.institutionAttendance / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                _SummaryBar(
                  label: 'Class average · Section A (demo class)',
                  value: '${DemoData.classAverage.toStringAsFixed(1)}%',
                  progress: DemoData.classAverage / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                _SummaryBar(
                  label: 'Fee collection',
                  value: '${DemoData.feeCollectedPercent.toStringAsFixed(0)}%',
                  progress: DemoData.feeCollectedPercent / 100,
                ),
                const SizedBox(height: AppTokens.space12),
                Text(
                  'Trend charts arrive with Phase 10 analytics. This is '
                  'the current snapshot from demo data, not a trend.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Department comparison'),
          const SizedBox(height: AppTokens.space12),
          const AppCard(
            child: EmptyState(
              icon: Icons.bar_chart_outlined,
              title: 'Department comparison not available in demo',
              message:
                  'Demo data covers institution totals only. '
                  'Per-department comparison arrives with Phase 10 '
                  'analytics.',
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SectionHeader(
            title: 'Announcements',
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

/// Label + value + LinearProgressIndicator summary row. No chart package.
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.label,
    required this.value,
    required this.progress,
  });

  final String label;
  final String value;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.cardTitle)),
            Text(
              value,
              style: AppTypography.label.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
