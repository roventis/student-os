import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../cards.dart';
import '../motion.dart';
import 'glass_cards.dart';

/// Glass status badge: pill badge with an icon and a text label.
///
/// Mirrors the [StatusBadge] API (same [BadgeTone] values, same
/// parameter names). One deliberate difference: the fill is the same
/// **opaque** semantic container colour as [StatusBadge], not a
/// translucent tint. Small text must stay legible at a glance, and a
/// translucent fill over a busy glass background would put its 4.5:1
/// pair at risk; the badge keeps the glass language through its
/// light-catching 1px edge border instead. Colour is never the sole
/// signal — every badge renders an icon plus text.
class GlassStatusBadge extends StatelessWidget {
  const GlassStatusBadge({
    super.key,
    required this.tone,
    required this.label,
    this.icon,
  });

  final BadgeTone tone;
  final String label;

  /// Overrides the tone's default icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = tone.onContainer(context);
    final isLight = Theme.of(context).brightness == Brightness.light;
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space8,
          vertical: AppTokens.space4,
        ),
        decoration: BoxDecoration(
          color: tone.container(context),
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          border: Border.all(
            color: Colors.white.withValues(alpha: isLight ? 0.6 : 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? tone.icon, size: 14, color: color),
            const SizedBox(width: AppTokens.space4),
            Text(label, style: AppTypography.caption.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

/// Glass progress indicator: a determinate (or indeterminate) progress
/// bar on a frosted track, plus a circular ring variant.
///
/// The linear form renders a 6dp track in the glass fill with the
/// progress in the theme primary; the circular form
/// ([GlassProgressIndicator.circular]) is an animated ring like
/// [AnimatedProgressRing] with a glass track. Both expose their
/// percentage to screen readers and skip animation when reduced motion
/// is on.
class GlassProgressIndicator extends StatelessWidget {
  /// Linear progress bar. [value] 0.0–1.0, or null for indeterminate.
  const GlassProgressIndicator({
    super.key,
    required this.value,
    this.color,
    this.semanticLabel,
  }) : _circular = false,
       size = 0,
       strokeWidth = 0,
       centerLabel = null;

  /// Circular progress ring. [value] 0.0–1.0 (clamped).
  const GlassProgressIndicator.circular({
    super.key,
    required this.value,
    this.size = 96,
    this.strokeWidth = 8,
    this.centerLabel,
    this.semanticLabel,
    this.color,
  }) : _circular = true;

  final double? value;
  final Color? color;

  /// Screen-reader label; defaults to "Progress".
  final String? semanticLabel;

  final bool _circular;
  final double size;
  final double strokeWidth;
  final String? centerLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = value?.clamp(0.0, 1.0);
    final percent = progress == null ? null : '${(progress * 100).round()}%';
    final barColor = color ?? theme.colorScheme.primary;
    final duration = motionEnabled(context) ? AppMotion.card : Duration.zero;

    if (_circular) {
      return Semantics(
        label: semanticLabel ?? 'Progress',
        value: percent,
        child: SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress ?? 0),
            duration: duration,
            curve: AppMotion.emphasizedDecelerate,
            builder: (context, animatedValue, child) {
              return CustomPaint(
                painter: _GlassRingPainter(
                  progress: animatedValue,
                  trackColor: theme.colorScheme.surfaceContainerHighest,
                  color: barColor,
                  strokeWidth: strokeWidth,
                ),
                child: Center(
                  child: Text(
                    centerLabel ?? percent ?? '',
                    style: AppTypography.metricSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return Semantics(
      label: semanticLabel ?? 'Progress',
      value: percent,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress ?? 0),
        duration: progress == null ? Duration.zero : duration,
        curve: AppMotion.emphasizedDecelerate,
        builder: (context, animatedValue, child) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            child: SizedBox(
              height: 6,
              child: progress == null
                  ? LinearProgressIndicator(
                      value: null,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    )
                  : LinearProgressIndicator(
                      value: animatedValue,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _GlassRingPainter extends CustomPainter {
  _GlassRingPainter({
    required this.progress,
    required this.trackColor,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        progress * 2 * math.pi,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_GlassRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Glass notification tile: unread dot + icon, title, body, timestamp.
/// Mirrors the [NotificationItem] API (same parameter names and
/// meanings) on a [GlassVariant.secondary] surface. Unread is a filled
/// primary dot plus a semibold/bold title — never colour alone.
class GlassNotificationTile extends StatelessWidget {
  const GlassNotificationTile({
    super.key,
    required this.title,
    required this.body,
    required this.timestamp,
    this.icon = Icons.notifications_outlined,
    this.isRead = false,
    this.onTap,
  });

  final String title;
  final String body;
  final String timestamp;
  final IconData icon;
  final bool isRead;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassPanel(
      onTap: onTap,
      semanticLabel: isRead
          ? '$title. $body. $timestamp'
          : 'Unread. $title. $body. $timestamp',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: AppTokens.space8),
            decoration: BoxDecoration(
              color: isRead
                  ? theme.colorScheme.outlineVariant
                  : theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Icon(icon, size: 22, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    fontWeight: isRead ? FontWeight.w600 : FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  body,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  timestamp,
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Glass profile card: avatar circle (initials), name, role/subtitle and
/// an optional trailing action. Optionally tappable.
class GlassProfileCard extends StatelessWidget {
  const GlassProfileCard({
    super.key,
    required this.name,
    this.initials,
    this.subtitle,
    this.icon = Icons.person,
    this.trailing,
    this.onTap,
  });

  final String name;

  /// Avatar initials (e.g. "PC"); falls back to [icon] when null.
  final String? initials;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      onTap: onTap,
      semanticLabel: subtitle == null ? name : '$name, $subtitle',
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            alignment: Alignment.center,
            child: initials == null
                ? Icon(icon, size: 28, color: theme.colorScheme.primary)
                : Text(
                    initials!,
                    style: AppTypography.metricSmall.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
          ),
          const SizedBox(width: AppTokens.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.sectionTitle),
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
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
