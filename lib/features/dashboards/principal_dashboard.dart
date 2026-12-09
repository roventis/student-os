import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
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
          SurfaceDashboardHeader(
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
                child: SurfaceMetricCard(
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
                child: SurfaceMetricCard(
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
                child: SurfaceMetricCard(
                  label: 'Attendance today',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  icon: Icons.how_to_reg_outlined,
                  subtext: 'Institution average',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SurfaceMetricCard(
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
          const SurfaceSectionHeader(title: 'Pending institutional actions'),
          const SizedBox(height: AppTokens.space12),
          for (final alert in DemoData.academicAlerts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfaceAlertRow(
                text: alert,
                trailing: const SurfaceStatusBadge(
                  tone: BadgeTone.warning,
                  label: 'Action needed',
                ),
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Faculty activity'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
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
                    const SurfaceStatusBadge(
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
          const SurfaceSectionHeader(title: 'Performance trends'),
          const SizedBox(height: AppTokens.space12),
          SurfaceChartContainer(
            title: 'Performance snapshot',
            subtitle:
                'Percentage (%) · current snapshot from demo data, not a '
                'trend',
            child: SurfaceBarChart(
              maxValue: 100,
              semanticSummary:
                  'Performance snapshot, in percent: institution attendance '
                  '${DemoData.institutionAttendance.toStringAsFixed(1)}, '
                  'class average '
                  '${DemoData.classAverage.toStringAsFixed(1)}, fee '
                  'collection '
                  '${DemoData.feeCollectedPercent.toStringAsFixed(0)}.',
              bars: [
                SurfaceBarData(
                  label: 'Attendance',
                  value: DemoData.institutionAttendance,
                  displayValue:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                ),
                SurfaceBarData(
                  label: 'Class avg.',
                  value: DemoData.classAverage,
                  displayValue: '${DemoData.classAverage.toStringAsFixed(1)}%',
                ),
                SurfaceBarData(
                  label: 'Fees',
                  value: DemoData.feeCollectedPercent,
                  displayValue:
                      '${DemoData.feeCollectedPercent.toStringAsFixed(0)}%',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              children: [
                SurfaceSummaryBar(
                  label: 'Institution attendance',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  progress: DemoData.institutionAttendance / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                SurfaceSummaryBar(
                  label: 'Class average · Section A (demo class)',
                  value: '${DemoData.classAverage.toStringAsFixed(1)}%',
                  progress: DemoData.classAverage / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                SurfaceSummaryBar(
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
          const SurfaceSectionHeader(title: 'Department comparison'),
          const SizedBox(height: AppTokens.space12),
          const SurfaceCard(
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
          SurfaceSectionHeader(
            title: 'Announcements',
            actionLabel: 'All',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfaceAnnouncementRow(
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
