import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/tasks_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';

/// Settings: theme (system/light/dark), offline simulation toggle, and
/// about. The offline toggle is a manual Phase 1 demo — a real
/// connectivity check lands in Phase 11.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final mode = ref.watch(themeProvider);
    final offline = ref.watch(offlineProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Appearance',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              AppCard(
                child: RadioGroup<AppThemeMode>(
                  groupValue: mode,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(themeProvider.notifier).setMode(value);
                    }
                  },
                  child: Column(
                    children: AppThemeMode.values.map((option) {
                      return RadioListTile<AppThemeMode>(
                        value: option,
                        title: Text(option.label),
                        contentPadding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              Text(
                'Connectivity',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              AppCard(
                child: SwitchListTile(
                  value: offline,
                  title: const Text('Simulate offline (demo)'),
                  subtitle: const Text(
                    'Shows the offline banner and makes notifications fail '
                    'to load, so the error state can be tried. No real '
                    'connectivity check in Phase 1.',
                  ),
                  onChanged: (value) =>
                      ref.read(offlineProvider.notifier).setOffline(value),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              Text(
                'About',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              AppCard(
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
                  ],
                ),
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
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
