import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import 'dashboard_widgets.dart';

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
    // Sessions per week per faculty, derived from the demo timetable.
    final loadByFaculty = <String, int>{};
    for (final cls in DemoData.weeklyTimetable) {
      loadByFaculty[cls.faculty] = (loadByFaculty[cls.faculty] ?? 0) + 1;
    }
    String shortName(String name) =>
        name.replaceFirst('Dr. ', '').replaceFirst('Prof. ', '');
    final loadSummary = loadByFaculty.entries
        .map((e) => '${e.key}: ${e.value} sessions per week')
        .join(', ');
    final maxLoad = loadByFaculty.values.fold<int>(
      1,
      (max, v) => v > max ? v : max,
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SurfaceDashboardHeader(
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
                child: SurfaceMetricCard(
                  label: 'Subjects',
                  value: '${subjects.length}',
                  icon: Icons.book_outlined,
                  subtext: 'Semester 4 timetable',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SurfaceMetricCard(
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
                child: SurfaceMetricCard(
                  label: 'Students in Section A',
                  value: '${DemoData.classStudents.length}',
                  icon: Icons.school_outlined,
                  subtext: 'Demo roster',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SurfaceMetricCard(
                  label: 'Class average',
                  value: '${DemoData.classAverage.toStringAsFixed(1)}%',
                  icon: Icons.bar_chart_outlined,
                  subtext: 'Internal assessment 1',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SurfaceSectionHeader(title: 'Faculty assignments'),
          const SizedBox(height: AppTokens.space12),
          for (final entry in byFaculty.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfacePersonRow(
                name: entry.key,
                // Dedupe: a faculty teaches the same subject on several
                // days; list each subject once, in timetable order.
                detail: entry.value.toSet().join(' · '),
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Class performance'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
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
                      style: AppTypography.metricSmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                SurfaceProgressIndicator(
                  value: DemoData.classAverage / 100,
                  semanticLabel:
                      'Class average ${DemoData.classAverage.toStringAsFixed(1)} percent',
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
          SurfaceChartContainer(
            title: 'Faculty teaching load',
            subtitle: 'Sessions per week · derived from the demo timetable',
            child: SurfaceBarChart(
              maxValue: maxLoad.toDouble(),
              semanticSummary: 'Faculty teaching load: $loadSummary.',
              bars: [
                for (final entry in loadByFaculty.entries)
                  SurfaceBarData(
                    label: shortName(entry.key),
                    value: entry.value.toDouble(),
                    displayValue: '${entry.value}',
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Subject attendance'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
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
                      style: AppTypography.metricSmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                SurfaceProgressIndicator(
                  value: DemoData.institutionAttendance / 100,
                  semanticLabel:
                      'Institution attendance today '
                      '${DemoData.institutionAttendance.toStringAsFixed(1)} percent',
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
          const SurfaceSectionHeader(title: 'Pending approvals'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              children: [
                _ApprovalRow(
                  icon: Icons.event_busy_outlined,
                  title: 'Faculty leave requests',
                  detail: '2 requests awaiting approval',
                  badge: 'Pending',
                ),
                const Divider(height: AppTokens.space24),
                _ApprovalRow(
                  icon: Icons.meeting_room_outlined,
                  title: 'Mid-term hall allocation',
                  detail: 'Pending for 6 rooms',
                  badge: 'Pending',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Examination preparation'),
          const SizedBox(height: AppTokens.space12),
          const SurfaceExamCountdownCard(
            note: 'Hall allocation pending for 6 rooms',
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
    required this.badge,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String badge;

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
        const SurfaceStatusBadge(tone: BadgeTone.warning, label: 'Pending'),
      ],
    );
  }
}
