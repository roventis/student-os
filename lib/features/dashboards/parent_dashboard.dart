import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/academic_calc.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';

/// Parent dashboard: the linked student's card, attendance, fee balance,
/// recent marks and announcements. Parents see only the linked student —
/// enforced by the backend in Phase 9; Phase 1 shows one demo linkage.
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
          Text(
            'Good morning, Parent',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            'Linked student · ${DemoData.institutionName}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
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
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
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
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'B.Tech CSE · Section A',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Admission no. RIT-2024-011',
                        style: theme.textTheme.bodySmall?.copyWith(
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
                child: StatCard(
                  label: 'Attendance',
                  value: '${pct.toStringAsFixed(0)}%',
                  icon: Icons.how_to_reg_outlined,
                  subtext:
                      '${DemoData.attendanceAttended}/'
                      '${DemoData.attendanceTotal} classes',
                  accent: AppTokens.success,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: StatCard(
                  label: 'Fee balance',
                  value: inr.format(DemoData.parentFeeBalance),
                  icon: Icons.payments_outlined,
                  subtext: 'Due 15 Dec 2026',
                  accent: AppTokens.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space24),
          const SectionHeader(title: 'Recent marks'),
          const SizedBox(height: AppTokens.space12),
          ...DemoData.linkedStudentMarks.map(
            (mark) => Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        mark.subject,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${mark.score}/${mark.total}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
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
          ),
          const SizedBox(height: AppTokens.space12),
          SectionHeader(
            title: 'Announcements',
            actionLabel: 'All',
            onAction: () => context.push('/notifications'),
          ),
          const SizedBox(height: AppTokens.space12),
          ...DemoData.announcements.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
                onTap: () => context.push('/notifications'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      '${a.tag} · ${a.date}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
