import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import 'dashboard_widgets.dart';

/// Institution admin dashboard: people and money at a glance — student and
/// faculty totals, attendance and fee-collection charts, department
/// summary, academic calendar, academic alerts, announcements and quick
/// navigation.
///
/// All values come from [DemoData] and are labelled demo by [DemoBanner].
/// Per-department breakdowns do not exist in demo data, so the department
/// section honestly reports totals only.
class InstitutionAdminDashboard extends StatelessWidget {
  const InstitutionAdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inr = NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SurfaceDashboardHeader(
            eyebrow: 'Institution Admin',
            title: 'Good morning, Institution Admin',
            subtitle: '${DemoData.institutionName} · ${DemoData.academicYear}',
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
          const SurfaceSectionHeader(title: 'Institution overview'),
          const SizedBox(height: AppTokens.space12),
          SurfaceChartContainer(
            title: 'Attendance analytics',
            subtitle:
                'Percentage (%) · today vs the 90% goal and the 75% minimum '
                '(demo data)',
            child: SurfaceBarChart(
              maxValue: 100,
              semanticSummary:
                  'Attendance analytics, in percent: today '
                  '${DemoData.institutionAttendance.toStringAsFixed(1)}, '
                  'goal 90, minimum 75.',
              bars: [
                SurfaceBarData(
                  label: 'Today',
                  value: DemoData.institutionAttendance,
                  displayValue:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                ),
                const SurfaceBarData(
                  label: 'Goal',
                  value: 90,
                  displayValue: '90%',
                ),
                const SurfaceBarData(
                  label: 'Minimum',
                  value: 75,
                  displayValue: '75%',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              children: [
                SurfaceSummaryBar(
                  label: 'Attendance',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  progress: DemoData.institutionAttendance / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                SurfaceSummaryBar(
                  label: 'Fees collected',
                  value:
                      '${DemoData.feeCollectedPercent.toStringAsFixed(0)}% · '
                      '${inr.format(DemoData.feeCollectedAmount)} of '
                      '${inr.format(DemoData.feeTargetAmount)}',
                  progress: DemoData.feeCollectedPercent / 100,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Departments'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '6 departments',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    Text(
                      '${DemoData.totalFaculty} faculty',
                      style: AppTypography.label,
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  '6 departments share ${NumberFormat.decimalPattern('en_IN').format(DemoData.totalStudents)} '
                  'students. Per-department breakdowns arrive with '
                  'Phase 10 analytics.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Academic calendar'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              children: [
                _CalendarRow(
                  icon: Icons.event_outlined,
                  title: DemoData.examName,
                  detail:
                      'Begin 26 Dec · ${DemoData.examCountdownDays} days to go',
                ),
                const Divider(height: AppTokens.space24),
                const _CalendarRow(
                  icon: Icons.payments_outlined,
                  title: 'Fee installment 2 due',
                  detail: 'Due 15 Dec 2026',
                ),
                const Divider(height: AppTokens.space24),
                const _CalendarRow(
                  icon: Icons.menu_book_outlined,
                  title: 'Library hours extended',
                  detail: 'Open till 9 PM during exam weeks',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Academic alerts'),
          const SizedBox(height: AppTokens.space12),
          for (final alert in DemoData.academicAlerts)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfaceAlertRow(text: alert),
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
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Quick navigation'),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              SurfaceQuickActionTile(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                onTap: () => context.push('/notifications'),
              ),
              const SizedBox(width: AppTokens.space12),
              SurfaceQuickActionTile(
                icon: Icons.calendar_today_outlined,
                label: 'Schedule',
                onTap: () => context.go('/schedule'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarRow extends StatelessWidget {
  const _CalendarRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SurfaceIconChip(icon: icon),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.cardTitle),
              const SizedBox(height: AppTokens.space4),
              Text(
                detail,
                style: AppTypography.bodySmall.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
