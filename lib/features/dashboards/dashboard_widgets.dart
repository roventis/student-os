import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:student_os/core/demo_data.dart';
import 'package:student_os/core/providers/schedule_provider.dart';
import 'package:student_os/core/theme/tokens.dart';
import 'package:student_os/core/theme/typography.dart';
import 'package:student_os/shared/widgets/cards.dart';
import 'package:student_os/shared/widgets/surface/surface.dart';

/// Shared surface building blocks for the seven role dashboards
/// (Phase 1.6). Every surface here is a surface component; inner elements
/// use opaque container colours only — surface is never nested.
///
/// Section strings asserted by tests live in the dashboard files
/// themselves, never here, so a helper change cannot silently rename a
/// tested section.
class SurfaceSectionHeader extends StatelessWidget {
  const SurfaceSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTypography.sectionTitle),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(64, AppTokens.minTouchTarget),
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

/// Opaque icon chip for use *inside* a surface surface (inner panels must
/// not be surface — see DESIGN_SYSTEM.md §2).
class SurfaceIconChip extends StatelessWidget {
  const SurfaceIconChip({
    super.key,
    required this.icon,
    this.color,
    this.size = 40,
  });

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.radiusS),
      ),
      child: Icon(icon, color: accent, size: 22),
    );
  }
}

/// Plain (non-surface) dashboard header: eyebrow + title + subtitle.
/// Sits directly on the shell surface background (plain theme
/// background, no card behind it).
class SurfaceDashboardHeader extends StatelessWidget {
  const SurfaceDashboardHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: AppTypography.caption.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: AppTokens.space4),
              Semantics(
                header: true,
                child: Text(title, style: AppTypography.pageTitle),
              ),
              const SizedBox(height: AppTokens.space4),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppTokens.space12),
          trailing!,
        ],
      ],
    );
  }
}

/// The one dashboard header for all seven roles (Phase 1.8 wave 3a).
///
/// Before this, every dashboard built its own header: the student
/// dashboard had a large hero card (radius 32, the one oversized banner
/// on the screen) while the other six used [SurfaceDashboardHeader]
/// directly, so the header, the greeting, the date and the actions were
/// inconsistent across roles — one of the device-verdict complaints.
///
/// Every dashboard now renders the same structure, in the same order:
/// eyebrow (role) + greeting title (semantics header) + a subtitle of
/// "date · context", with the same trailing actions on the right: a
/// search button (tooltip "Search", wave 3b — opens the global search),
/// a notifications button (tooltip "Notifications") and an avatar
/// button (tooltip "Open profile"). The date comes from
/// [scheduleNowProvider] — the device clock in production, the fixed
/// Wednesday 2026-12-09 08:33 in tests — so the header is deterministic
/// in goldens and honest on a device.
///
/// The greeting text itself is static ("Good morning, …"): time-of-day
/// greetings would make the goldens depend on the wall clock. The
/// [contextLine] is the role's existing subtitle (e.g. "B.Tech CSE ·
/// Section A"), unchanged.
class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.contextLine,
    this.avatarInitials,
  });

  final String eyebrow;
  final String title;
  final String contextLine;

  /// Avatar initials (e.g. "AS"); when null the avatar shows a person
  /// icon instead. Every role gets the avatar — it is part of the
  /// shared header system, not a per-role extra.
  final String? avatarInitials;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = ref.watch(scheduleNowProvider);
    final date = DateFormat('EEEE, d MMMM yyyy').format(now);
    return SurfaceDashboardHeader(
      eyebrow: eyebrow,
      title: title,
      subtitle: '$date · $contextLine',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () => context.push('/search'),
          ),
          const SizedBox(width: AppTokens.space8),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () => context.push('/notifications'),
          ),
          const SizedBox(width: AppTokens.space8),
          IconButton(
            icon: CircleAvatar(
              radius: 20,
              backgroundColor: theme.colorScheme.primary,
              child: avatarInitials == null
                  ? Icon(
                      Icons.person,
                      size: 24,
                      color: theme.colorScheme.onPrimary,
                    )
                  : Text(
                      avatarInitials!,
                      style: AppTypography.cardTitle.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
            ),
            tooltip: 'Open profile',
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
    );
  }
}

