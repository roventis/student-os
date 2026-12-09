import 'package:flutter/material.dart';

import '../../core/models/demo_models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import 'app_card.dart';

/// Tone for [StatusBadge]. Colour is NEVER the sole signal: every badge
/// renders an icon plus text, and the fill/text pairs are the 4.5:1-safe
/// semantic container colours from [AppTokens].
enum BadgeTone { success, warning, error, info, neutral }

extension BadgeToneColors on BadgeTone {
  Color container(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return switch (this) {
      BadgeTone.success =>
        isLight
            ? AppTokens.successContainerLight
            : AppTokens.successContainerDark,
      BadgeTone.warning =>
        isLight
            ? AppTokens.warningContainerLight
            : AppTokens.warningContainerDark,
      BadgeTone.error =>
        isLight ? AppTokens.errorContainerLight : AppTokens.errorContainerDark,
      BadgeTone.info =>
        isLight ? AppTokens.infoContainerLight : AppTokens.infoContainerDark,
      BadgeTone.neutral =>
        isLight
            ? AppTokens.neutralContainerLight
            : AppTokens.neutralContainerDark,
    };
  }

  Color onContainer(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return switch (this) {
      BadgeTone.success =>
        isLight
            ? AppTokens.onSuccessContainerLight
            : AppTokens.onSuccessContainerDark,
      BadgeTone.warning =>
        isLight
            ? AppTokens.onWarningContainerLight
            : AppTokens.onWarningContainerDark,
      BadgeTone.error =>
        isLight
            ? AppTokens.onErrorContainerLight
            : AppTokens.onErrorContainerDark,
      BadgeTone.info =>
        isLight
            ? AppTokens.onInfoContainerLight
            : AppTokens.onInfoContainerDark,
      BadgeTone.neutral =>
        isLight
            ? AppTokens.onNeutralContainerLight
            : AppTokens.onNeutralContainerDark,
    };
  }

  IconData get icon => switch (this) {
    BadgeTone.success => Icons.check_circle_outline,
    BadgeTone.warning => Icons.warning_amber_outlined,
    BadgeTone.error => Icons.error_outline,
    BadgeTone.info => Icons.info_outline,
    BadgeTone.neutral => Icons.circle_outlined,
  };
}

/// Pill badge with an icon and a text label. Used for statuses, priorities
/// and deltas.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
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
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? tone.icon, size: 14, color: color),
            const SizedBox(width: AppTokens.space4),
            // Wave 4: the label must shrink instead of overflowing its
            // parent (a "High priority" badge overflowed by 28px at
            // 320dp / 1.5x text inside the assignment row's Wrap).
            // Short labels are unaffected — Flexible only caps the
            // width when the parent runs out of room.
            Flexible(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Assignment priority. Icon + tone, never colour alone.
/// (The enum itself lives in `core/models/demo_models.dart`; this
/// extension is its presentation mapping.)
extension _PriorityStyle on AssignmentPriority {
  String get label => switch (this) {
    AssignmentPriority.low => 'Low',
    AssignmentPriority.medium => 'Medium',
    AssignmentPriority.high => 'High',
  };

  IconData get icon => switch (this) {
    AssignmentPriority.low => Icons.arrow_downward,
    AssignmentPriority.medium => Icons.remove,
    AssignmentPriority.high => Icons.arrow_upward,
  };

  BadgeTone get tone => switch (this) {
    AssignmentPriority.low => BadgeTone.neutral,
    AssignmentPriority.medium => BadgeTone.warning,
    AssignmentPriority.high => BadgeTone.error,
  };
}

/// Assignment row: subject, title, due date, status badge and priority.
class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    super.key,
    required this.subject,
    required this.title,
    required this.due,
    required this.status,
    required this.statusTone,
    this.priority = AssignmentPriority.medium,
    this.onTap,
  });

  final String subject;
  final String title;

  /// Due date text, e.g. "Due Fri, 12 Dec".
  final String due;
  final String status;
  final BadgeTone statusTone;
  final AssignmentPriority priority;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppTokens.space16),
      semanticLabel:
          '$title, $subject, $due, $status, '
          '${priority.label} priority',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  subject,
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              StatusBadge(tone: statusTone, label: status),
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          Text(title, style: AppTypography.cardTitle),
          const SizedBox(height: AppTokens.space8),
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppTokens.space4),
              Expanded(
                child: Text(
                  due,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              StatusBadge(
                tone: priority.tone,
                label: priority.label,
                icon: priority.icon,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One timetable row: time block, subject, faculty and room. The
/// [isCurrent] class gets a primary leading edge and a "Now" badge.
/// [accent] tints the time and a subject dot with the screen's
/// subject→colour mapping; null keeps the default primary styling.
class TimetableItem extends StatelessWidget {
  const TimetableItem({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.faculty,
    required this.room,
    this.isCurrent = false,
    this.accent,
    this.onTap,
  });

  final String startTime;
  final String endTime;
  final String subject;
  final String faculty;
  final String room;
  final bool isCurrent;

  /// Subject colour from the owning screen's single subject→colour map.
  final Color? accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = accent ?? theme.colorScheme.primary;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppTokens.space12),
      semanticLabel: isCurrent
          ? 'Now: $subject, $startTime to $endTime, $faculty, $room'
          : '$subject, $startTime to $endTime, $faculty, $room',
      child: Row(
        children: [
          if (isCurrent)
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              ),
            ),
          if (isCurrent) const SizedBox(width: AppTokens.space12),
          SizedBox(
            width: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  startTime,
                  style: AppTypography.label.copyWith(color: accentColor),
                ),
                Text(
                  endTime,
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (accent != null) ...[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                    ],
                    Expanded(
                      child: Text(subject, style: AppTypography.cardTitle),
                    ),
                    if (isCurrent)
                      const StatusBadge(tone: BadgeTone.info, label: 'Now'),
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
        ],
      ),
    );
  }
}

