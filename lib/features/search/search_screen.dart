import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/models/demo_models.dart';
import '../../core/models/user_role.dart';
import '../../core/providers/notifications_provider.dart';
import '../../core/providers/role_provider.dart';
import '../../core/providers/search_history_provider.dart';
import '../../core/providers/tasks_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/states.dart';
import '../../shared/widgets/surface/surface.dart';

/// Global search over local demo content.
///
/// Searches classes (weekly timetable, de-duplicated by subject),
/// the user's tasks, announcements and — for the faculty role only —
/// the Section A student roster. Results are grouped by category.
/// Nothing leaves the device: there is no backend index in Phase 1.
///
/// Recent searches (last 8, most recent first) are stored locally via
/// [searchHistoryProvider] and shown while the query is empty, with a
/// Clear action. Tapping a result navigates to the screen that owns it
/// (schedule / tasks / notification detail / attendance marking) and
/// records the query as recent.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

enum _ResultKind { classResult, task, announcement, person }

class _SearchResult {
  const _SearchResult({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });

  final _ResultKind kind;
  final String title;
  final String subtitle;
  final IconData icon;

  /// Route the result opens. For announcements this is the detail
  /// route (`/notification/<index>`); for people it is the attendance
  /// screen, where the student can be found on the roster.
  final String route;
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    setState(() => _query = value.trim());
  }

  Future<void> _submit() async {
    if (_query.isEmpty) return;
    await ref.read(searchHistoryProvider.notifier).add(_query);
  }

  Future<void> _openResult(_SearchResult result) async {
    await _submit();
    if (!mounted) return;
    // Shell destinations (/schedule, /tasks, …) must be reached with
    // `go`, not `push`: the shell is already in the stack below this
    // top-level route, and pushing a second shell page for the same
    // branch trips the Navigator's duplicate-page-key assertion.
    // Standalone routes (/notification/:index, /attendance-mark) keep
    // `push`, so Back returns to the search results.
    if (result.route == '/schedule' || result.route == '/tasks') {
      context.go(result.route);
    } else {
      context.push(result.route);
    }
  }

  /// Classes de-duplicated by subject: the same subject taught on
  /// several days is one result, with its days listed.
  List<_SearchResult> _classResults(String query) {
    final bySubject = <String, List<DemoClass>>{};
    for (final cls in DemoData.weeklyTimetable) {
      bySubject.putIfAbsent(cls.subject, () => []).add(cls);
    }
    final results = <_SearchResult>[];
    for (final entry in bySubject.entries) {
      final first = entry.value.first;
      final days = entry.value.map((c) => c.day).join(' · ');
      final haystack = '${first.subject} ${first.faculty} ${first.room} $days'
          .toLowerCase();
      if (!haystack.contains(query)) continue;
      results.add(
        _SearchResult(
          kind: _ResultKind.classResult,
          title: first.subject,
          subtitle: '${first.faculty} · ${first.room} · $days',
          icon: Icons.calendar_today_outlined,
          route: '/schedule',
        ),
      );
    }
    return results;
  }

  List<_SearchResult> _taskResults(String query, List<DemoTaskItem> tasks) {
    return [
      for (final task in tasks)
        if (task.title.toLowerCase().contains(query))
          _SearchResult(
            kind: _ResultKind.task,
            title: task.title,
            subtitle: task.done ? 'Done' : 'Pending',
            icon: Icons.check_circle_outlined,
            route: '/tasks',
          ),
    ];
  }

  List<_SearchResult> _announcementResults(String query) {
    final enabled = ref.read(notificationPrefsProvider);
    final results = <_SearchResult>[];
    for (var i = 0; i < DemoData.announcements.length; i++) {
      final a = DemoData.announcements[i];
      // A category switched off in Settings is not searchable either:
      // the list and the search agree on what is visible.
      if (enabled[a.tag] == false) continue;
      final haystack = '${a.title} ${a.body} ${a.tag}'.toLowerCase();
      if (!haystack.contains(query)) continue;
      results.add(
        _SearchResult(
          kind: _ResultKind.announcement,
          title: a.title,
          subtitle: '${a.tag} · ${a.date}',
          icon: Icons.notifications_outlined,
          route: '/notification/$i',
        ),
      );
    }
    return results;
  }

  List<_SearchResult> _peopleResults(String query) {
    return [
      for (final student in DemoData.classStudents)
        if ('${student.name} ${student.admissionNo}'.toLowerCase().contains(
          query,
        ))
          _SearchResult(
            kind: _ResultKind.person,
            title: student.name,
            subtitle:
                '${student.admissionNo} · ${student.course} · '
                'Section ${student.section}',
            icon: Icons.person_outline,
            route: '/attendance-mark',
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider);
    final tasks = ref.watch(tasksProvider);
    final recents = ref.watch(searchHistoryProvider);
    final query = _query.toLowerCase();
    final showPeople = role == UserRole.faculty;

    final groups = <String, List<_SearchResult>>{};
    if (query.isNotEmpty) {
      final classes = _classResults(query);
      if (classes.isNotEmpty) groups['Classes'] = classes;
      final taskResults = _taskResults(query, tasks);
      if (taskResults.isNotEmpty) groups['Tasks'] = taskResults;
      final announcementResults = _announcementResults(query);
      if (announcementResults.isNotEmpty) {
        groups['Announcements'] = announcementResults;
      }
      if (showPeople) {
        final people = _peopleResults(query);
        if (people.isNotEmpty) groups['People'] = people;
      }
    }
    final totalResults = groups.values.fold<int>(
      0,
      (sum, list) => sum + list.length,
    );

    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background.
    return SurfaceScaffold(
      appBar: const SurfaceAppBar(title: Text('Search')),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SurfaceSearchField(
              controller: _controller,
              hintText: 'Search classes, tasks, announcements…',
              autofocus: true,
              onChanged: _setQuery,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppTokens.space16),
            Expanded(
              child: query.isEmpty
                  ? _EmptyQueryView(
                      recents: recents,
                      onRecentTap: (recent) {
                        _controller.text = recent;
                        _setQuery(recent);
                      },
                      onClearRecents: () =>
                          ref.read(searchHistoryProvider.notifier).clear(),
                    )
                  : totalResults == 0
                  ? EmptyState(
                      icon: Icons.search_off_outlined,
                      title: 'No results for "$_query"',
                      message:
                          'Try a class, task, announcement or student name.',
                      actionLabel: 'Clear search',
                      onAction: () {
                        _controller.clear();
                        _setQuery('');
                      },
                    )
                  : _ResultsList(groups: groups, onOpen: _openResult),
            ),
            const SizedBox(height: AppTokens.space8),
            const DemoBanner(),
          ],
        ),
      ),
    );
  }
}

