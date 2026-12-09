import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/academic_calc.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import 'dashboard_widgets.dart';

/// Parent dashboard: reassuring, clear and simple. Only the linked student
/// ([DemoData.studentName]) — no unrelated records. Linked-student profile,
/// attendance status, today's classes, upcoming exams, recent marks, fee
/// balance and announcements.
///
/// All values come from [DemoData] and are labelled demo by [DemoBanner].
/// Backend-enforced linkage arrives in Phase 9; Phase 1 shows one demo
/// linkage.
class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final pct = attendancePercentage(
      attended: DemoData.attendanceAttended,
      total: DemoData.attendanceTotal,
    );
    final marksSummary = DemoData.linkedStudentMarks
        .map((m) => '${m.subject} ${m.score} out of ${m.total}')
        .join(', ');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardHeader(
            eyebrow: 'Parent',
            title: 'Good morning, Parent',
            contextLine: 'Linked student · ${DemoData.institutionName}',
          ),
          const SizedBox(height: AppTokens.headerSpacing),
          const DemoBanner(),
          const SizedBox(height: AppTokens.headerSpacing),
          SurfaceProfileCard(
            name: DemoData.studentName,
            initials: 'AS',
            subtitle: 'B.Tech CSE · Section A\nAdmission no. RIT-2024-011',
            trailing: const SurfaceStatusBadge(
              tone: BadgeTone.success,
              label: 'On track',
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
                      Text('Attendance status', style: AppTypography.cardTitle),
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
                        'Above the 75% minimum — no action needed',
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
          Row(
            children: [
              Expanded(
                child: SurfaceStatTile(
                  icon: Icons.how_to_reg_outlined,
                  label: 'Attendance',
                  value:
                      '${DemoData.attendanceAttended}/'
                      '${DemoData.attendanceTotal}',
                  subtext: 'classes attended',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: SurfaceStatTile(
                  icon: Icons.payments_outlined,
                  label: 'Fee balance',
                  value: inr.format(DemoData.parentFeeBalance),
                  subtext: 'Due 15 Dec 2026',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SurfaceSectionHeader(title: "Today's classes"),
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
                isCurrent: i == 0,
              ),
            ),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Upcoming exams'),
          const SizedBox(height: AppTokens.space12),
          const SurfaceExamCountdownCard(),
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Recent marks'),
          const SizedBox(height: AppTokens.space12),
          SurfaceChartContainer(
            title: 'Marks by subject',
            subtitle: 'Marks out of 50 · Internal assessment 1 (demo data)',
            child: SurfaceBarChart(
              maxValue: 50,
              semanticSummary: 'Recent marks, marks out of 50: $marksSummary.',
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
          for (final mark in DemoData.linkedStudentMarks)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfacePanel(
                semanticLabel:
                    '${mark.subject}: ${mark.score} out of ${mark.total}, '
                    'grade ${letterGrade(mark.score / mark.total * 100)}',
                child: Row(
                  children: [
                    Expanded(
                      child: Text(mark.subject, style: AppTypography.cardTitle),
                    ),
                    Text(
                      '${mark.score}/${mark.total}',
                      style: AppTypography.label,
                    ),
                    const SizedBox(width: AppTokens.space8),
                    SurfaceStatusBadge(
                      tone: BadgeTone.neutral,
                      label: letterGrade(mark.score / mark.total * 100),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppTokens.sectionSpacing),
          SurfaceSectionHeader(
            title: 'Announcements',
            actionLabel: 'All',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppTokens.space12),
          for (final announcement in DemoData.announcements)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.listItemSpacing),
              child: SurfaceAnnouncementRow(
                title: announcement.title,
                body: announcement.body,
                date: announcement.date,
                category: announcement.tag,
                onTap: () => context.push('/notifications'),
              ),
            ),
          // Phase 1.8 wave 3a — communication actions (brief §6): the
          // real destinations a parent reaches for most — announcements,
          // the child's schedule, and their own profile. There is no
          // in-app messaging in Phase 1, so nothing here pretends to
          // send a message; messaging arrives with Phase 9.
          const SizedBox(height: AppTokens.sectionSpacing),
          const SurfaceSectionHeader(title: 'Quick actions'),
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
              const SizedBox(width: AppTokens.space12),
              SurfaceQuickActionTile(
                icon: Icons.person_outlined,
                label: 'Profile',
                onTap: () => context.go('/profile'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
