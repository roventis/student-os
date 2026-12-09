import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/providers/notifications_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/states.dart';
import '../../shared/widgets/surface/surface.dart';

/// Announcement detail: the full title, body, tag and date of one
/// announcement from [DemoData.announcements].
///
/// Opening the detail marks the announcement read (see
/// [readNotificationsProvider]) — the unread dot and semibold title
/// clear in the list. Read state is in-memory only in Phase 1, so it
/// does not survive a restart.
class NotificationDetailScreen extends ConsumerStatefulWidget {
  const NotificationDetailScreen({super.key, required this.index});

  final int index;

  @override
  ConsumerState<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState
    extends ConsumerState<NotificationDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Marking read mutates a provider, which Riverpod forbids during
    // build/initState — defer it to after the first frame.
    if (widget.index >= 0 && widget.index < DemoData.announcements.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(readNotificationsProvider.notifier).markRead(widget.index);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final announcements = DemoData.announcements;
    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background.
    return SurfaceScaffold(
      appBar: const SurfaceAppBar(title: Text('Announcement')),
      body: ResponsiveBody(
        child: widget.index < 0 || widget.index >= announcements.length
            ? ErrorState(
                message: 'This announcement no longer exists.',
                onRetry: () => context.pop(),
              )
            : _DetailBody(
                title: announcements[widget.index].title,
                body: announcements[widget.index].body,
                tag: announcements[widget.index].tag,
                date: announcements[widget.index].date,
                theme: theme,
              ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.title,
    required this.body,
    required this.tag,
    required this.date,
    required this.theme,
  });

  final String title;
  final String body;
  final String tag;
  final String date;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DemoBanner(),
          const SizedBox(height: AppTokens.space16),
          SurfaceStatusBadge(tone: BadgeTone.info, label: tag),
          const SizedBox(height: AppTokens.space12),
          Semantics(
            header: true,
            child: Text(title, style: AppTypography.pageTitle),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            date,
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          SurfaceCard(child: Text(body, style: AppTypography.body)),
          const SizedBox(height: AppTokens.space16),
          Text(
            'Demo announcement — real announcements arrive with the '
            'Phase 2 backend.',
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
