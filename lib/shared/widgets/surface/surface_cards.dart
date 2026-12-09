import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../cards.dart';
import 'surface_surface.dart';
import 'surface_tiles.dart';

/// Surface card: the standard surface content surface.
///
/// [SurfaceVariant.primary] by default — prominent dashboard panels and
/// hero cards. Use [SurfacePanel] for smaller info surfaces. Optional
/// [onTap] (InkWell with a matching radius) and [semanticLabel], mirroring
/// the [AppCard] API it replaces on redesigned screens.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.variant = SurfaceVariant.primary,
    this.padding = const EdgeInsets.all(AppTokens.space16),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final SurfaceVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Screen-reader label for the card. Set it whenever the card is
  /// tappable or its content is not self-describing.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SurfaceSurface(
      variant: variant,
      padding: padding,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Surface panel: the smaller, calmer surface surface for info cards, tiles
/// and list rows. [SurfaceVariant.secondary] with a 16dp radius and 12dp
/// padding — the same API shape as [SurfaceCard], lighter material.
class SurfacePanel extends StatelessWidget {
  const SurfacePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.space12),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Screen-reader label for the panel. Set it whenever the panel is
  /// tappable or its content is not self-describing.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SurfaceSurface(
      variant: SurfaceVariant.secondary,
      padding: padding,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Surface metric card: icon chip, label, large tabular metric value,
/// subtext and an optional delta chip, on a [SurfaceVariant.primary]
/// surface.
class SurfaceMetricCard extends StatelessWidget {
  const SurfaceMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.subtext,
    this.delta,
    this.deltaTone = BadgeTone.neutral,
    this.onTap,
    this.accent,
  });

  final IconData icon;
  final String label;

  /// Metric value, rendered in tabular figures so it never jitters.
  final String value;
  final String? subtext;

  /// Optional delta chip text (e.g. "+12%"). Always paired with an icon
  /// and text inside [SurfaceStatusBadge] — colour is never the sole signal.
  final String? delta;
  final BadgeTone deltaTone;
  final VoidCallback? onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    return SurfaceCard(
      onTap: onTap,
      semanticLabel: subtext == null
          ? '$label: $value'
          : '$label: $value, $subtext',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.radiusS),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              if (delta != null)
                SurfaceStatusBadge(tone: deltaTone, label: delta!),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          // Phase 1.8 wave 3a: scale the value down instead of
          // overflowing a half-width card at 320dp ("2,840" in the
          // engine test font, "₹18,500.00" in Roboto). Same treatment
          // SurfaceStatTile already has; a metric card must never
          // overflow at any width or text scale.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.metric.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(label, style: AppTypography.cardTitle),
          if (subtext != null) ...[
            const SizedBox(height: AppTokens.space4),
            Text(
              subtext!,
              style: AppTypography.bodySmall.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Surface chart container: a titled surface panel that frames a chart or
/// other visualisation. The title is a semantics header; the chart child
/// is the caller's widget (this library ships no charting — charts are
/// drawn by the screen, inside this container).
class SurfaceChartContainer extends StatelessWidget {
  const SurfaceChartContainer({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.subtitle,
  });

  final String title;
  final Widget child;

  /// Optional trailing action (e.g. a legend or "View all" button).
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppTypography.sectionTitle),
                ),
              ),
              if (trailing != null) trailing!,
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
          const SizedBox(height: AppTokens.space12),
          child,
        ],
      ),
    );
  }
}
