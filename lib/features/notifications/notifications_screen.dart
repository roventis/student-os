import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/models/demo_models.dart';
import '../../core/providers/notifications_provider.dart';
import '../../core/providers/tasks_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import '../../shared/widgets/states.dart';

/// Notifications / announcements screen.
///
/// Demonstrates all three list states honestly:
/// - offline (Settings toggle on) → error state with Retry;
/// - online → announcement list, grouped by category;
/// - empty → empty state.
///
/// Wave 3b: tapping a row opens its detail screen (which marks it
/// read — the unread dot and semibold title clear). Category chips
/// filter within the categories enabled in Settings → Notifications;
/// a category switched off there is hidden here and in search. "Mark
/// all read" clears every unread dot. Read state is in-memory only in
/// Phase 1 and does not survive a restart.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _loading = true;
  bool _failed = false;

  /// Null = all categories. The chip set is the categories enabled in
  /// Settings; a chip for a disabled category is never offered.
  String? _tagFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = ref.read(offlineProvider);
    });
  }

  static IconData _iconForTag(String tag) {
    return switch (tag) {
      'Exams' => Icons.event_note_outlined,
      'Campus' => Icons.apartment_outlined,
      'Fees' => Icons.receipt_long_outlined,
      _ => Icons.notifications_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offline = ref.watch(offlineProvider);
    final prefs = ref.watch(notificationPrefsProvider);
    final enabledTags = DemoData.notificationTags
        .where((tag) => prefs[tag] != false)
        .toList();
    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background.
    return SurfaceScaffold(
      appBar: SurfaceAppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_email_read_outlined),
            tooltip: 'Mark all read',
            onPressed: () =>
                ref.read(readNotificationsProvider.notifier).markAllRead(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _load,
          ),
        ],
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DemoBanner(),
            const SizedBox(height: AppTokens.space16),
            if (!_loading && !_failed && !offline) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _TagChip(
                      label: 'All',
                      selected: _tagFilter == null,
                      onSelected: () => setState(() => _tagFilter = null),
                    ),
                    for (final tag in enabledTags)
                      _TagChip(
                        label: tag,
                        selected: _tagFilter == tag,
                        onSelected: () => setState(() => _tagFilter = tag),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space12),
            ],
            Expanded(
              child: _loading
                  ? const LoadingSkeleton(itemCount: 3)
                  : _failed || offline
                  ? ErrorState(
                      message: offline
                          ? 'You are offline (demo simulation). Turn '
                                'off “Simulate offline” in Settings, then '
                                'retry.'
                          : 'Could not load announcements. Check your '
                                'connection and try again.',
                      onRetry: _load,
                    )
                  : enabledTags.isEmpty
                  ? EmptyState(
                      icon: Icons.notifications_off_outlined,
                      title: 'Notifications are off',
                      message:
                          'Every notification category is switched off in '
                          'Settings. Turn a category back on to see its '
                          'announcements.',
                      actionLabel: 'Open settings',
                      onAction: () => context.push('/settings'),
                    )
                  : _announcementList(theme, enabledTags),
            ),
          ],
        ),
      ),
    );
  }

  Widget _announcementList(ThemeData theme, List<String> enabledTags) {
    final read = ref.watch(readNotificationsProvider);
    final all = DemoData.announcements;
    final visible = <(int, DemoAnnouncement)>[
      for (var i = 0; i < all.length; i++)
        if (enabledTags.contains(all[i].tag) &&
            (_tagFilter == null || all[i].tag == _tagFilter))
          (i, all[i]),
    ];
    if (visible.isEmpty) {
      final tag = _tagFilter;
      return EmptyState(
        icon: Icons.notifications_off_outlined,
        title: tag == null ? 'No announcements' : 'No $tag announcements',
        message: tag == null
            ? 'There are no announcements right now.'
            : 'There are no $tag announcements right now.',
        actionLabel: 'Show all',
        onAction: () => setState(() => _tagFilter = null),
      );
    }
    // Group by tag, keeping first-appearance order, then flatten to one
    // list: count line, then per group a header followed by its rows.
    final groups = <String, List<(int, DemoAnnouncement)>>{};
    for (final entry in visible) {
      groups.putIfAbsent(entry.$2.tag, () => []).add(entry);
    }
    final rows = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.space12),
        child: Text(
          '${visible.length} announcement${visible.length == 1 ? '' : 's'}',
          style: AppTypography.bodySmall.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ];
    for (final entry in groups.entries) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.space8),
          child: SectionHeader(title: entry.key),
        ),
      );
      for (final (index, a) in entry.value) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space12),
            child: SurfaceNotificationTile(
              title: a.title,
              body: a.body,
              timestamp: a.date,
              icon: _iconForTag(a.tag),
              isRead: read.contains(index),
              onTap: () => context.push('/notification/$index'),
            ),
          ),
        );
      }
    }
    return ListView.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) => rows[index],
    );
  }
}

/// One category filter chip (design system §D.8: selected =
/// primary-container fill + check icon; the row scrolls horizontally,
/// never shrinking labels).
class _TagChip extends StatelessWidget {
  const _TagChip({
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
