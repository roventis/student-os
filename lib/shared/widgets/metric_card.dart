import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import 'app_card.dart';
import 'cards.dart';
import 'motion.dart';

/// Dashboard metric card: icon chip, label, large tabular metric value,
/// subtext and an optional delta chip. Optionally tappable.
class DashboardMetricCard extends StatelessWidget {
  const DashboardMetricCard({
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
  /// and text inside [StatusBadge] — colour is never the sole signal.
  final String? delta;
  final BadgeTone deltaTone;
  final VoidCallback? onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    return AppCard(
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
              if (delta != null) StatusBadge(tone: deltaTone, label: delta!),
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

/// Animated circular progress ring with a centre label.
///
/// Animates with [AppMotion.card] and skips instantly to the final value
/// when reduced motion is on ([motionEnabled]). The ring is theme-aware
/// (primary progress on `surfaceContainerHighest` track) and exposes its
/// percentage to screen readers.
class AnimatedProgressRing extends StatelessWidget {
  const AnimatedProgressRing({
    super.key,
    required this.value,
    this.size = 96,
    this.strokeWidth = 8,
    this.centerLabel,
    this.semanticLabel,
    this.color,
  });

  /// Progress from 0.0 to 1.0 (clamped).
  final double value;
  final double size;
  final double strokeWidth;

  /// Centre label; defaults to the percentage (e.g. "90%").
  final String? centerLabel;

  /// Screen-reader label; defaults to "Progress".
  final String? semanticLabel;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = value.clamp(0.0, 1.0);
    final percent = '${(progress * 100).round()}%';
    final ringColor = color ?? theme.colorScheme.primary;
    final duration = motionEnabled(context) ? AppMotion.card : Duration.zero;
    return Semantics(
      label: semanticLabel ?? 'Progress',
      value: percent,
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: duration,
          curve: AppMotion.emphasizedDecelerate,
          builder: (context, animatedValue, child) {
            return CustomPaint(
              painter: _ProgressRingPainter(
                progress: animatedValue,
                trackColor: theme.colorScheme.surfaceContainerHighest,
                color: ringColor,
                strokeWidth: strokeWidth,
              ),
              child: Center(
                child: Text(
                  centerLabel ?? percent,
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
}

class _ProgressRingPainter extends CustomPainter {
  _ProgressRingPainter({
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
  bool shouldRepaint(_ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
