import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/glass/glass.dart';
import '../../shared/widgets/states.dart';
import 'dashboard_widgets.dart';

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
          GlassDashboardHeader(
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
                child: GlassMetricCard(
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
                child: GlassMetricCard(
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
                child: GlassMetricCard(
                  label: 'Attendance today',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  icon: Icons.how_to_reg_outlined,
                  subtext: 'Institution average',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: GlassMetricCard(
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
          const GlassSectionHeader(title: 'Pending institutional actions'),
          const SizedBox(height: AppTokens.space12),
          for (final alert in DemoData.academicAlerts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: GlassAlertRow(
                text: alert,
                trailing: const GlassStatusBadge(
                  tone: BadgeTone.warning,
                  label: 'Action needed',
                ),
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const GlassSectionHeader(title: 'Faculty activity'),
          const SizedBox(height: AppTokens.space12),
          GlassCard(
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
                    const GlassStatusBadge(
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
          const GlassSectionHeader(title: 'Performance trends'),
          const SizedBox(height: AppTokens.space12),
          GlassChartContainer(
            title: 'Performance snapshot',
            subtitle:
                'Percentage (%) · current snapshot from demo data, not a '
                'trend',
            child: GlassBarChart(
              maxValue: 100,
              semanticSummary:
                  'Performance snapshot, in percent: institution attendance '
                  '${DemoData.institutionAttendance.toStringAsFixed(1)}, '
                  'class average '
                  '${DemoData.classAverage.toStringAsFixed(1)}, fee '
                  'collection '
                  '${DemoData.feeCollectedPercent.toStringAsFixed(0)}.',
              bars: [
                GlassBarData(
                  label: 'Attendance',
                  value: DemoData.institutionAttendance,
                  displayValue:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                ),
                GlassBarData(
                  label: 'Class avg.',
                  value: DemoData.classAverage,
                  displayValue: '${DemoData.classAverage.toStringAsFixed(1)}%',
                ),
                GlassBarData(
                  label: 'Fees',
                  value: DemoData.feeCollectedPercent,
                  displayValue:
                      '${DemoData.feeCollectedPercent.toStringAsFixed(0)}%',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          GlassCard(
            child: Column(
              children: [
                GlassSummaryBar(
                  label: 'Institution attendance',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  progress: DemoData.institutionAttendance / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                GlassSummaryBar(
                  label: 'Class average · Section A (demo class)',
                  value: '${DemoData.classAverage.toStringAsFixed(1)}%',
                  progress: DemoData.classAverage / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                GlassSummaryBar(
                  label: 'Fees collected',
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
          const GlassSectionHeader(title: 'Department comparison'),
          const SizedBox(height: AppTokens.space12),
          const GlassCard(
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
          GlassSectionHeader(
            title: 'Announcements',
            actionLabel: 'All',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: GlassAnnouncementRow(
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
