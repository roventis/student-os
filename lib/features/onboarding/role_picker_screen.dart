import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/user_role.dart';
import '../../core/providers/role_provider.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';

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
class RolePickerScreen extends ConsumerWidget {
  const RolePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Student OS')),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Who are you?',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              Text(
                'Pick your role to see your dashboard. Sign-in arrives in '
                'Phase 2 — this demo uses local role selection only.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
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
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space12),
                    child: AppCard(
                      onTap: () async {
                        await ref.read(roleProvider.notifier).select(role);
                        if (context.mounted) context.go('/home');
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusS,
                              ),
                            ),
                            child: Icon(
                              _roleIcons[role],
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: AppTokens.space16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  role.displayName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppTokens.space4),
                                Text(
                                  role.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