/// Label + value + surface progress bar. The value uses the onSurface
/// colour (never primary body text on surface).
class SurfaceSummaryBar extends StatelessWidget {
  const SurfaceSummaryBar({
    super.key,
    required this.label,
    required this.value,
    required this.progress,
  });

  final String label;
  final String value;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.cardTitle)),
            const SizedBox(width: AppTokens.space8),
            Flexible(
              child: Text(
                value,
                style: AppTypography.label,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space8),
        SurfaceProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          semanticLabel: '$label: $value',
        ),
      ],
    );
  }
}

/// One bar of a [SurfaceBarChart].
class SurfaceBarData {
  const SurfaceBarData({
    required this.label,
    required this.value,
    required this.displayValue,
  });

  /// Short category label shown under the bar.
  final String label;

  /// Numeric height (0..[SurfaceBarChart.maxValue]).
  final double value;

  /// Value text shown above the bar (with its unit, e.g. "42/50").
  final String displayValue;
}

/// Flutter-native vertical bar chart (no charting package). Every bar
/// shows its value with its unit; the axis unit lives in the chart
/// container's subtitle, and [semanticSummary] gives screen readers the
/// full values in words.
class SurfaceBarChart extends StatelessWidget {
  const SurfaceBarChart({
    super.key,
    required this.bars,
    required this.maxValue,
    required this.semanticSummary,
  });