/// Subject card: avatar initial, name, code/faculty and optional progress.
class SubjectCard extends StatelessWidget {
  const SubjectCard({
    super.key,
    required this.name,
    this.code,
    this.faculty,
    this.progress,
    this.onTap,
  });

  final String name;
  final String? code;
  final String? faculty;

  /// Completion 0.0–1.0; hidden when null.
  final double? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = [
      if (code != null) code!,
      if (faculty != null) faculty!,
    ].join(' · ');
    return AppCard(
      onTap: onTap,
      semanticLabel: progress == null
          ? name
          : '$name, ${(progress!.clamp(0.0, 1.0) * 100).round()}% complete',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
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
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: AppTokens.space12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              '${(progress!.clamp(0.0, 1.0) * 100).round()}% complete',
              style: AppTypography.caption.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Faculty card: initials avatar, name, department and optional contact rows.
class FacultyCard extends StatelessWidget {
  const FacultyCard({
    super.key,
    required this.name,
    required this.department,
    this.email,
    this.phone,
    this.onTap,
  });

  final String name;
  final String department;
  final String? email;
  final String? phone;
  final VoidCallback? onTap;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      semanticLabel: '$name, $department',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.secondaryContainer,
                child: Text(
                  _initials,
                  style: AppTypography.cardTitle.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTypography.cardTitle),
                    Text(
                      department,
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (email != null || phone != null) ...[
            const SizedBox(height: AppTokens.space12),
            if (email != null)
              _ContactRow(icon: Icons.email_outlined, text: email!),
            if (email != null && phone != null)
              const SizedBox(height: AppTokens.space8),
            if (phone != null)
              _ContactRow(icon: Icons.phone_outlined, text: phone!),
          ],
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppTokens.space8),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Announcement card: title, body, date and optional category badge.
class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({
    super.key,
    required this.title,
    required this.body,
    required this.date,
    this.category,
    this.onTap,
  });

  final String title;
  final String body;
  final String date;
  final String? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      semanticLabel: '$title. $body. $date',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.cardTitle)),
              if (category != null) ...[
                const SizedBox(width: AppTokens.space8),
                StatusBadge(tone: BadgeTone.neutral, label: category!),
              ],
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            body,
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppTokens.space8),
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

/// Notification list row: unread dot + icon, title, body and timestamp.
/// Unread items show a filled primary dot and a semibold title; read items
/// show neither — state is never conveyed by colour alone.
class NotificationItem extends StatelessWidget {
  const NotificationItem({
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
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space12,
      ),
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
    final tile = Semantics(
      label: isRead
          ? '$title. $body. $timestamp'
          : 'Unread. $title. $body. $timestamp',
      button: onTap != null,
      child: content,
    );
    if (onTap == null) return tile;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.radiusM),
      child: tile,
    );
  }
}
