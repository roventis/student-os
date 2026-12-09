import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/models/user_role.dart';
import '../../core/providers/display_prefs_provider.dart';
import '../../core/providers/notifications_provider.dart';
import '../../core/providers/role_provider.dart';
import '../../core/providers/tasks_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';

/// Settings, rebuilt in Phase 1.8 wave 3b.
///
/// Sections, in order:
/// - **Appearance** — theme (System / Light / Dark), persisted.
/// - **Display** — density (Comfortable / Compact) and text size
///   (System / Large / Extra large). Local-only, on this device.
/// - **Accessibility** — reduced motion (local preference, ORed with
///   the system setting). The screen-reader row is informational:
///   TalkBack is a device setting, not something this app can toggle,
///   so no fake control is offered for it.
/// - **Notifications** — one switch per announcement category (Exams,
///   Campus, Fees). These only filter the local demo announcement
///   list; there is no push service in Phase 1, and the section says so.
/// - **Account** — read-only profile info + Switch role. Sign-in
///   arrives in Phase 2; nothing here claims a backend account.
/// - **Connectivity** — the manual offline simulation (demo).
/// - **About** — app, version, company, platform, data.
///
/// Every change confirms itself with a SnackBar. The theme choice and
/// offline toggle persist exactly as implemented in Phase 1 (via
/// [themeProvider] / [offlineProvider]); the new preferences persist
/// the same way, in SharedPreferences via their providers.
///
/// Phase 1.8 removed the "Glass effect" section outright: the surface
/// system has no glass mode, so there is nothing to choose. The setting
/// represented no legitimate user preference beyond the material itself
/// (a blur fallback, not a density or content choice). The orphaned
/// `student_os.glass_mode` SharedPreferences key is removed once in
/// `PrefsService.init`.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _modeIcons = {
    AppThemeMode.system: Icons.settings_brightness_outlined,
    AppThemeMode.light: Icons.light_mode_outlined,
    AppThemeMode.dark: Icons.dark_mode_outlined,
  };

  void _showFeedback(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final mode = ref.watch(themeProvider);
    final offline = ref.watch(offlineProvider);
    final displayPrefs = ref.watch(displayPrefsProvider);
    final notificationPrefs = ref.watch(notificationPrefsProvider);
    final role = ref.watch(roleProvider);
    final name = role == UserRole.faculty
        ? DemoData.facultyName
        : role == UserRole.parent
        ? 'Parent of ${DemoData.studentName}'
        : DemoData.studentName;
    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background.
    return SurfaceScaffold(
      appBar: const SurfaceAppBar(title: Text('Settings')),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBanner(),
              const SizedBox(height: AppTokens.space16),
              SectionHeader(title: 'Appearance'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: RadioGroup<AppThemeMode>(
                  groupValue: mode,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(themeProvider.notifier).setMode(value);
                      _showFeedback(context, 'Theme set to ${value.label}');
                    }
                  },
                  child: Column(
                    children: AppThemeMode.values.map((option) {
                      return RadioListTile<AppThemeMode>(
                        value: option,
                        title: Text(option.label),
                        secondary: Icon(_modeIcons[option]),
                        contentPadding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(title: 'Display'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: Column(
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
                      selected: {displayPrefs.density},
                      onSelectionChanged: (selection) {
                        final density = selection.first;
                        ref
                            .read(displayPrefsProvider.notifier)
                            .setDensity(density);
                        _showFeedback(
                          context,
                          'Density set to ${density.label}',
                        );
                      },
                    ),
                    const SizedBox(height: AppTokens.space16),
                    Text('Text size', style: AppTypography.cardTitle),
                    RadioGroup<AppTextSize>(
                      groupValue: displayPrefs.textSize,
                      onChanged: (value) {
                        if (value != null) {
                          ref
                              .read(displayPrefsProvider.notifier)
                              .setTextSize(value);
                          _showFeedback(
                            context,
                            'Text size set to ${value.label}',
                          );
                        }
                      },
                      child: Column(
                        children: AppTextSize.values.map((option) {
                          return RadioListTile<AppTextSize>(
                            value: option,
                            title: Text(option.label),
                            subtitle: option == AppTextSize.system
                                ? const Text('Follows your device setting')
                                : Text(
                                    'Text at least '
                                    '${option.minScale?.toStringAsFixed(1)}×',
                                  ),
                            contentPadding: EdgeInsets.zero,
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      'Density and text size apply on this device only. '
                      'There is no account to sync them to in Phase 1.',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(title: 'Accessibility'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: displayPrefs.reducedMotion,
                      title: const Text('Reduced motion'),
                      subtitle: const Text(
                        'Skips entrance animations. Also follows your '
                        'device reduced-motion setting.',
                      ),
                      onChanged: (value) {
                        ref
                            .read(displayPrefsProvider.notifier)
                            .setReducedMotion(value);
                        _showFeedback(
                          context,
                          value ? 'Reduced motion on' : 'Reduced motion off',
                        );
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Screen reader (TalkBack)'),
                      subtitle: const Text(
                        'Student OS follows your device screen reader. '
                        'Turn TalkBack on in your device accessibility '
                        'settings — there is no in-app switch for it.',
                      ),
                      leading: const Icon(Icons.accessibility_new_outlined),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(title: 'Notifications'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: Column(
                  children: [
                    for (
                      var i = 0;
                      i < DemoData.notificationTags.length;
                      i++
                    ) ...[
                      if (i > 0) const Divider(height: 1),
                      SwitchListTile(
                        value:
                            notificationPrefs[DemoData.notificationTags[i]] ??
                            true,
                        title: Text(DemoData.notificationTags[i]),
                        subtitle: Text(
                          _tagSubtitle(DemoData.notificationTags[i]),
                        ),
                        onChanged: (value) {
                          final tag = DemoData.notificationTags[i];
                          ref
                              .read(notificationPrefsProvider.notifier)
                              .setEnabled(tag, value);
                          _showFeedback(
                            context,
                            value
                                ? '$tag notifications on'
                                : '$tag notifications off',
                          );
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      'These switches only filter the demo announcement '
                      'list on this device. There is no push service in '
                      'Phase 1.',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(title: 'Account'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AboutRow(label: 'Name', value: name),
                    const SizedBox(height: AppTokens.space8),
                    _AboutRow(
                      label: 'Role',
                      value: role?.displayName ?? 'No role selected',
                    ),
                    const SizedBox(height: AppTokens.space8),
                    _AboutRow(
                      label: 'Institution',
                      value: DemoData.institutionName,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    TextButton.icon(
                      onPressed: () => context.push('/role-picker'),
                      icon: const Icon(Icons.swap_horiz_outlined, size: 18),
                      label: const Text('Switch role'),
                    ),
                    Text(
                      'Sign-in arrives in Phase 2. This demo uses local '
                      'role selection only — nothing here is a real '
                      'account.',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(title: 'Connectivity'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: SwitchListTile(
                  value: offline,
                  title: const Text('Simulate offline (demo)'),
                  subtitle: const Text(
                    'Shows the offline banner and makes notifications fail '
                    'to load, so the error state can be tried. No real '
                    'connectivity check in Phase 1.',
                  ),
                  onChanged: (value) {
                    ref.read(offlineProvider.notifier).setOffline(value);
                    _showFeedback(
                      context,
                      value
                          ? 'Offline simulation on'
                          : 'Offline simulation off',
                    );
                  },
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(title: 'About'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AboutRow(label: 'App', value: 'Student OS'),
                    const SizedBox(height: AppTokens.space8),
                    _AboutRow(label: 'Version', value: '0.1.0+1 (Phase 1)'),
                    const SizedBox(height: AppTokens.space8),
                    _AboutRow(label: 'Company', value: 'Roventis Technologies'),
                    const SizedBox(height: AppTokens.space8),
                    _AboutRow(label: 'Platform', value: 'Android only'),
                    const SizedBox(height: AppTokens.space8),
                    _AboutRow(
                      label: 'Data',
                      value: 'Demo data only — no real records',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Text(
                'Sign-in, backend sync and real records arrive in Phase 2. '
                'A real connectivity check replaces the offline simulation '
                'in Phase 11.',
                style: AppTypography.bodySmall.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _tagSubtitle(String tag) {
    return switch (tag) {
      'Exams' => 'Mid-term timetables and exam notices',
      'Campus' => 'Library hours and campus notices',
      'Fees' => 'Fee installments and payment reminders',
      _ => 'Announcements in this category',
    };
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
