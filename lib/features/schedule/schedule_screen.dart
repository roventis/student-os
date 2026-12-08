import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';

/// Timetable with a Daily / Weekly toggle. Daily shows today's classes;
/// weekly groups the demo timetable by weekday.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
            tooltip: 'Notifications',
          ),
        ],
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DemoBanner(),
            const SizedBox(height: AppTokens.space16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Daily')),
                ButtonSegment(value: true, label: Text('Weekly')),
              ],
              selected: {_weekly},
              onSelectionChanged: (selection) {
                setState(() => _weekly = selection.first);
              },
            ),
            const SizedBox(height: AppTokens.space16),
            Expanded(child: _weekly ? _weeklyView(theme) : _dailyView(theme)),
          ],
        ),
      ),
    );
  }

  Widget _dailyView(ThemeData theme) {
    return ListView.builder(
      itemCount: DemoData.todaysClasses.length,
      itemBuilder: (context, index) {
        final cls = DemoData.todaysClasses[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.space12),
          child: AppCard(
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cls.start,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      cls.end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppTokens.space16),
                Container(
                  width: 4,
                  height: 48,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppTokens.space16),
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
                        '${cls.faculty} · Room ${cls.room}',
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
        );
      },
    );
  }

  Widget _weeklyView(ThemeData theme) {
    return ListView.builder(
      itemCount: DemoData.weekDays.length,
      itemBuilder: (context, dayIndex) {
        final day = DemoData.weekDays[dayIndex];
        final classes = DemoData.weeklyTimetable
            .where((c) => c.day == day)
            .toList();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                day,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              ...classes.map(
                (cls) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space8),
                  child: AppCard(
                    child: Row(
                      children: [
                        Text(
                          '${cls.start} – ${cls.end}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppTokens.space12),
                        Expanded(
                          child: Text(
                            '${cls.subject} · ${cls.room}',
                            style: theme.textTheme.bodyMedium,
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
      },
    );
  }
}
