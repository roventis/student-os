import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';

/// Visible "DEMO DATA" chip. Every Phase 1 screen that renders demo values
/// shows this so demo content can never be mistaken for real records.
///
/// The label text is exact — do not reword it.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Demo data — not real records',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space8,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline,
              size: 16,
              color: theme.colorScheme.onTertiaryContainer,
            ),
            const SizedBox(width: AppTokens.space8),
            Flexible(
              child: Text(
                'DEMO DATA — not real records',
                style: AppTypography.label.copyWith(
                  color: theme.colorScheme.onTertiaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Offline indicator shown at the top of the home shell while the manual
/// offline simulation (Settings) is on. Phase 11 replaces the manual toggle
/// with a real connectivity check.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      label: 'You are offline (demo simulation). Changes will sync later.',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space8,
        ),
        color: theme.colorScheme.error,
        child: Row(
          children: [
            Icon(Icons.wifi_off, size: 16, color: theme.colorScheme.onError),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: Text(
                'You are offline (demo simulation). Changes will sync later.',
                style: AppTypography.caption.copyWith(
                  color: theme.colorScheme.onError,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centred, width-constrained page body.
///
/// Single column below 600dp; content is centred with a 720dp max width on
/// wider screens (flutter-build-responsive-layout skill).
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.space16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > AppTokens.compactMaxWidth;
        final body = Padding(padding: padding, child: child);
        if (!isWide) return body;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTokens.contentMaxWidth,
            ),
            child: body,
          ),
        );
      },
    );
  }
}