/// What the screen shows before any query: recent searches (when any)
/// and suggestion chips for the searchable content.
class _EmptyQueryView extends StatelessWidget {
  const _EmptyQueryView({
    required this.recents,
    required this.onRecentTap,
    required this.onClearRecents,
  });

  final List<String> recents;
  final ValueChanged<String> onRecentTap;
  final VoidCallback onClearRecents;

  static const _suggestions = [
    'Data Structures',
    'Mid-term',
    'Fee installment',
    'Revise binary trees',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        if (recents.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Recent searches',
                    style: AppTypography.sectionTitle,
                  ),
                ),
              ),
              TextButton(onPressed: onClearRecents, child: const Text('Clear')),
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          for (final recent in recents)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space8),
              child: SurfacePanel(
                onTap: () => onRecentTap(recent),
                semanticLabel: 'Search again for $recent',
                child: Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(child: Text(recent, style: AppTypography.body)),
                    Icon(
                      Icons.north_west,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppTokens.space16),
        ],
        Semantics(
          header: true,
          child: Text('Try searching for', style: AppTypography.sectionTitle),
        ),
        const SizedBox(height: AppTokens.space8),
        Wrap(
          spacing: AppTokens.space8,
          runSpacing: AppTokens.space8,
          children: [
            for (final suggestion in _suggestions)
              ActionChip(
                label: Text(suggestion),
                onPressed: () => onRecentTap(suggestion),
              ),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          'Search covers your classes, tasks and announcements — all '
          'demo content, on this device only.',
          style: AppTypography.bodySmall.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.groups, required this.onOpen});

  final Map<String, List<_SearchResult>> groups;
  final ValueChanged<_SearchResult> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = groups.values.fold<int>(0, (sum, l) => sum + l.length);
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppTokens.space12),
          child: Text(
            '$total result${total == 1 ? '' : 's'}',
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final entry in groups.entries) ...[
          Semantics(
            header: true,
            child: Text(entry.key, style: AppTypography.sectionTitle),
          ),
          const SizedBox(height: AppTokens.space8),
          for (final result in entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SurfacePanel(
                onTap: () => onOpen(result),
                semanticLabel:
                    '${entry.key}: ${result.title}, ${result.subtitle}',
                child: Row(
                  children: [
                    Container(
                      width: AppTokens.minTouchTarget,
                      height: AppTokens.minTouchTarget,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppTokens.radiusS),
                      ),
                      child: Icon(
                        result.icon,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(result.title, style: AppTypography.cardTitle),
                          const SizedBox(height: AppTokens.space4),
                          Text(
                            result.subtitle,
                            style: AppTypography.bodySmall.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppTokens.space12),
        ],
      ],
    );
  }
}
