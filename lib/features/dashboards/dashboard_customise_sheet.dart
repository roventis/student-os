import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/user_role.dart';
import '../../core/providers/dashboard_layout_provider.dart';
import '../../core/providers/display_prefs_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/surface/surface.dart';

/// "Customise dashboard" bottom sheet (Phase 1.8 wave 3b).
///
/// Local-only personalization for the Student and Faculty dashboards:
/// show/hide sections, reorder them, and pick the display density.
/// Changes are staged in the sheet and committed on Apply; Reset
/// restores the role's default order with every section shown. The
/// layout persists per role via [dashboardLayoutProvider]; density is
/// the shared [displayPrefsProvider] preference (the same control
/// lives in Settings → Display).
///
/// Reordering uses up/down buttons, not drag handles: every reorder is
/// doable with a single pointer tap and from the keyboard, and the new
/// position is announced by the section's semantics label.
Future<void> showCustomiseDashboardSheet(
  BuildContext context,
  WidgetRef ref,
  UserRole role,
) async {
  final defaults = DashboardSections.defaultsFor(role);
  if (defaults == null) return;
  final layoutNotifier = ref.read(dashboardLayoutProvider(role).notifier);
  final displayNotifier = ref.read(displayPrefsProvider.notifier);
  final pendingLayout = ValueNotifier<DashboardLayout>(
    ref.read(dashboardLayoutProvider(role)),
  );
  final pendingDensity = ValueNotifier<AppDensity>(
    ref.read(displayPrefsProvider).density,
  );
  await showSurfaceBottomSheet<void>(
    context,
    title: 'Customise dashboard',
    onApply: () async {
      final layout = pendingLayout.value;
      final notifier = layoutNotifier;
      // Apply the staged order/hidden set in one write each.
      await notifier.apply(layout);
      await displayNotifier.setDensity(pendingDensity.value);
      if (context.mounted) Navigator.of(context).pop();
    },
    onReset: () {
      pendingLayout.value = DashboardLayout(
        order: defaults.keys.toList(),
        hidden: {},
      );
      pendingDensity.value = AppDensity.comfortable;
    },
    children: [
      ValueListenableBuilder<DashboardLayout>(
        valueListenable: pendingLayout,
        builder: (context, layout, _) {
          return ValueListenableBuilder<AppDensity>(
            valueListenable: pendingDensity,
            builder: (context, density, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Density', style: AppTypography.cardTitle),
                  const SizedBox(height: AppTokens.space8),
                  SegmentedButton<AppDensity>(
                    segments: const [
                      ButtonSegment(
                        value: AppDensity.comfortable,
                        label: Text('Comfortable'),
                      ),
                      ButtonSegment(
                        value: AppDensity.compact,
                        label: Text('Compact'),
                      ),
                    ],
                    selected: {density},
                    onSelectionChanged: (selection) {
                      pendingDensity.value = selection.first;
                    },
                  ),
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    'Applies on this device only, to every screen.',
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space16),
                  Text('Sections', style: AppTypography.cardTitle),
                  const SizedBox(height: AppTokens.space8),
                  for (var i = 0; i < layout.order.length; i++)
                    _SectionRow(
                      key: ValueKey(layout.order[i]),
                      label: defaults[layout.order[i]] ?? layout.order[i],
                      position: i + 1,
                      total: layout.order.length,
                      visible: !layout.hidden.contains(layout.order[i]),
                      onVisibleChanged: (visible) {
                        final hidden = {...layout.hidden};
                        if (visible) {
                          hidden.remove(layout.order[i]);
                        } else {
                          hidden.add(layout.order[i]);
                        }
                        pendingLayout.value = layout.copyWith(hidden: hidden);
                      },
                      onMoveUp: i == 0
                          ? null
                          : () {
                              final order = [...layout.order];
                              final item = order.removeAt(i);
                              order.insert(i - 1, item);
                              pendingLayout.value = layout.copyWith(
                                order: order,
                              );
                            },
                      onMoveDown: i == layout.order.length - 1
                          ? null
                          : () {
                              final order = [...layout.order];
                              final item = order.removeAt(i);
                              order.insert(i + 1, item);
                              pendingLayout.value = layout.copyWith(
                                order: order,
                              );
                            },
                    ),
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    'Hidden sections stay hidden until you show them '
                    'again. Reset restores the default order.',
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    ],
  );
  pendingLayout.dispose();
  pendingDensity.dispose();
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    super.key,
    required this.label,
    required this.position,
    required this.total,
    required this.visible,
    required this.onVisibleChanged,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final String label;
  final int position;
  final int total;
  final bool visible;
  final ValueChanged<bool> onVisibleChanged;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label:
          '$label, section $position of $total, '
          '${visible ? 'shown' : 'hidden'}',
      child: SurfacePanel(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space8,
          vertical: AppTokens.space4,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: visible ? null : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_up),
              tooltip: 'Move $label up',
              onPressed: onMoveUp,
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_down),
              tooltip: 'Move $label down',
              onPressed: onMoveDown,
            ),
            Semantics(
              label: 'Show $label',
              child: Switch(value: visible, onChanged: onVisibleChanged),
            ),
          ],
        ),
      ),
    );
  }
}
