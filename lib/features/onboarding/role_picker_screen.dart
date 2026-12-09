import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/user_role.dart';
import '../../core/providers/role_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/demo_banner.dart';
import '../../shared/widgets/surface/surface.dart';
import '../../shared/widgets/motion.dart';

const _roleIcons = {
  UserRole.superAdmin: Icons.admin_panel_settings_outlined,
  UserRole.institutionAdmin: Icons.domain_outlined,
  UserRole.principal: Icons.account_balance_outlined,
  UserRole.hod: Icons.group_outlined,
  UserRole.faculty: Icons.person_outline,
  UserRole.student: Icons.school_outlined,
  UserRole.parent: Icons.family_restroom_outlined,
};

/// Role picker: the user chooses one of the seven roles. The choice sets
/// the role provider and opens that role's home dashboard. No credentials
/// are collected in Phase 1 — login arrives in Phase 2.
///
/// A single tap selects and continues: the tapped card shows its selected
/// state (primary border + check) while the choice is saved, then the
/// dashboard opens. Each role is a surface surface card with its own icon.
class RolePickerScreen extends ConsumerStatefulWidget {
  const RolePickerScreen({super.key});

  @override
  ConsumerState<RolePickerScreen> createState() => _RolePickerScreenState();
}

class _RolePickerScreenState extends ConsumerState<RolePickerScreen> {
  UserRole? _selected;

  Future<void> _pick(UserRole role) async {
    if (_selected != null) return;
    setState(() => _selected = role);
    await ref.read(roleProvider.notifier).select(role);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background.
    return SurfaceScaffold(
      appBar: const SurfaceAppBar(title: Text('Student OS')),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SurfaceSurface(
                      padding: const EdgeInsets.all(AppTokens.space16),
                      borderRadius: BorderRadius.circular(AppTokens.radiusHero),
                      child: Icon(
                        Icons.school_outlined,
                        size: 36,
                        color: theme.colorScheme.primary,
                        semanticLabel: 'Student OS',
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    Semantics(
                      header: true,
                      child: Text(
                        'Who are you?',
                        style: AppTypography.pageTitle,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      'Pick your role to see your dashboard. Sign-in arrives in '
                      'Phase 2 — this demo uses local role selection only.',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              const DemoBanner(),
              const SizedBox(height: AppTokens.space16),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: UserRole.values.length,
                itemBuilder: (context, index) {
                  final role = UserRole.values[index];
                  final isSelected = _selected == role;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space12),
                    child: _RoleCard(
                      role: role,
                      icon: _roleIcons[role]!,
                      isSelected: isSelected,
                      onTap: () => _pick(role),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppTokens.space8),
              Text(
                'Roles are demo-only in Phase 1. Real permissions are '
                'enforced by the backend in Phase 2.',
                style: AppTypography.caption.copyWith(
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
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final UserRole role;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = SurfacePanel(
      onTap: onTap,
      semanticLabel: '${role.displayName}. ${role.description}',
      child: Row(
        children: [
          AnimatedContainer(
            duration: AppMotion.press,
            width: AppTokens.minTouchTarget,
            height: AppTokens.minTouchTarget,
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppTokens.radiusS),
            ),
            child: Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: AppTokens.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(role.displayName, style: AppTypography.cardTitle),
                const SizedBox(height: AppTokens.space4),
                Text(
                  role.description,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          AnimatedSwitcher(
            duration: AppMotion.press,
            child: isSelected
                ? Container(
                    key: const ValueKey('selected'),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      size: 18,
                      color: theme.colorScheme.onPrimary,
                      semanticLabel: 'Selected',
                    ),
                  )
                : Icon(
                    Icons.chevron_right,
                    key: const ValueKey('chevron'),
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
          ),
        ],
      ),
    );
    if (!isSelected) return card;
    // Strong selected state: primary hairline border around the card.
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.primary, width: 2),
        borderRadius: BorderRadius.circular(AppTokens.radiusM),
      ),
      child: card,
    );
  }
}
