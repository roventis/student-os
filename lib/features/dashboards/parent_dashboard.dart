import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/academic_calc.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/metric_card.dart';
import '../../shared/widgets/page_header.dart';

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

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            eyebrow: 'Parent',
            title: 'Good morning, Parent',
            subtitle: 'Linked student · ${DemoData.institutionName}',
            trailing: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              onPressed: () => context.push('/notifications'),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          const DemoBanner(),
          const SizedBox(height: AppTokens.space16),
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    'AS',
                    style: AppTypography.cardTitle.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DemoData.studentName,
                        style: AppTypography.cardTitle,
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        'B.Tech CSE · Section A',
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Admission no. RIT-2024-011',
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusBadge(tone: BadgeTone.success, label: 'On track'),
              ],
            ),
          ),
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
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Attendance',
                  value: '${pct.toStringAsFixed(0)}%',
                  icon: Icons.how_to_reg_outlined,
                  subtext:
                      '${DemoData.attendanceAttended}/'
                      '${DemoData.attendanceTotal} classes',
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: 'Fee balance',
                  value: inr.format(DemoData.parentFeeBalance),
                  icon: Icons.payments_outlined,
                  subtext: 'Due 15 Dec 2026',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SectionHeader(title: "Today's classes"),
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
          const SectionHeader(title: 'Upcoming exams'),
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
          const SectionHeader(title: 'Recent marks'),
          const SizedBox(height: AppTokens.space12),
          for (final mark in DemoData.linkedStudentMarks)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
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
                    Chip(
                      label: Text(letterGrade(mark.score / mark.total * 100)),
                      visualDensity: VisualDensity.compact,
                    ),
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
        ],
      ),
    );
  }
}
