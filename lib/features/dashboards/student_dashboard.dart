import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/academic_calc.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import '../../shared/widgets/motion.dart';
import 'dashboard_widgets.dart';

/// Student dashboard (flagship): surface hero greeting, quick actions,
/// today's classes, academic performance (marks chart + attendance ring),
/// subjects, upcoming assignments, study planner, exam countdown,
/// productivity (streak, daily goal, focus-session entry), AI tutor entry
/// and announcements.
///
/// All values come from [DemoData] and are labelled demo by [DemoBanner];
/// nothing here is a real record. Subject "progress" is the linked
/// student's latest demo marks; focus-session counts do not exist in demo
/// data, so no such number is shown — productivity is the study streak
/// plus the daily goal derived from the seeded study tasks.
class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = attendancePercentage(
      attended: DemoData.attendanceAttended,
      total: DemoData.attendanceTotal,
    );
    final tasks = DemoData.seedTasks();
    final remainingTasks = tasks.where((t) => !t.done).length;
    final subjects = <String, String>{};
    for (final cls in DemoData.weeklyTimetable) {
      subjects.putIfAbsent(
        cls.subject.replaceAll(' Lab', ''),
        () => cls.faculty,
      );
    }
    final marksSummary = DemoData.linkedStudentMarks
        .map((m) => '${m.subject} ${m.score} out of ${m.total}')
        .join(', ');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero group only: the one staggered entrance on this screen.
          StaggeredEntrance(
            children: [
              _HeroCard(),
              const SizedBox(height: AppTokens.space12),
              _QuickActions(),
            ],
          ),
          const SizedBox(height: AppTokens.space16),
          const DemoBanner(),
          const SizedBox(height: AppTokens.space24),
          SurfaceSectionHeader(
            title: "Today's classes",
            actionLabel: 'Schedule',
            onAction: () => context.go('/schedule'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (var i = 0; i < DemoData.todaysClasses.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfaceTimetableRow(
                startTime: DemoData.todaysClasses[i].start,
                endTime: DemoData.todaysClasses[i].end,
                subject: DemoData.todaysClasses[i].subject,
                faculty: DemoData.todaysClasses[i].faculty,
                room: DemoData.todaysClasses[i].room,
                isCurrent: i == 0,
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Academic performance'),
          const SizedBox(height: AppTokens.space12),
          SurfaceChartContainer(
            title: 'Latest marks',
            subtitle: 'Marks out of 50 · Internal assessment 1 (demo data)',
            child: SurfaceBarChart(
              maxValue: 50,
              semanticSummary: 'Latest marks, marks out of 50: $marksSummary.',
              bars: [
                for (final mark in DemoData.linkedStudentMarks)
                  SurfaceBarData(
                    label: mark.subject,
                    value: mark.score.toDouble(),
                    displayValue: '${mark.score}/50',
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            semanticLabel:
                'Attendance ${pct.toStringAsFixed(0)} percent, '
                '${DemoData.attendanceAttended} of '
                '${DemoData.attendanceTotal} classes attended',
            child: Row(
              children: [
                SurfaceProgressIndicator.circular(
                  value: pct / 100,
                  semanticLabel: 'Attendance',
                ),
                const SizedBox(width: AppTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Attendance', style: AppTypography.cardTitle),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        '${DemoData.attendanceAttended} of '
                        '${DemoData.attendanceTotal} classes attended',
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        'Goal: reach 90% attendance',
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
          const SurfaceSectionHeader(title: 'My subjects'),
          const SizedBox(height: AppTokens.space12),
          for (final entry in subjects.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfacePersonRow(name: entry.key, detail: entry.value),
            ),
          const SizedBox(height: AppTokens.space12),
          SurfaceSectionHeader(
            title: 'Upcoming assignments',
            actionLabel: 'Tasks',
            onAction: () => context.go('/tasks'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final assignment in DemoData.upcomingAssignments)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfaceAssignmentRow(
                subject: assignment.subject,
                title: assignment.title,
                due: 'Due ${assignment.due}',
                status: assignment.status,
                statusTone: assignment.due == 'Tomorrow'
                    ? BadgeTone.warning
                    : BadgeTone.neutral,
                priorityLabel: assignment.due == 'Tomorrow'
                    ? 'High priority'
                    : 'Medium priority',
                priorityTone: assignment.due == 'Tomorrow'
                    ? BadgeTone.warning
                    : BadgeTone.neutral,
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Study planner'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SurfaceIconChip(icon: Icons.checklist_outlined),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Text(
                        'Study tasks',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    SurfaceStatusBadge(
                      tone: BadgeTone.info,
                      label: '$remainingTasks left',
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                SurfaceProgressIndicator(
                  value: tasks.isEmpty
                      ? 0
                      : (tasks.length - remainingTasks) / tasks.length,
                  semanticLabel:
                      'Study tasks: ${tasks.length - remainingTasks} of '
                      '${tasks.length} done',
                ),
                const SizedBox(height: AppTokens.space12),
                SecondaryButton(
                  label: 'Open planner',
                  icon: Icons.arrow_forward,
                  fullWidth: true,
                  onPressed: () => context.go('/tasks'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Upcoming assessments'),
          const SizedBox(height: AppTokens.space12),
          const SurfaceExamCountdownCard(),
          const SizedBox(height: AppTokens.space12),
          const SurfaceSectionHeader(title: 'Productivity'),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            child: Column(
              children: [
                Row(
                  children: [
                    SurfaceIconChip(
                      icon: Icons.local_fire_department,
                      color: theme.colorScheme.tertiary,
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${DemoData.studyStreakDays}-day study streak',
                            style: AppTypography.cardTitle,
                          ),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            '${DemoData.studyStreakDays} days in a row',
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: AppTokens.space24),
                Row(
                  children: [
                    const SurfaceIconChip(icon: Icons.track_changes_outlined),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily study goal',
                            style: AppTypography.cardTitle,
                          ),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            'Finish your $remainingTasks remaining study '
                            'tasks today',
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: AppTokens.space24),
                Row(
                  children: [
                    const SurfaceIconChip(icon: Icons.timer_outlined),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Focus session', style: AppTypography.cardTitle),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            '25 minutes, one subject, no distractions',
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppTokens.space8),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Focus timer arrives in a later phase — '
                              'your study tasks are ready now.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: const Text('Start'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SurfaceCard(
            onTap: () => context.go('/ai'),
            semanticLabel:
                'AI Study Assistant. Backend not connected yet, replies '
                'are canned in Phase 1.',
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(AppTokens.radiusS),
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: AppTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Study Assistant',
                        style: AppTypography.cardTitle,
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        'Ask about a concept, get a revision plan. '
                        'Backend not connected yet — replies are canned '
                        'in Phase 1.',
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space24),
          const SurfaceSectionHeader(title: 'Announcements'),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfaceAnnouncementRow(
                title: announcement.title,
                body: announcement.body,
                date: announcement.date,
                category: announcement.tag,
              ),
            ),
        ],
      ),
    );
  }
}

/// Hero greeting card: the one hero moment on this screen (M3 expressive,
/// radius 32). Personalised greeting, identity, notifications and profile
/// access, on a primary surface surface.
class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SurfaceSurface(
      variant: SurfaceVariant.primary,
      borderRadius: BorderRadius.circular(AppTokens.radiusHero),
      padding: const EdgeInsets.all(AppTokens.space20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STUDENT · SEMESTER 4',
                  style: AppTypography.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Semantics(
                  header: true,
                  child: Text(
                    'Good morning, ${DemoData.studentName.split(' ').first}',
                    style: AppTypography.display,
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text('B.Tech CSE · Section A', style: AppTypography.body),
                Text(
                  '${DemoData.institutionName} · ${DemoData.academicYear}',
                  style: AppTypography.bodySmall.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: 'Notifications',
                onPressed: () => context.push('/notifications'),
              ),
              const SizedBox(height: AppTokens.space8),
              IconButton(
                icon: CircleAvatar(
                  radius: 20,
                  backgroundColor: scheme.primary,
                  child: Text(
                    'AS',
                    style: AppTypography.cardTitle.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
                tooltip: 'Open profile',
                onPressed: () => context.go('/profile'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Four thumb-friendly quick actions to the real destinations.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SurfaceQuickActionTile(
          icon: Icons.calendar_today_outlined,
          label: 'Schedule',
          onTap: () => context.go('/schedule'),
        ),
        const SizedBox(width: AppTokens.space12),
        SurfaceQuickActionTile(
          icon: Icons.checklist_outlined,
          label: 'Tasks',
          onTap: () => context.go('/tasks'),
        ),
        const SizedBox(width: AppTokens.space12),
        SurfaceQuickActionTile(
          icon: Icons.auto_awesome_outlined,
          label: 'AI Tutor',
          onTap: () => context.go('/ai'),
        ),
        const SizedBox(width: AppTokens.space12),
        SurfaceQuickActionTile(
          icon: Icons.notifications_outlined,
          label: 'Alerts',
          onTap: () => context.push('/notifications'),
        ),
      ],
    );
  }
}