  final List<SurfaceBarData> bars;
  final double maxValue;
  final String semanticSummary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const barAreaHeight = 120.0;
    return Semantics(
      label: semanticSummary,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final bar in bars)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(bar.displayValue, style: AppTypography.label),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Container(
                      width: 28,
                      height:
                          (barAreaHeight *
                                  (bar.value / maxValue).clamp(0.0, 1.0))
                              .clamp(4.0, barAreaHeight),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      bar.label,
                      style: AppTypography.caption.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Timetable row on a secondary surface panel. The current class gets a
/// "Now" badge (icon + text, never colour alone).
class SurfaceTimetableRow extends StatelessWidget {
  const SurfaceTimetableRow({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.faculty,
    required this.room,
    this.isCurrent = false,
    this.trailing,
  });

  final String startTime;
  final String endTime;
  final String subject;
  final String faculty;
  final String room;
  final bool isCurrent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfacePanel(
      semanticLabel:
          '$subject, $startTime to $endTime, $faculty, $room'
          '${isCurrent ? ', happening now' : ''}',
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(startTime, style: AppTypography.label),
                const SizedBox(height: AppTokens.space4),
                Text(
                  endTime,
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 3,
            height: 44,
            decoration: BoxDecoration(
              color: isCurrent
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(subject, style: AppTypography.cardTitle),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: AppTokens.space8),
                      const SurfaceStatusBadge(
                        tone: BadgeTone.success,
                        label: 'Now',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  '$faculty · $room',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppTokens.space8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Assignment row on a secondary surface panel: subject + title + due date,
/// with status and priority badges (icon + text).
class SurfaceAssignmentRow extends StatelessWidget {
  const SurfaceAssignmentRow({
    super.key,
    required this.subject,
    required this.title,
    required this.due,
    required this.status,
    required this.statusTone,
    this.priorityLabel,
    this.priorityTone = BadgeTone.neutral,
  });

  final String subject;
  final String title;
  final String due;
  final String status;
  final BadgeTone statusTone;
  final String? priorityLabel;
  final BadgeTone priorityTone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(subject, style: AppTypography.cardTitle),
        const SizedBox(height: AppTokens.space4),
        Text(title, style: AppTypography.bodySmall),
        const SizedBox(height: AppTokens.space4),
        Text(
          due,
          style: AppTypography.caption.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final badges = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SurfaceStatusBadge(tone: statusTone, label: status),
        if (priorityLabel != null) ...[
          const SizedBox(height: AppTokens.space4),
          SurfaceStatusBadge(tone: priorityTone, label: priorityLabel!),
        ],
      ],
    );
    return SurfacePanel(
      semanticLabel: '$title, $subject, $due, status $status',
      // Wave 3b: below 300dp of panel width the side-by-side badges
      // squeeze the text below its longest word (320dp at 1.5x text
      // scale overflowed by up to 106px) — the badges move under the
      // text instead. At and above 300dp the row keeps its designed
      // badges-on-the-right layout.
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 300) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SurfaceIconChip(icon: Icons.assignment_outlined),
                const SizedBox(width: AppTokens.space12),
                Expanded(child: textColumn),
                const SizedBox(width: AppTokens.space8),
                badges,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SurfaceIconChip(icon: Icons.assignment_outlined),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(child: textColumn),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space4,
                children: [
                  SurfaceStatusBadge(tone: statusTone, label: status),
                  if (priorityLabel != null)
                    SurfaceStatusBadge(
                      tone: priorityTone,
                      label: priorityLabel!,
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Announcement row on a secondary surface panel: category badge, title,
/// body and date.
class SurfaceAnnouncementRow extends StatelessWidget {
  const SurfaceAnnouncementRow({
    super.key,
    required this.title,
    required this.body,
    required this.date,
    required this.category,
    this.onTap,
  });

  final String title;
  final String body;
  final String date;
  final String category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfacePanel(
      onTap: onTap,
      semanticLabel: '$title. $body. $date',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.cardTitle)),
              const SizedBox(width: AppTokens.space8),
              SurfaceStatusBadge(tone: BadgeTone.info, label: category),
            ],
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            body,
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            date,
            style: AppTypography.caption.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Person row (faculty, student) on a secondary surface panel: initials
/// avatar, name and a detail line.
class SurfacePersonRow extends StatelessWidget {
  const SurfacePersonRow({
    super.key,
    required this.name,
    required this.detail,
    this.trailing,
  });

  final String name;
  final String detail;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfacePanel(
      semanticLabel: '$name, $detail',
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              name.isEmpty ? '?' : name[0],
              style: AppTypography.cardTitle.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.cardTitle),
                const SizedBox(height: AppTokens.space4),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppTokens.space8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Alert row on a secondary surface panel: warning icon + text + optional
/// trailing badge.
class SurfaceAlertRow extends StatelessWidget {
  const SurfaceAlertRow({super.key, required this.text, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfacePanel(
      semanticLabel: text,
      child: Row(
        children: [
          Icon(Icons.warning_amber_outlined, color: theme.colorScheme.tertiary),
          const SizedBox(width: AppTokens.space12),
          Expanded(child: Text(text, style: AppTypography.body)),
          if (trailing != null) ...[
            const SizedBox(width: AppTokens.space8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Exam countdown on a primary surface card: large day count, exam name and
/// timetable note. The day count is large text (3:1) in the primary
/// colour; all body text stays onSurface / onSurfaceVariant.
class SurfaceExamCountdownCard extends StatelessWidget {
  const SurfaceExamCountdownCard({super.key, this.note});

  /// Extra line under the countdown (e.g. hall-allocation status).
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfaceCard(
      semanticLabel:
          '${DemoData.examName}, ${DemoData.examCountdownDays} days to go',
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Column(
              children: [
                Text(
                  '${DemoData.examCountdownDays}',
                  style: AppTypography.metric.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  'days to go',
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DemoData.examName, style: AppTypography.cardTitle),
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Mid-term timetable published 08 Dec 2026',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    note!,
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SurfaceIconChip(
            icon: Icons.hourglass_top,
            color: theme.colorScheme.secondary,
          ),
        ],
      ),
    );
  }
}

/// Thumb-friendly quick action tile on a secondary surface panel.
class SurfaceQuickActionTile extends StatelessWidget {
  const SurfaceQuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: SurfacePanel(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          vertical: AppTokens.space12,
          horizontal: AppTokens.space8,
        ),
        semanticLabel: label,
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: AppTokens.space4),
            Text(
              label,
              style: AppTypography.caption,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Metric tile mirroring [SurfaceMetricCard] but with a scale-down value,
/// so long values (e.g. "₹18,500.00") shrink instead of overflowing a
/// half-width card at 320dp.
class SurfaceStatTile extends StatelessWidget {
  const SurfaceStatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.subtext,
    this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtext;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    return SurfaceCard(
      semanticLabel: subtext == null
          ? '$label: $value'
          : '$label: $value, $subtext',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SurfaceIconChip(icon: icon, color: color),
          const SizedBox(height: AppTokens.space12),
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
