import 'package:flutter/material.dart';

import '../../core/demo_data.dart';
import '../../core/models/demo_models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import '../../shared/widgets/states.dart';

/// Fast attendance marking for faculty (Phase 4 scope, local-only in
/// Phase 1). Tapping a class opens its student list; each student toggles
/// Present/Absent; Save confirms locally. Nothing is sent to a server yet —
/// official attendance is never overwritten by stale offline data.
///
/// One-handed marking: big Present/Absent segmented toggles, a live
/// present count, and Mark-all shortcuts above the list. Class and student
/// rows are surface surface panels; the Save button stays pinned while the
/// (short) student list scrolls above it.
///
/// Wave 3b: the student list gains a name search field and a
/// present/absent filter, so a long roster stays manageable. The filter
/// never hides the mark-all shortcuts or the Save button; a search with
/// no matches shows an empty state with a clear action.
class AttendanceMarkingScreen extends StatefulWidget {
  const AttendanceMarkingScreen({super.key});

  @override
  State<AttendanceMarkingScreen> createState() =>
      _AttendanceMarkingScreenState();
}

enum _StudentFilter { all, present, absent }

extension on _StudentFilter {
  String get label => switch (this) {
    _StudentFilter.all => 'All students',
    _StudentFilter.present => 'Present only',
    _StudentFilter.absent => 'Absent only',
  };
}

class _AttendanceMarkingScreenState extends State<AttendanceMarkingScreen> {
  String? _selectedClass;
  final Map<String, bool> _present = {
    for (final s in DemoData.classStudents) s.admissionNo: true,
  };
  final _searchController = TextEditingController();
  String _search = '';
  _StudentFilter _filter = _StudentFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _presentCount => _present.values.where((v) => v).length;

