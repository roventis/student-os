import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../cards.dart';
import 'glass_surface.dart';
import 'glass_tiles.dart';

/// Glass card: the standard glass content surface.
///
/// [GlassVariant.primary] by default — prominent dashboard panels and
/// hero cards. Use [GlassPanel] for smaller info surfaces. Optional
/// [onTap] (InkWell with a matching radius) and [semanticLabel], mirroring
/// the [AppCard] API it replaces on redesigned screens.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.variant = GlassVariant.primary,
    this.padding = const EdgeInsets.all(AppTokens.space16),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final GlassVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Screen-reader label for the card. Set it whenever the card is
  /// tappable or its content is not self-describing.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      variant: variant,
      padding: padding,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Glass panel: the smaller, calmer glass surface for info cards, tiles
/// and list rows. [GlassVariant.secondary] with a 16dp radius and 12dp
/// padding — the same API shape as [GlassCard], lighter material.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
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
    return GlassSurface(
      variant: GlassVariant.secondary,
      padding: padding,
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Glass metric card: icon chip, label, large tabular metric value,
/// subtext and an optional delta chip. Mirrors the [DashboardMetricCard]
/// API (same parameter names and meanings) on a [GlassVariant.primary]
/// surface, so redesigned dashboards can swap the widget one-for-one.
class GlassMetricCard extends StatelessWidget {
  const GlassMetricCard({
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
  /// and text inside [GlassStatusBadge] — colour is never the sole signal.
  final String? delta;
  final BadgeTone deltaTone;
  final VoidCallback? onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    return GlassCard(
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
                GlassStatusBadge(tone: deltaTone, label: delta!),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Text(
            value,
            style: AppTypography.metric.copyWith(
              color: theme.colorScheme.onSurface,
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

/// Glass chart container: a titled glass panel that frames a chart or
/// other visualisation. The title is a semantics header; the chart child
/// is the caller's widget (this library ships no charting — charts are
/// drawn by the screen, inside this container).
class GlassChartContainer extends StatelessWidget {
  const GlassChartContainer({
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
    return GlassCard(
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
