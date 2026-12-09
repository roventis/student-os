import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo_data.dart';
import '../../core/models/user_role.dart';
import '../../core/providers/onboarding_provider.dart';
import '../../core/providers/role_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/academic_calc.dart';
import '../../features/dashboards/dashboard_widgets.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';

/// Profile tab: who is signed in (demo), role, institution, and actions:
/// switch role, settings, sign out (back to onboarding).
///
/// The identity header is a surface surface profile card; the role is
/// shown as an info badge (primary body text on surface would fall below
/// 4.5:1 in dark mode — see DESIGN_SYSTEM §1e). Account and academic
/// details sit on surface cards.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await SurfaceDialog.show<bool>(
      context,
      title: const Text('Sign out?'),
      content: const Text(
        'You will return to onboarding. Your demo role choice will be '
        'cleared.',
      ),
      semanticLabel: 'Sign out?',
      actions: [
        TextButton(
          // The dialog lives on the root navigator (showDialog's
          // useRootNavigator default); the screen sits under go_router's
          // branch navigator, so a plain Navigator.of(context).pop()
          // would pop the page, not the dialog.
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
          child: const Text('Sign out'),
        ),
      ],
    );
    if (confirmed == true) {
      await ref.read(roleProvider.notifier).clear();
      await ref.read(onboardingProvider.notifier).reset();
      if (context.mounted) context.go('/onboarding');
    }
  }

  /// Two initials from a display name ("Aarav Sharma" → "AS").
  /// "Parent of Aarav Sharma" shows the linked student's initials.
  String _initialsFor(String name) {
    final display = name.startsWith('Parent of ')
        ? name.substring('Parent of '.length)
        : name;
    final parts = display.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final role = ref.watch(roleProvider);
    final name = role == UserRole.faculty
        ? DemoData.facultyName
        : role == UserRole.parent
        ? 'Parent of ${DemoData.studentName}'
        : DemoData.studentName;
    // Inside the app shell: transparent so the shell's surface background
    // shows through the surface panels.
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const SurfaceAppBar(title: Text('Profile')),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBanner(),
              const SizedBox(height: AppTokens.space16),
              SurfaceProfileCard(
                name: name,
                initials: _initialsFor(name),
                subtitle: DemoData.institutionName,
                trailing: role == null
                    ? null
                    : SurfaceStatusBadge(
                        tone: BadgeTone.info,
                        label: role.displayName,
                      ),
              ),
              if (role == UserRole.student || role == UserRole.parent) ...[
                const SizedBox(height: AppTokens.space16),
                SectionHeader(title: 'Fees'),
                const SizedBox(height: AppTokens.space8),
                SurfaceCard(
                  semanticLabel:
                      'Fee balance 18500 rupees, due 15 December 2026',
                  child: Row(
                    children: [
                      const SurfaceIconChip(icon: Icons.receipt_long_outlined),
                      const SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Fee balance', style: AppTypography.cardTitle),
                            const SizedBox(height: AppTokens.space4),
                            Text(
                              '₹18,500 due 15 Dec 2026',
                              style: AppTypography.bodySmall.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppTokens.space4),
                            Text(
                              'Demo balance, not a bill. Fee payment '
                              'arrives in Phase 6.',
                              style: AppTypography.bodySmall.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SurfaceStatusBadge(
                        tone: BadgeTone.warning,
                        label: 'Due soon',
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppTokens.space16),
              SectionHeader(title: 'Account'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space16,
                  vertical: AppTokens.space8,
                ),
                child: Column(
                  children: [
                    _ActionRow(
                      icon: Icons.swap_horiz_outlined,
                      title: 'Switch role',
                      subtitle: 'Preview another dashboard',
                      onTap: () => context.push('/role-picker'),
                    ),
                    const Divider(height: 1),
                    _ActionRow(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      subtitle: 'Theme, offline demo, about',
                      onTap: () => context.push('/settings'),
                    ),
                    const Divider(height: 1),
                    _ActionRow(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      subtitle: 'Announcements and alerts',
                      onTap: () => context.push('/notifications'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              SectionHeader(title: 'Academic information'),
              const SizedBox(height: AppTokens.space8),
              SurfaceCard(
                child: Column(
                  children: [
                    _InfoRow(
                      label: 'Institution',
                      value: DemoData.institutionName,
                    ),
                    const SizedBox(height: AppTokens.space12),
                    _InfoRow(
                      label: 'Academic year',
                      value: DemoData.academicYear,
                    ),
                    const SizedBox(height: AppTokens.space12),
                    _InfoRow(
                      label: 'Role',
                      value: role?.description ?? 'No role selected',
                    ),
                    ..._roleRows(role),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _signOut(context, ref),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Text(
                'Student OS 0.1.0 · Roventis Technologies · Phase 1 demo. '
                'Sign-in, backend sync and real records arrive in Phase 2.',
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

  /// Demo academic rows for the current role. All values come from
  /// [DemoData] and are labelled as demo by the banner above.
  List<Widget> _roleRows(UserRole? role) {
    switch (role) {
      case UserRole.student:
        final percent = attendancePercentage(
          attended: DemoData.attendanceAttended,
          total: DemoData.attendanceTotal,
        ).round();
        return [
          const SizedBox(height: AppTokens.space12),
          _InfoRow(
            label: 'Attendance',
            value:
                '${DemoData.attendanceAttended} of '
                '${DemoData.attendanceTotal} classes · $percent%',
          ),
          const SizedBox(height: AppTokens.space12),
          _InfoRow(
            label: 'Study streak',
            value: '${DemoData.studyStreakDays} days',
          ),
          const SizedBox(height: AppTokens.space12),
          _InfoRow(
            label: 'Next exam',
            value:
                '${DemoData.examName} · in ${DemoData.examCountdownDays} days',
          ),
        ];
      case UserRole.faculty:
        return [
          const SizedBox(height: AppTokens.space12),
          _InfoRow(
            label: 'Classes today',
            value: '${DemoData.todaysClasses.length} classes',
          ),
          const SizedBox(height: AppTokens.space12),
          _InfoRow(
            label: 'Pending evaluations',
            value: '${DemoData.pendingEvaluations}',
          ),
          const SizedBox(height: AppTokens.space12),
          _InfoRow(
            label: 'Assignments to review',
            value: '${DemoData.assignmentsToReview}',
          ),
        ];
      case UserRole.parent:
        return [
          const SizedBox(height: AppTokens.space12),
          _InfoRow(label: 'Linked student', value: DemoData.studentName),
          const SizedBox(height: AppTokens.space12),
          const _InfoRow(label: 'Fee balance', value: '₹18,500'),
        ];
      case UserRole.superAdmin:
      case UserRole.institutionAdmin:
      case UserRole.principal:
      case UserRole.hod:
        return [
          const SizedBox(height: AppTokens.space12),
          _InfoRow(label: 'Total students', value: '${DemoData.totalStudents}'),
          const SizedBox(height: AppTokens.space12),
          _InfoRow(label: 'Total faculty', value: '${DemoData.totalFaculty}'),
          const SizedBox(height: AppTokens.space12),
          _InfoRow(
            label: 'Institution attendance',
            value: '${DemoData.institutionAttendance}%',
          ),
        ];
      case null:
        return [];
    }
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusS),
        // Wave 3b: no fixed height — at 1.3x/1.5x text scale the
        // title or subtitle wraps to two lines, and a 56dp box
        // overflowed by up to 42px. Padding lets the row grow.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.space12),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.cardTitle),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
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