  void _markAll(bool present) {
    setState(() {
      for (final key in _present.keys) {
        _present[key] = present;
      }
    });
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  List<DemoStudent> get _visibleStudents {
    final query = _search.toLowerCase();
    return DemoData.classStudents.where((student) {
      final isPresent = _present[student.admissionNo] ?? true;
      final matchesFilter = switch (_filter) {
        _StudentFilter.all => true,
        _StudentFilter.present => isPresent,
        _StudentFilter.absent => !isPresent,
      };
      final matchesSearch =
          query.isEmpty ||
          '${student.name} ${student.admissionNo}'.toLowerCase().contains(
            query,
          );
      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background. Save stays pinned and reachable
    // while the (short) student list scrolls above it.
    return SurfaceScaffold(
      appBar: const SurfaceAppBar(title: Text('Mark attendance')),
      bottomNavigationBar: _selectedClass == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space16,
                  AppTokens.space8,
                  AppTokens.space16,
                  AppTokens.space16,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Attendance saved locally (demo): '
                            '$_presentCount/${DemoData.classStudents.length} '
                            'present in $_selectedClass. Syncs to the server '
                            'in Phase 2.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Save attendance'),
                  ),
                ),
              ),
            ),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBanner(),
              const SizedBox(height: AppTokens.space16),
              Semantics(
                header: true,
                child: Text('Pick a class', style: AppTypography.sectionTitle),
              ),
              const SizedBox(height: AppTokens.space8),
              ...DemoData.todaysClasses.map((cls) {
                final isSelected = _selectedClass == cls.subject;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space8),
                  child: SurfacePanel(
                    onTap: () => setState(() {
                      _selectedClass = cls.subject;
                    }),
                    semanticLabel:
                        '${cls.subject}, ${cls.start} to ${cls.end}, '
                        '${cls.room}',
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(cls.subject, style: AppTypography.cardTitle),
                              const SizedBox(height: AppTokens.space4),
                              Text(
                                '${cls.start} – ${cls.end} · ${cls.room} · '
                                '${cls.faculty}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppTokens.space12),
                        if (isSelected)
                          const SurfaceStatusBadge(
                            tone: BadgeTone.info,
                            label: 'Selected',
                          )
                        else
                          RadioGroup<String>(
                            groupValue: _selectedClass,
                            onChanged: (value) => setState(() {
                              _selectedClass = value;
                            }),
                            child: Radio<String>(value: cls.subject),
                          ),
                      ],
                    ),
                  ),
                );
              }),
              if (_selectedClass != null) ...[
                const SizedBox(height: AppTokens.space16),
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          '$_selectedClass · ${DemoData.classStudents.length} students',
                          style: AppTypography.sectionTitle,
                        ),
                      ),
                    ),
                    SurfaceStatusBadge(
                      tone: BadgeTone.success,
                      label: '$_presentCount present',
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                // Wave 4: a Row overflowed here by ~340px at 320dp /
                // 1.5x text ("Mark all:" + two TextButtons, none flexed)
                // — and by ~75px in Roboto at the same size, so this
                // is a real overflow, not a test-font artifact. A Wrap
                // lets the buttons flow under the label when narrow.
                Wrap(
                  spacing: AppTokens.space8,
                  runSpacing: AppTokens.space4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Mark all:',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _markAll(true),
                      child: const Text('All present'),
                    ),
                    TextButton(
                      onPressed: () => _markAll(false),
                      child: const Text('All absent'),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space8),
                SurfaceSearchField(
                  controller: _searchController,
                  hintText: 'Search students by name or admission no.',
                  onChanged: (value) => setState(() => _search = value.trim()),
                ),
                const SizedBox(height: AppTokens.space8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final option in _StudentFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(
                            right: AppTokens.space8,
                          ),
                          child: FilterChip(
                            label: Text(option.label),
                            selected: _filter == option,
                            onSelected: (_) => setState(() => _filter = option),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                // Six students: a plain Column is fine (no lazy list needed)
                // and keeps the whole screen scrollable instead of nesting
                // a ListView inside an Expanded Column.
                ..._visibleStudents.map((student) {
                  final isPresent = _present[student.admissionNo] ?? true;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space8),
                    child: SurfacePanel(
                      semanticLabel:
                          '${student.name}, ${student.admissionNo}, '
                          '${isPresent ? 'present' : 'absent'}',
                      // Wave 4: the Present/Absent SegmentedButton is
                      // too wide to sit beside the name at 320dp / 1.5x
                      // text (overflowed by 159px; the Phase 1.6 audit
                      // already recorded a 44-48px test-font overflow at
                      // 360dp). Below 300dp of panel width, or whenever
                      // text is scaled past 1.2x, the control goes
                      // vertical under the name instead of beside it.
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final scaled = MediaQuery.textScalerOf(
                            context,
                          ).scale(1.0);
                          final narrow =
                              constraints.maxWidth < 300 || scaled > 1.2;
                          final avatar = CircleAvatar(
                            radius: 20,
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Text(
                              _initials(student.name),
                              style: AppTypography.cardTitle.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          );
                          final nameColumn = Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  style: AppTypography.cardTitle,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  student.admissionNo,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                          final segmented = SegmentedButton<bool>(
                            direction: narrow ? Axis.vertical : Axis.horizontal,
                            segments: const [
                              ButtonSegment(
                                value: true,
                                label: Text('Present'),
                              ),
                              ButtonSegment(
                                value: false,
                                label: Text('Absent'),
                              ),
                            ],
                            selected: {isPresent},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _present[student.admissionNo] = selection.first;
                              });
                            },
                          );
                          if (!narrow) {
                            return Row(
                              children: [
                                avatar,
                                const SizedBox(width: AppTokens.space12),
                                nameColumn,
                                const SizedBox(width: AppTokens.space8),
                                segmented,
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  avatar,
                                  const SizedBox(width: AppTokens.space12),
                                  nameColumn,
                                ],
                              ),
                              const SizedBox(height: AppTokens.space8),
                              SizedBox(
                                width: double.infinity,
                                child: segmented,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                }),
                if (_visibleStudents.isEmpty)
                  EmptyState(
                    icon: Icons.search_off_outlined,
                    title: 'No matching students',
                    message:
                        'No student on this roster matches the '
                        'current search or filter.',
                    actionLabel: 'Clear search and filter',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _search = '';
                        _filter = _StudentFilter.all;
                      });
                    },
                  ),
                const SizedBox(height: AppTokens.space16),
              ] else
                // Wave 4: the fixed 240px box clipped the empty state
                // at 320dp / 1.5x text (its Column overflowed by 164px
                // in the test font, and is borderline even in Roboto).
                // The screen scrolls, so the state sizes naturally now.
                const EmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No class selected',
                  message: 'Select a class above to mark attendance.',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
