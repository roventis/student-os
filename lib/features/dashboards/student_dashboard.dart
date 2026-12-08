import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/academic_calc.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/metric_card.dart';
import '../../shared/widgets/motion.dart';

/// Student dashboard (flagship): hero greeting, quick actions, today's
/// classes, academic performance, pending work, productivity, AI assistant
/// entry point and announcements.
///
/// All values come from [DemoData] and are labelled demo by [DemoBanner];
/// nothing here is a real record. Subject "progress" is the linked student's
/// latest demo marks; focus-session counts do not exist in demo data, so no
/// such number is shown — productivity is the study streak plus the daily
/// goal derived from the seeded study tasks.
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
          SectionHeader(
            title: "Today's classes",
            actionLabel: 'Schedule',
            onAction: () => context.go('/schedule'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (var i = 0; i < DemoData.todaysClasses.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: TimetableItem(
                startTime: DemoData.todaysClasses[i].start,
                endTime: DemoData.todaysClasses[i].end,
                subject: DemoData.todaysClasses[i].subject,
                faculty: DemoData.todaysClasses[i].faculty,
                room: DemoData.todaysClasses[i].room,
                isCurrent: i == 0,
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Academic performance'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Row(
              children: [
                AnimatedProgressRing(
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
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Latest marks', style: AppTypography.cardTitle),
                const SizedBox(height: AppTokens.space12),
                for (final mark in DemoData.linkedStudentMarks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mark.subject,
                                style: AppTypography.bodySmall,
                              ),
                              const SizedBox(height: AppTokens.space4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusFull,
                                ),
                                child: LinearProgressIndicator(
                                  value: mark.score / mark.total,
                                  minHeight: 6,
                                  backgroundColor:
                                      theme.colorScheme.surfaceContainerHighest,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppTokens.space12),
                        Text(
                          '${mark.score}/${mark.total}',
                          style: AppTypography.label,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'My subjects'),
          const SizedBox(height: AppTokens.space12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > AppTokens.compactMaxWidth;
              final cards = subjects.entries
                  .map(
                    (entry) =>
                        SubjectCard(name: entry.key, faculty: entry.value),
                  )
                  .toList();
              if (!isWide) {
                return Column(
                  children: [
                    for (final card in cards)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTokens.space12,
                        ),
                        child: card,
                      ),
                  ],
                );
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppTokens.space12,
                  crossAxisSpacing: AppTokens.space12,
                  childAspectRatio: 2.4,
                ),
                itemBuilder: (context, index) => cards[index],
              );
            },
          ),
          const SizedBox(height: AppTokens.space12),
          SectionHeader(
            title: 'Upcoming assignments',
            actionLabel: 'Tasks',
            onAction: () => context.go('/tasks'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final assignment in DemoData.upcomingAssignments)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AssignmentCard(
                subject: assignment.subject,
                title: assignment.title,
                due: 'Due ${assignment.due}',
                status: assignment.status,
                statusTone: assignment.due == 'Tomorrow'
                    ? BadgeTone.warning
                    : BadgeTone.neutral,
                priority: assignment.due == 'Tomorrow'
                    ? AssignmentPriority.high
                    : AssignmentPriority.medium,
              ),
            ),
          const SizedBox(height: AppTokens.space12),
          const SectionHeader(title: 'Study planner'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.checklist_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Expanded(
                      child: Text(
                        'Study tasks',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    StatusBadge(
                      tone: BadgeTone.info,
                      label: '$remainingTasks left',
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  child: LinearProgressIndicator(
                    value: tasks.isEmpty
                        ? 0
                        : (tasks.length - remainingTasks) / tasks.length,
                    minHeight: 6,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.primary,
                  ),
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
          const SectionHeader(title: 'Upcoming assessments'),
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
          const SectionHeader(title: 'Productivity'),
          const SizedBox(height: AppTokens.space12),
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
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
                    Icon(
                      Icons.track_changes_outlined,
                      color: theme.colorScheme.primary,
                    ),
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
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          AppCard(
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
          const SectionHeader(title: 'Announcements'),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AnnouncementCard(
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
/// access.
class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppTokens.radiusHero),
      ),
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
                    color: scheme.onPrimaryContainer,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Semantics(
                  header: true,
                  child: Text(
                    'Good morning, ${DemoData.studentName.split(' ').first}',
                    style: AppTypography.display.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'B.Tech CSE · Section A',
                  style: AppTypography.body.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  '${DemoData.institutionName} · ${DemoData.academicYear}',
                  style: AppTypography.bodySmall.copyWith(
                    color: scheme.onPrimaryContainer,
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
                color: scheme.onPrimaryContainer,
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
        _QuickAction(
          icon: Icons.calendar_today_outlined,
          label: 'Schedule',
          onTap: () => context.go('/schedule'),
        ),
        const SizedBox(width: AppTokens.space12),
        _QuickAction(
          icon: Icons.checklist_outlined,
          label: 'Tasks',
          onTap: () => context.go('/tasks'),
        ),
        const SizedBox(width: AppTokens.space12),
        _QuickAction(
          icon: Icons.auto_awesome_outlined,
          label: 'AI Tutor',
          onTap: () => context.go('/ai'),
        ),
        const SizedBox(width: AppTokens.space12),
        _QuickAction(
          icon: Icons.notifications_outlined,
          label: 'Alerts',
          onTap: () => context.push('/notifications'),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppTokens.space12),
        semanticLabel: label,
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: AppTokens.space4),
            Text(
              label,
              style: AppTypography.caption,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
