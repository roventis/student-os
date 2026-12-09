import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/tasks_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/glass/glass.dart';

/// Settings: theme (system/light/dark), glass mode (full/reduced),
/// offline simulation toggle, and about. The offline toggle is a manual
/// Phase 1 demo — a real connectivity check lands in Phase 11.
///
/// Every change confirms itself with a SnackBar, and the theme choice,
/// glass choice and offline toggle persist exactly as implemented in
/// Phase 1 (via [themeProvider] / [glassModeProvider] /
/// [offlineProvider]). The glass choice is applied app-wide at once
/// through the [GlassModeScope] installed by the app root.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _modeIcons = {
    AppThemeMode.system: Icons.settings_brightness_outlined,
    AppThemeMode.light: Icons.light_mode_outlined,
    AppThemeMode.dark: Icons.dark_mode_outlined,
  };

  static const _glassIcons = {
    GlassMode.full: Icons.blur_on_outlined,
    GlassMode.reduced: Icons.blur_off_outlined,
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
    final glassMode = ref.watch(glassModeProvider);
    final offline = ref.watch(offlineProvider);
    // Standalone route (outside the app shell), so the screen owns its
    // glass scaffold and background.
    return GlassScaffold(
      appBar: const GlassAppBar(title: Text('Settings')),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBanner(),
              const SizedBox(height: AppTokens.space16),
              SectionHeader(title: 'Appearance'),
              const SizedBox(height: AppTokens.space8),
              GlassCard(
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
              SectionHeader(title: 'Glass effect'),
              const SizedBox(height: AppTokens.space8),
              GlassCard(
                child: RadioGroup<GlassMode>(
                  groupValue: glassMode,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(glassModeProvider.notifier).setMode(value);
                      _showFeedback(context, 'Glass set to ${value.label}');
                    }
                  },
                  child: Column(
                    children: GlassMode.values.map((option) {
                      return RadioListTile<GlassMode>(
                        value: option,
                        title: Text(option.label),
                        subtitle: Text(
                          option == GlassMode.full
                              ? 'Frosted panels with blur'
                              : 'Same layout, flat panels, no blur',
                          style: AppTypography.bodySmall.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        secondary: Icon(_glassIcons[option]),
                        contentPadding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              SectionHeader(title: 'Connectivity'),
              const SizedBox(height: AppTokens.space8),
              GlassCard(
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
              GlassCard(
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
