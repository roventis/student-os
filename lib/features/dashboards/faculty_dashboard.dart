import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';

/// Faculty dashboard: today's classes with a fast attendance-marking
/// shortcut, pending evaluations, assignments to review and class
/// performance.
class FacultyDashboard extends StatelessWidget {
  const FacultyDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Good morning, ${DemoData.facultyName}',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            'Computer Science · ${DemoData.academicYear}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          const DemoBanner(),
          const SizedBox(height: AppTokens.space16),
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
          const SectionHeader(title: "Today's classes"),
          const SizedBox(height: AppTokens.space12),
          ...DemoData.todaysClasses.map(
            (cls) => Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cls.subject,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${cls.start} – ${cls.end} · ${cls.room}',
                            style: theme.textTheme.bodySmall?.copyWith(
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
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      'Avg ${DemoData.classAverage.toStringAsFixed(1)}%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radiusXL),
                  child: LinearProgressIndicator(
                    value: DemoData.classAverage / 100,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'Based on internal assessment 1 (demo data). Full analytics '
                  'arrive in Phase 10.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Detailed class reports arrive in Phase 10.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bar_chart_outlined, size: 18),
                  label: const Text('View class report'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
