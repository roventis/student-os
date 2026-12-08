import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/models/demo_models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/states.dart';

/// Timetable with a Daily / Weekly toggle. Daily shows today's classes;
/// weekly groups the demo timetable by weekday.
///
/// ONE subject→colour mapping ([subjectColor]) is used by both views, so a
/// subject always carries the same colour. Colours are theme roles or the
/// 4.5:1-safe semantic text colours from [AppTokens], so they stay
/// legible in light and dark themes. The "Now" class is worked out from
/// the device clock against the demo times; the current weekday is
/// highlighted in the weekly view.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _weekly = false;

  /// The single subject→colour map for this screen. Labs share their
  /// subject's colour.
  static Color subjectColor(BuildContext context, String subject) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final base = subject.replaceAll(' Lab', '');
    return switch (base) {
      'Data Structures' => theme.colorScheme.primary,
      'Database Systems' => theme.colorScheme.secondary,
      'Operating Systems' => theme.colorScheme.tertiary,
      'Mathematics IV' =>
        isLight ? AppTokens.successTextLight : AppTokens.successTextDark,
      'Computer Networks' =>
        isLight ? AppTokens.infoTextLight : AppTokens.infoTextDark,
      _ => theme.colorScheme.primary,
    };
  }

  /// Weekday label for today ('Mon'..'Fri'), or null at the weekend.
  static String? get _todayDay {
    final weekday = DateTime.now().weekday;
    if (weekday < 1 || weekday > 5) return null;
    return DemoData.weekDays[weekday - 1];
  }

  static bool _isNow(DemoClass cls) {
    int toMinutes(String hhmm) {
      final parts = hhmm.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    final now = DateTime.now();
    final current = now.hour * 60 + now.minute;
    return current >= toMinutes(cls.start) && current < toMinutes(cls.end);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = _todayDay;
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
            Expanded(
              child: _weekly ? _weeklyView(theme, today) : _dailyView(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dailyView(ThemeData theme) {
    final classes = DemoData.todaysClasses;
    if (classes.isEmpty) {
      return const EmptyState(
        icon: Icons.event_available_outlined,
        title: 'No classes today',
        message: 'Nothing is scheduled for today. Enjoy the break.',
      );
    }
    final nowClass = classes.where(_isNow).length;
    return ListView.builder(
      itemCount: classes.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Today', style: AppTypography.sectionTitle),
                  ),
                ),
                StatusBadge(
                  tone: nowClass > 0 ? BadgeTone.info : BadgeTone.neutral,
                  label: nowClass > 0
                      ? 'Class in session'
                      : '${classes.length} classes',
                ),
              ],
            ),
          );
        }
        final cls = classes[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.space12),
          child: TimetableItem(
            startTime: cls.start,
            endTime: cls.end,
            subject: cls.subject,
            faculty: cls.faculty,
            room: cls.room,
            isCurrent: _isNow(cls),
            accent: subjectColor(context, cls.subject),
          ),
        );
      },
    );
  }

  /// Weekly view uses compact single-line rows (time, subject, room) so
  /// several days fit on screen at once; the daily view above is the
  /// full [TimetableItem] timeline. Both use [subjectColor].
  Widget _weeklyView(ThemeData theme, String? today) {
    return ListView.builder(
      itemCount: DemoData.weekDays.length,
      itemBuilder: (context, dayIndex) {
        final day = DemoData.weekDays[dayIndex];
        final classes = DemoData.weeklyTimetable
            .where((c) => c.day == day)
            .toList();
        final isToday = day == today;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Semantics(
                    header: true,
                    child: Text(day, style: AppTypography.sectionTitle),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  Text(
                    '${classes.length} classes',
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: AppTokens.space8),
                    const StatusBadge(tone: BadgeTone.info, label: 'Today'),
                  ],
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              if (classes.isEmpty)
                Text(
                  'No classes',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                ...classes.map((cls) {
                  final accent = subjectColor(context, cls.subject);
                  final isCurrent = isToday && _isNow(cls);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space8),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space12,
                        vertical: AppTokens.space12,
                      ),
                      semanticLabel: isCurrent
                          ? 'Now: ${cls.subject}, ${cls.start} to '
                                '${cls.end}, ${cls.faculty}, ${cls.room}'
                          : '${cls.subject}, ${cls.start} to ${cls.end}, '
                                '${cls.faculty}, ${cls.room}',
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppTokens.space12),
                          Text(
                            '${cls.start} – ${cls.end}',
                            style: AppTypography.label.copyWith(color: accent),
                          ),
                          const SizedBox(width: AppTokens.space12),
                          Expanded(
                            child: Text(
                              '${cls.subject} · ${cls.room}',
                              style: AppTypography.body,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: AppTokens.space8),
                            const StatusBadge(
                              tone: BadgeTone.info,
                              label: 'Now',
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
