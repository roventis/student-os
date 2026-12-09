import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/models/demo_models.dart';
import '../../core/models/user_role.dart';
import '../../core/providers/dashboard_layout_provider.dart';
import '../../core/providers/schedule_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/academic_calc.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import 'dashboard_customise_sheet.dart';
import 'dashboard_widgets.dart';

/// Student dashboard (flagship), Phase 1.8 wave 3a.
///
/// The Phase 1.6 hero card is gone: it was the one oversized banner on
/// the screen (radius 32, greeting + identity + actions in a single
/// hero surface) and the device verdict called the hierarchy weak.
/// The dashboard now opens with the shared compact [DashboardHeader]
/// (role eyebrow, greeting, date · context, notifications + avatar)
/// and follows the brief §6 hierarchy in order: next class, academic
/// summary, today's schedule, priority tasks, attendance summary,
/// upcoming assessments, productivity, AI tutor entry, announcements,
/// quick actions. Summaries, lists and sections — not a grid of
/// oversized cards.
///
/// Wave 3b — personalization: the sections are built as a keyed map
/// and rendered in the order (and visibility) of
/// [dashboardLayoutProvider] for the student role, so the "Customise
/// dashboard" sheet can hide/reorder them. The default order is the
/// brief-§6 order above, and every section is shown by default.
///
/// All values come from [DemoData] and are labelled demo by [DemoBanner];
/// nothing here is a real record. Subject "progress" is the linked
/// student's latest demo marks; focus-session counts do not exist in demo
/// data, so no such number is shown — productivity is the study streak
/// plus the daily goal derived from the seeded study tasks.
class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = ref.watch(scheduleNowProvider);
    final layout = ref.watch(dashboardLayoutProvider(UserRole.student));
    final pct = attendancePercentage(
      attended: DemoData.attendanceAttended,
      total: DemoData.attendanceTotal,
    );
    final tasks = DemoData.seedTasks();
    final remainingTasks = tasks.where((t) => !t.done).length;
    final marksSummary = DemoData.linkedStudentMarks
        .map((m) => '${m.subject} ${m.score} out of ${m.total}')
        .join(', ');
    final nextClass = _nextClass(now);
    final sections = _sections(
      context,
      theme,
      nextClass: nextClass,
      pct: pct,
      tasks: tasks,
      remainingTasks: remainingTasks,
      marksSummary: marksSummary,
    );
    final visible = layout.visible.where(sections.containsKey).toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DashboardHeader(
            eyebrow: 'Student',
            title: 'Good morning, Aarav',
            contextLine: 'B.Tech CSE · Section A',
            avatarInitials: 'AS',
          ),
          const SizedBox(height: AppTokens.headerSpacing),
          const DemoBanner(),
          const SizedBox(height: AppTokens.headerSpacing),
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTokens.sectionSpacing),
            sections[visible[i]]!,
          ],
          const SizedBox(height: AppTokens.sectionSpacing),
          SecondaryButton(
            label: 'Customise dashboard',
            icon: Icons.tune_outlined,
            fullWidth: true,
            onPressed: () =>
                showCustomiseDashboardSheet(context, ref, UserRole.student),
          ),
        ],
      ),
    );
  }

  Map<String, Widget> _sections(
    BuildContext context,
    ThemeData theme, {
    required DemoClass? nextClass,
    required double pct,
    required List<DemoTaskItem> tasks,
    required int remainingTasks,
    required String marksSummary,
  }) {
    return {
      'upNext': _UpNextCard(nextClass: nextClass),
      'academicSummary': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SurfaceSectionHeader(title: 'Academic summary'),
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
        ],
      ),
      'todaysClasses': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SurfaceSectionHeader(
            title: "Today's classes",
            actionLabel: 'Schedule',
            onAction: () => context.go('/schedule'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (var i = 0; i < DemoData.todaysClasses.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfaceTimetableRow(
                startTime: DemoData.todaysClasses[i].start,
                endTime: DemoData.todaysClasses[i].end,
                subject: DemoData.todaysClasses[i].subject,
                faculty: DemoData.todaysClasses[i].faculty,
                room: DemoData.todaysClasses[i].room,
                isCurrent: nextClass == DemoData.todaysClasses[i],
              ),
            ),
        ],
      ),
      'assignments': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SurfaceSectionHeader(
            title: 'Upcoming assignments',
            actionLabel: 'Tasks',
            onAction: () => context.go('/tasks'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final assignment in DemoData.upcomingAssignments)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfaceAssignmentRow(
                subject: assignment.subject,
                title: assignment.title,
                due: 'Due ${assignment.due}',
                status: assignment.status,
                statusTone: assignment.due == 'Tomorrow'
                    ? BadgeTone.warning
                    : BadgeTone.neutral,
                // Short labels ('High' / 'Medium', matching the tasks
                // screen) — the long 'High priority' form overflowed
                // the row at 320dp with large text (wave 3b).
                priorityLabel: assignment.due == 'Tomorrow' ? 'High' : 'Medium',
                priorityTone: assignment.due == 'Tomorrow'
                    ? BadgeTone.warning
                    : BadgeTone.neutral,
              ),
            ),
        ],
      ),
      'studyPlanner': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
        ],
      ),
      'attendance': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SurfaceSectionHeader(title: 'Attendance summary'),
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
        ],
      ),
      'assessments': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SurfaceSectionHeader(title: 'Upcoming assessments'),
          const SizedBox(height: AppTokens.space12),
          const SurfaceExamCountdownCard(),
        ],
      ),
      'productivity': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
        ],
      ),
      'aiAssistant': SurfaceCard(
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
                  Text('AI Study Assistant', style: AppTypography.cardTitle),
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
      'announcements': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SurfaceSectionHeader(title: 'Announcements'),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfaceAnnouncementRow(
                title: announcement.title,
                body: announcement.body,
                date: announcement.date,
                category: announcement.tag,
              ),
            ),
        ],
      ),
      'quickActions': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SurfaceSectionHeader(title: 'Quick actions'),
          const SizedBox(height: AppTokens.space12),
          _QuickActions(),
        ],
      ),
    };
  }
}

