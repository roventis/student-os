import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/page_header.dart';

/// Faculty dashboard: built around the fast classroom workflow — one large
/// one-handed Mark action for the next class, today's teaching schedule,
/// assigned subjects, attendance summary, pending reviews, upcoming
/// examinations and student progress.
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

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            eyebrow: 'Faculty',
            title: 'Good morning, ${DemoData.facultyName}',
            subtitle: 'Computer Science · ${DemoData.academicYear}',
            trailing: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              onPressed: () => context.push('/notifications'),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          const DemoBanner(),
          const SizedBox(height: AppTokens.space16),
          if (nextClass != null)
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppTokens.radiusM),
              ),
              padding: const EdgeInsets.all(AppTokens.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UP NEXT · MARK ATTENDANCE',
                    style: AppTypography.caption.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    nextClass.subject,
                    style: AppTypography.sectionTitle.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    '${nextClass.start} – ${nextClass.end} · '
                    '${nextClass.room} · Section A',
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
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
          const SizedBox(height: AppTokens.space24),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Pending evaluations',
                  value: '${DemoData.pendingEvaluations}',
                  icon: Icons.rate_review_outlined,
                  subtext: 'Mid-term answer scripts',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: 'Assignments to review',
                  value: '${DemoData.assignmentsToReview}',
                  icon: Icons.assignment_outlined,
                  subtext: 'Submitted this week',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SectionHeader(title: "Today's teaching schedule"),
          const SizedBox(height: AppTokens.space12),
          for (final cls in myClassesToday)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cls.subject, style: AppTypography.cardTitle),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            '${cls.start} – ${cls.end} · ${cls.room}',
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/attendance-mark'),
                      icon: const Icon(Icons.how_to_reg_outlined, size: 18),
                      label: const Text('Mark'),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Assigned subjects'),
          const SizedBox(height: AppTokens.space12),
          for (final subject in mySubjects)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SubjectCard(name: subject),
            ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Attendance summary'),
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
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Pending assignment reviews'),
          const SizedBox(height: AppTokens.space12),
          for (final assignment in DemoData.upcomingAssignments)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AssignmentCard(
                subject: assignment.subject,
                title: assignment.title,
                due: 'Due ${assignment.due}',
                status: 'Pending review',
                statusTone: BadgeTone.warning,
                priority: assignment.due == 'Tomorrow'
                    ? AssignmentPriority.high
                    : AssignmentPriority.medium,
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Upcoming examinations'),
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
                        'Mid-term timetable published 08 Dec 2026',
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
                const SizedBox(height: AppTokens.space16),
                SecondaryButton(
                  label: 'View class report',
                  icon: Icons.bar_chart_outlined,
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
          const SectionHeader(title: 'Students in Section A'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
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
