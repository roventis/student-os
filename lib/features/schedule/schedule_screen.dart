import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/models/demo_models.dart';
import '../../core/providers/schedule_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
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
///
/// The "now" comes from [scheduleNowProvider]: the device clock in
/// production, a fixed time in tests, so the "Now" state is
/// deterministic instead of depending on the wall-clock time.
///
/// Wave 3b: a subject filter row (chips) filters both views. Filtering
/// never hides the Daily/Weekly switch or the class rows' "Now" state;
/// a filter with no matches shows an empty state with a clear action.
///
/// Both views render surface surface timeline panels; the current class
/// gets a primary leading edge and a "Now" badge.
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  bool _weekly = false;

  /// Null = all subjects. The chip set is the whole weekly timetable's
  /// subjects, so switching views never changes the available filters.
  String? _subjectFilter;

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

  /// Weekday label for [now] ('Mon'..'Fri'), or null at the weekend.
  static String? _todayDay(DateTime now) {
    final weekday = now.weekday;
    if (weekday < 1 || weekday > 5) return null;
    return DemoData.weekDays[weekday - 1];
  }

  static bool _isNow(DemoClass cls, DateTime now) {
    int toMinutes(String hhmm) {
      final parts = hhmm.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    final current = now.hour * 60 + now.minute;
    return current >= toMinutes(cls.start) && current < toMinutes(cls.end);
  }

  List<String> get _subjects {
    final subjects = <String>{};
    for (final cls in DemoData.weeklyTimetable) {
      subjects.add(cls.subject);
    }
    return subjects.toList();
  }

  bool _matchesFilter(DemoClass cls) =>
      _subjectFilter == null || cls.subject == _subjectFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = ref.watch(scheduleNowProvider);
    final today = _todayDay(now);
    // Inside the app shell: transparent so the shell's surface background
    // shows through the surface panels.
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: SurfaceAppBar(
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
            const SizedBox(height: AppTokens.space12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _SubjectChip(
                    label: 'All subjects',
                    selected: _subjectFilter == null,
                    onSelected: () => setState(() => _subjectFilter = null),
                  ),
                  for (final subject in _subjects)
                    _SubjectChip(
                      label: subject,
                      selected: _subjectFilter == subject,
                      onSelected: () =>
                          setState(() => _subjectFilter = subject),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.space16),
            Expanded(
              child: _weekly
                  ? _weeklyView(theme, today, now)
                  : _dailyView(theme, now),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dailyView(ThemeData theme, DateTime now) {
    final classes = DemoData.todaysClasses.where(_matchesFilter).toList();
    if (classes.isEmpty) {
      return EmptyState(
        icon: Icons.event_available_outlined,
        title: _subjectFilter == null
            ? 'No classes today'
            : 'No $_subjectFilter today',
        message: _subjectFilter == null
            ? 'Nothing is scheduled for today. Enjoy the break.'
            : '$_subjectFilter has no class scheduled for today.',
        actionLabel: _subjectFilter == null ? null : 'Show all subjects',
        onAction: _subjectFilter == null
            ? null
            : () => setState(() => _subjectFilter = null),
      );
    }
    final nowClass = classes.where((cls) => _isNow(cls, now)).length;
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
                SurfaceStatusBadge(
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
          child: _SurfaceTimetableItem(
            startTime: cls.start,
            endTime: cls.end,
            subject: cls.subject,
            faculty: cls.faculty,
            room: cls.room,
            isCurrent: _isNow(cls, now),
            accent: subjectColor(context, cls.subject),
          ),
        );
      },
    );
  }

  /// Weekly view uses compact single-line rows (time, subject, room) so
  /// several days fit on screen at once; the daily view above is the
  /// full surface timeline row. Both use [subjectColor].
  Widget _weeklyView(ThemeData theme, String? today, DateTime now) {
    return ListView.builder(
      // Keyed so tests can scope scrolling to this list (the screen
      // also has a horizontal chip scroll view).
      key: const ValueKey('schedule-weekly-list'),
      itemCount: DemoData.weekDays.length,
      itemBuilder: (context, dayIndex) {
        final day = DemoData.weekDays[dayIndex];
        final classes = DemoData.weeklyTimetable
            .where((c) => c.day == day && _matchesFilter(c))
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
                    const SurfaceStatusBadge(
                      tone: BadgeTone.info,
                      label: 'Today',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              if (classes.isEmpty)
                Text(
                  _subjectFilter == null ? 'No classes' : 'No $_subjectFilter',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                ...classes.map((cls) {
                  final accent = subjectColor(context, cls.subject);
                  final isCurrent = isToday && _isNow(cls, now);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space8),
                    child: SurfacePanel(
                      semanticLabel: isCurrent
                          ? 'Now: ${cls.subject}, ${cls.start} to '
                                '${cls.end}, ${cls.faculty}, ${cls.room}'
                          : '${cls.subject}, ${cls.start} to ${cls.end}, '
                                '${cls.faculty}, ${cls.room}',
                      // Wave 4: below 300dp of panel width AND scaled-up
                      // text, the side-by-side time ("09:00 – 10:00") +
                      // subject row overflows by ~27px at 320dp / 1.5x
                      // text (the time text has no flex). The time moves
                      // above the subject instead — same pattern as the
                      // wave-3b assignment-row fix. At 1.0x/1.3x the row
                      // keeps its designed side-by-side layout.
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final scaled = MediaQuery.textScalerOf(
                            context,
                          ).scale(1.0);
                          final timeText = Flexible(
                            child: Text(
                              '${cls.start} – ${cls.end}',
                              style: AppTypography.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                          final subjectText = Text(
                            '${cls.subject} · ${cls.room}',
                            style: AppTypography.body,
                            overflow: TextOverflow.ellipsis,
                          );
                          if (constraints.maxWidth >= 300 || scaled <= 1.3) {
                            return Row(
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
                                timeText,
                                const SizedBox(width: AppTokens.space12),
                                Expanded(child: subjectText),
                                if (isCurrent) ...[
                                  const SizedBox(width: AppTokens.space8),
                                  const SurfaceStatusBadge(
                                    tone: BadgeTone.info,
                                    label: 'Now',
                                  ),
                                ],
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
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
                                  timeText,
                                  if (isCurrent) ...[
                                    const SizedBox(width: AppTokens.space8),
                                    const SurfaceStatusBadge(
                                      tone: BadgeTone.info,
                                      label: 'Now',
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: AppTokens.space4),
                              subjectText,
                            ],
                          );
                        },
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

/// One subject filter chip. Selected = primary-container fill + check
/// icon (design system §D.8); the chip wraps in a horizontal scroll
/// row, never shrinking its label.
class _SubjectChip extends StatelessWidget {
  const _SubjectChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppTokens.space8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

/// One timetable row on surface surface: time block, subject, faculty and
/// room. The [isCurrent] class gets a primary leading edge and a "Now"
/// badge; [accent] is the screen's subject colour.
class _SurfaceTimetableItem extends StatelessWidget {
  const _SurfaceTimetableItem({
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.faculty,
    required this.room,
    this.isCurrent = false,
    this.accent,
  });

  final String startTime;
  final String endTime;
  final String subject;
  final String faculty;
  final String room;
  final bool isCurrent;

  /// Subject colour from the owning screen's single subject→colour map.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = accent ?? theme.colorScheme.primary;
    return SurfacePanel(
      semanticLabel: isCurrent
          ? 'Now: $subject, $startTime to $endTime, $faculty, $room'
          : '$subject, $startTime to $endTime, $faculty, $room',
      child: Row(
        children: [
          if (isCurrent)
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              ),
            ),
          if (isCurrent) const SizedBox(width: AppTokens.space12),
          SizedBox(
            width: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time in onSurface: the subject colour lives on the dot
                // (and the "Now" edge) — primary body text on surface would
                // fall below 4.5:1 in dark mode (see DESIGN_SYSTEM §1e).
                Text(startTime, style: AppTypography.label),
                Text(
                  endTime,
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (accent != null) ...[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                    ],
                    Expanded(
                      child: Text(subject, style: AppTypography.cardTitle),
                    ),
                    if (isCurrent)
                      const SurfaceStatusBadge(
                        tone: BadgeTone.info,
                        label: 'Now',
                      ),
                  ],
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  '$faculty · $room',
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
}