/// The first demo class that has not ended yet at [now] ("HH:mm"
/// start/end). After the last class the dashboard honestly says there
/// are no more classes today instead of showing a stale "next" class.
DemoClass? _nextClass(DateTime now) {
  int minutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  final nowMinutes = now.hour * 60 + now.minute;
  for (final cls in DemoData.todaysClasses) {
    if (minutes(cls.end) > nowMinutes) return cls;
  }
  return null;
}

/// The next class, as one compact card: eyebrow with the time, subject,
/// faculty · room, and a chevron — the whole card opens the schedule.
/// When the day is done, the same card says so instead of inventing a
/// next class.
class _UpNextCard extends StatelessWidget {
  const _UpNextCard({required this.nextClass});

  final DemoClass? nextClass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cls = nextClass;
    if (cls == null) {
      return SurfaceCard(
        semanticLabel: 'No more classes today',
        child: Row(
          children: [
            const SurfaceIconChip(icon: Icons.check_circle_outlined),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No more classes today', style: AppTypography.cardTitle),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    'All ${DemoData.todaysClasses.length} classes are done '
                    '— see you tomorrow.',
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return SurfaceCard(
      onTap: () => context.go('/schedule'),
      semanticLabel:
          'Up next: ${cls.subject}, ${cls.start} to ${cls.end}, '
          '${cls.faculty}, ${cls.room}',
      child: Row(
        children: [
          const SurfaceIconChip(icon: Icons.schedule_outlined),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UP NEXT · ${cls.start}–${cls.end}',
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(cls.subject, style: AppTypography.sectionTitle),
                const SizedBox(height: AppTokens.space4),
                Text(
                  '${cls.faculty} · ${cls.room}',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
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
