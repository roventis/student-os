import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import 'dashboard_widgets.dart';

/// Faculty dashboard: built around the fast classroom workflow — one large
/// one-handed Mark action for the next class, today's teaching schedule,
/// assigned subjects, attendance summary, pending reviews, upcoming
/// examinations and student progress.
///
/// Phase 1.8 wave 3a: the shared compact [DashboardHeader] replaces the
/// one-off header (same greeting and context strings, now with the date
/// line and the avatar action every dashboard has), and section spacing
/// is the token rhythm (24dp between sections, 12dp between a section
/// header and its content, 12dp between list items) instead of the
/// mixed 12/24 gaps the screen had.
///
/// All values come from [DemoData] and are labelled demo by [DemoBanner].
/// Per-class attendance and per-subject attendance do not exist in demo
/// data, so the attendance summary honestly shows the institution average.
class FacultyDashboard extends StatelessWidget {
  const FacultyDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myClassesToday = DemoData.todaysClasses
        .where((cls) => cls.faculty == DemoData.facultyName)
        .toList();
    final mySubjects = <String>{};
    for (final cls in DemoData.weeklyTimetable) {
      if (cls.faculty == DemoData.facultyName) mySubjects.add(cls.subject);
    }
    final nextClass = myClassesToday.isNotEmpty ? myClassesToday.first : null;
    // Teaching load per weekday, derived from the demo timetable.
    final loadByDay = <String, int>{
      for (final day in DemoData.weekDays) day: 0,
    };
    for (final cls in DemoData.weeklyTimetable) {
      if (cls.faculty == DemoData.facultyName) {
        loadByDay[cls.day] = (loadByDay[cls.day] ?? 0) + 1;
      }
    }
    final loadSummary = DemoData.weekDays
        .map((day) => '$day: ${loadByDay[day]} classes')
        .join(', ');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardHeader(
            eyebrow: 'Faculty',
            title: 'Good morning, ${DemoData.facultyName}',
            contextLine: 'Computer Science · ${DemoData.academicYear}',
            avatarInitials: 'MN',
          ),
          const SizedBox(height: AppTokens.headerSpacing),
          const DemoBanner(),
          const SizedBox(height: AppTokens.headerSpacing),
          SurfaceProfileCard(
            name: DemoData.facultyName,
            initials: 'MN',
            subtitle: 'Associate Professor · Data Structures',
          ),
          const SizedBox(height: AppTokens.space16),
          if (nextClass != null)
            SurfaceCard(
              semanticLabel:
                  'Up next, mark attendance: ${nextClass.subject}, '
                  '${nextClass.start} to ${nextClass.end}, ${nextClass.room}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UP NEXT · MARK ATTENDANCE',
                    style: AppTypography.caption.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  Text(nextClass.subject, style: AppTypography.sectionTitle),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    '${nextClass.start} – ${nextClass.end} · '
                    '${nextClass.room} · Section A',
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space12),
                  PrimaryButton(
                    label: 'Mark attendance',
                    icon: Icons.how_to_reg_outlined,
                    fullWidth: true,
                    onPressed: () => context.push('/attendance-mark'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppTokens.sectionSpacing),
          Row(
            children: [
              Expanded(
                child: SurfaceMetricCard(
                  label: 'Pending evaluations',
                  value: '${DemoData.pendingEvaluations}',
                  icon: Icons.rate_review_outlined,
                  subtext: 'Mid-term answer scripts',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SurfaceMetricCard(
                  label: 'Assignments to review',
                  value: '${DemoData.assignmentsToReview}',
                  icon: Icons.assignment_outlined,
                  subtext: 'Submitted this week',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: "Today's teaching schedule"),
          const SizedBox(height: AppTokens.space12),
          for (final cls in myClassesToday)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfaceTimetableRow(
                startTime: cls.start,
                endTime: cls.end,
                subject: cls.subject,
                faculty: 'Section A',
                room: cls.room,
                trailing: FilledButton.tonalIcon(
                  onPressed: () => context.push('/attendance-mark'),
                  icon: const Icon(Icons.how_to_reg_outlined, size: 18),
                  label: const Text('Mark'),
                ),
              ),
            ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Assigned subjects'),
          const SizedBox(height: AppTokens.space12),
          for (final subject in mySubjects)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfacePersonRow(
                name: subject,
                detail: 'B.Tech CSE · Semester 4',
              ),
            ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Attendance summary'),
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
                  'Section A · ${DemoData.classStudents.length} students '
                  'on the demo roster. Per-class attendance arrives with '
                  'the Phase 2 backend.',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Pending assignment reviews'),
          const SizedBox(height: AppTokens.space12),
          for (final assignment in DemoData.upcomingAssignments)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfaceAssignmentRow(
                subject: assignment.subject,
                title: assignment.title,
                due: 'Due ${assignment.due}',
                status: 'Pending review',
                statusTone: BadgeTone.warning,
                priorityLabel: assignment.due == 'Tomorrow'
                    ? 'High priority'
                    : 'Medium priority',
                priorityTone: assignment.due == 'Tomorrow'
                    ? BadgeTone.warning
                    : BadgeTone.neutral,
              ),
            ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Upcoming examinations'),
          const SizedBox(height: AppTokens.space12),
          const SurfaceExamCountdownCard(),
          const SizedBox(height: AppTokens.sectionSpacing),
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
                const SizedBox(height: AppTokens.space16),
                SecondaryButton(
                  label: 'View class report',
                  // No icon: with the icon the button's content row
                  // overflows by 1px at 360dp in the Roboto test font
                  // (surface border takes 2px the legacy Card did not).
                  // The label now flexes and ellipsizes (see
                  // buttons.dart), so the button can never overflow —
                  // this is the same fix that un-skipped the 320dp
                  // faculty test.
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Detailed class reports arrive in Phase 10.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SurfaceChartContainer(
            title: 'Teaching load this week',
            subtitle: 'Classes per day · Mon–Fri (demo timetable)',
            child: SurfaceBarChart(
              maxValue: 2,
              semanticSummary: 'Teaching load this week: $loadSummary.',
              bars: [
                for (final day in DemoData.weekDays)
                  SurfaceBarData(
                    label: day,
                    value: (loadByDay[day] ?? 0).toDouble(),
                    displayValue: '${loadByDay[day] ?? 0}',
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Students in Section A'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < DemoData.classStudents.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space16,
                      vertical: AppTokens.space12,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            DemoData.classStudents[i].name[0],
                            style: AppTypography.cardTitle.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTokens.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DemoData.classStudents[i].name,
                                style: AppTypography.cardTitle,
                              ),
                              Text(
                                DemoData.classStudents[i].admissionNo,
                                style: AppTypography.bodySmall.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          DemoData.classStudents[i].section,
                          style: AppTypography.bodySmall.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < DemoData.classStudents.length - 1)
                    const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
