import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo_data.dart';
import '../../core/models/demo_models.dart';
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
/// Read/unread is display-only in Phase 1: there is no mark-read
/// behaviour yet, so every announcement renders with its unread dot and
/// semibold title. Tapping a row does nothing — the tiles carry no
/// decorative action.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _loading = true;
  bool _failed = false;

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
    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background.
    return SurfaceScaffold(
      appBar: SurfaceAppBar(
        title: const Text('Notifications'),
        actions: [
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
                  : _announcementList(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _announcementList(ThemeData theme) {
    final announcements = DemoData.announcements;
    if (announcements.isEmpty) {
      return const EmptyState(
        icon: Icons.notifications_off_outlined,
        title: 'No notifications',
        message: 'There are no announcements right now. Check back later.',
      );
    }
    // Group by tag, keeping first-appearance order, then flatten to one
    // list: count line, then per group a header followed by its rows.
    final groups = <String, List<DemoAnnouncement>>{};
    for (final a in announcements) {
      groups.putIfAbsent(a.tag, () => []).add(a);
    }
    final rows = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.space12),
        child: Text(
          '${announcements.length} announcements',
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
      for (final a in entry.value) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space12),
            child: SurfaceNotificationTile(
              title: a.title,
              body: a.body,
              timestamp: a.date,
              icon: _iconForTag(a.tag),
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
