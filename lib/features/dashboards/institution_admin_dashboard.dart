import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/page_header.dart';

/// Institution admin dashboard: people and money at a glance — student and
/// faculty totals, attendance and fee-collection summary bars, department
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
          PageHeader(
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
          const SectionHeader(title: 'Institution overview'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              children: [
                _SummaryBar(
                  label: 'Attendance today',
                  value:
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                  progress: DemoData.institutionAttendance / 100,
                ),
                const SizedBox(height: AppTokens.space16),
                _SummaryBar(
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
          const SectionHeader(title: 'Departments'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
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
                      style: AppTypography.label.copyWith(
                        color: theme.colorScheme.primary,
                      ),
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
          const SectionHeader(title: 'Academic calendar'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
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
          const SectionHeader(title: 'Academic alerts'),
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
                  ],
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
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Quick navigation'),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Notifications',
                  icon: Icons.notifications_outlined,
                  onPressed: () => context.push('/notifications'),
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SecondaryButton(
                  label: 'Schedule',
                  icon: Icons.calendar_today_outlined,
                  onPressed: () => context.go('/schedule'),
                ),
              ),
            ],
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
        Icon(icon, color: theme.colorScheme.primary),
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
