import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/page_header.dart';

/// HOD dashboard: department scope — department overview, faculty
/// assignments, class performance, subject attendance, pending approvals
/// and examination preparation.
///
/// Faculty assignments are derived from the demo weekly timetable
/// (who teaches what); all values come from [DemoData] and are labelled
/// demo by [DemoBanner]. Per-subject attendance does not exist in demo
/// data, so that section honestly shows the institution average.
class HodDashboard extends StatelessWidget {
  const HodDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byFaculty = <String, List<String>>{};
    for (final cls in DemoData.weeklyTimetable) {
      byFaculty.putIfAbsent(cls.faculty, () => []).add(cls.subject);
    }
    final subjects = <String>{};
    for (final cls in DemoData.weeklyTimetable) {
      subjects.add(cls.subject.replaceAll(' Lab', ''));
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            eyebrow: 'Head of Department',
            title: 'Good morning, Head of Department',
            subtitle: 'Computer Science Department',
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
                  label: 'Subjects',
                  value: '${subjects.length}',
                  icon: Icons.book_outlined,
                  subtext: 'Semester 4 timetable',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: 'Faculty',
                  value: '${byFaculty.length}',
                  icon: Icons.group_outlined,
                  subtext: "On this week's timetable",
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Students in Section A',
                  value: '${DemoData.classStudents.length}',
                  icon: Icons.school_outlined,
                  subtext: 'Demo roster',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: 'Class average',
                  value: '${DemoData.classAverage.toStringAsFixed(1)}%',
                  icon: Icons.bar_chart_outlined,
                  subtext: 'Internal assessment 1',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SectionHeader(title: 'Faculty assignments'),
          const SizedBox(height: AppTokens.space12),
          for (final entry in byFaculty.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: FacultyCard(
                name: entry.key,
                department: entry.value.join(' · '),
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Class performance'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'B.Tech CSE · Section A',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    Text(
                      'Avg ${DemoData.classAverage.toStringAsFixed(1)}%',
                      style: AppTypography.metricSmall.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  child: LinearProgressIndicator(
                    value: DemoData.classAverage / 100,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'Based on internal assessment 1 (demo data). Full '
                  'analytics arrive in Phase 10.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Subject attendance'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Institution average today',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    Text(
                      '${DemoData.institutionAttendance.toStringAsFixed(1)}%',
                      style: AppTypography.metricSmall.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  child: LinearProgressIndicator(
                    value: DemoData.institutionAttendance / 100,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'Per-subject attendance arrives with the Phase 2 '
                  'backend — demo data covers the institution average '
                  'only.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Pending approvals'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              children: [
                _ApprovalRow(
                  icon: Icons.event_busy_outlined,
                  title: 'Faculty leave requests',
                  detail: '2 requests awaiting approval',
                  tone: BadgeTone.warning,
                  badge: 'Pending',
                ),
                const Divider(height: AppTokens.space24),
                _ApprovalRow(
                  icon: Icons.meeting_room_outlined,
                  title: 'Mid-term hall allocation',
                  detail: 'Pending for 6 rooms',
                  tone: BadgeTone.warning,
                  badge: 'Pending',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Examination preparation'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTokens.radiusS),
                  ),
                  child: Icon(
                    Icons.hourglass_top,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DemoData.examName, style: AppTypography.cardTitle),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        '${DemoData.examCountdownDays} days to go · '
                        'Mid-term timetable published 08 Dec 2026 · '
                        'Hall allocation pending for 6 rooms',
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalRow extends StatelessWidget {
  const _ApprovalRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.tone,
    required this.badge,
  });

  final IconData icon;
  final String title;
  final String detail;
  final BadgeTone tone;
  final String badge;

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
        StatusBadge(tone: tone, label: badge),
      ],
    );
  }
}
