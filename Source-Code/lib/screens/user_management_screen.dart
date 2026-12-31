import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/user_account.dart';
import '../providers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key, required this.authController});

  final AuthController authController;

  void _showFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _changeRole(
    BuildContext context,
    UserAccount account,
    UserRole newRole,
  ) async {
    final err = await authController.updateUserRole(account.id, newRole);
    if (!context.mounted) return;
    _showFeedback(
      context,
      err ?? 'Updated ${account.fullName} to ${newRole.label}',
    );
  }

  Future<void> _toggleActive(BuildContext context, UserAccount account) async {
    final err = await authController.toggleUserActive(account.id);
    if (!context.mounted) return;
    _showFeedback(
      context,
      err ??
          '${account.fullName} is now ${account.isActive ? 'inactive' : 'active'}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authController,
      builder: (context, _) {
        if (!authController.permissions.canManageUsers) {
          return Scaffold(
            appBar: AppBar(title: const Text('Manage Users & Roles')),
            body: const EmptyState(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Administrator access required',
              message:
                  'Only administrators can view registered accounts, approve coordinators, or update roles.',
            ),
          );
        }

        final users = authController.users;
        final currentId = authController.currentUser?.id;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Manage Users & Roles')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  itemCount: users.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final isSelf = user.id == currentId;
                    final pendingCoord =
                        user.requestedCoordinator && user.role == UserRole.resident;

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: pendingCoord
                              ? AppTheme.pinnedAmber.withValues(alpha: 0.55)
                              : AppTheme.cardBorderColor(context),
                        ),
                        boxShadow: AppTheme.softShadow(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  gradient: user.isActive
                                      ? AppTheme.avatarGradient
                                      : null,
                                  color: user.isActive
                                      ? null
                                      : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  Formatters.initials(user.fullName),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: user.isActive
                                        ? Colors.white
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isSelf
                                          ? '${user.fullName} (You)'
                                          : user.fullName,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${user.email} · ${user.phone}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      user.unitLabel,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: user.isActive
                                      ? AppTheme.verifiedGreen
                                          .withValues(alpha: 0.14)
                                      : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  user.isActive ? 'Active' : 'Inactive',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: user.isActive
                                        ? AppTheme.verifiedGreen
                                        : colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (pendingCoord) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.pinnedAmber
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    'Requested Owner / Coordinator access',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.pinnedAmber,
                                    ),
                                  ),
                                  FilledButton.tonal(
                                    onPressed: () async {
                                      final err = await authController
                                          .approveCoordinatorRequest(user.id);
                                      if (!context.mounted) return;
                                      _showFeedback(
                                        context,
                                        err ??
                                            'Approved ${user.fullName} as Owner / Coordinator',
                                      );
                                    },
                                    child: const Text('Approve'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final err = await authController
                                          .declineCoordinatorRequest(user.id);
                                      if (!context.mounted) return;
                                      _showFeedback(
                                        context,
                                        err ?? 'Declined coordinator request',
                                      );
                                    },
                                    child: const Text('Decline'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: 220,
                                child: DropdownButtonFormField<UserRole>(
                                  key: ValueKey<String>(
                                    '${user.id}-${user.role.name}',
                                  ),
                                  initialValue: user.role,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Role',
                                    isDense: true,
                                  ),
                                  items: UserRole.values
                                      .map(
                                        (role) => DropdownMenuItem<UserRole>(
                                          value: role,
                                          child: Text(role.label),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (role) {
                                    if (role != null && role != user.role) {
                                      _changeRole(context, user, role);
                                    }
                                  },
                                ),
                              ),
                              if (!isSelf)
                                OutlinedButton.icon(
                                  onPressed: () => _toggleActive(context, user),
                                  icon: Icon(
                                    user.isActive
                                        ? Icons.block_rounded
                                        : Icons.check_circle_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    user.isActive ? 'Deactivate' : 'Activate',
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
