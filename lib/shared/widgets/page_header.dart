import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';

/// Compact page header: eyebrow, title, optional subtitle and an optional
/// trailing action. Deliberately compact — no giant hero headers on
/// utilitarian screens (hero treatment is reserved for onboarding and the
/// student-dashboard header).
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  /// Small uppercase label above the title (e.g. "SCHEDULE").
  final String? eyebrow;

  final String title;
  final String? subtitle;

  /// Trailing action, typically an icon-only button with its own
  /// `semanticLabel`/`tooltip`.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!.toUpperCase(),
            style: AppTypography.caption.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppTypography.pageTitle),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppTokens.space12),
              trailing!,
            ],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppTokens.space4),
          Text(
            subtitle!,
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
