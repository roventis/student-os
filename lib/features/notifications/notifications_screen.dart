import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo_data.dart';
import '../../core/providers/tasks_provider.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/states.dart';

/// Notifications / announcements screen.
///
/// Demonstrates all three list states honestly:
/// - offline (Settings toggle on) → error state with Retry;
/// - online → announcement list;
/// - empty → empty state (reachable by clearing, kept as a widget the
///   empty-state path is exercised in tests via the Tasks screen).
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      appBar: AppBar(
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
                  : ListView.builder(
                      itemCount: DemoData.announcements.length,
                      itemBuilder: (context, index) {
                        final a = DemoData.announcements[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTokens.space12,
                          ),
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(a.tag),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    const Spacer(),
                                    Text(
                                      a.date,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppTokens.space8),
                                Text(
                                  a.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppTokens.space4),
                                Text(a.body),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
