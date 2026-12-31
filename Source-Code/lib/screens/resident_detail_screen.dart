import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/resident.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';

class ResidentDetailScreen extends StatelessWidget {
  const ResidentDetailScreen({
    super.key,
    required this.controller,
    required this.authController,
    required this.residentId,
  });

  final CommunityController controller;
  final AuthController authController;
  final String residentId;

  Future<void> _copyText(BuildContext context, String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label')),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Resident resident) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete resident record?'),
        content: Text(
          'Remove ${resident.fullName} (${resident.unitLabel}) from the community directory?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.emergencyRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final removed = await controller.deleteResident(resident.id);
    if (removed == null) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed ${removed.fullName}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => controller.restoreResident(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final resident = controller.residentById(residentId);
        if (resident == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Resident Profile')),
            body: EmptyState(
              icon: Icons.person_off_rounded,
              title: 'Record not found',
              message: 'This resident entry may have been removed.',
              actionLabel: 'Back to Directory',
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final currentUser = authController.currentUser;
        final perms = authController.permissions;
        final canEdit =
            currentUser != null && perms.canEditResident(currentUser, resident);
        final canToggleStatus = perms.canVerifyOrToggleStatus;
        final canDelete = perms.canDeleteResident;
        final canViewPersonalPhone = perms.canAccessAdminManagement;

        final contactCard = _DetailSection(
          icon: canViewPersonalPhone
              ? Icons.contact_phone_rounded
              : Icons.privacy_tip_outlined,
          title: 'Contact Information',
          children: canViewPersonalPhone
              ? [
                  _DetailRow(
                    icon: Icons.phone_rounded,
                    label: 'Primary Phone',
                    value: resident.phone,
                    onCopy: () =>
                        _copyText(context, 'primary phone', resident.phone),
                  ),
                  if (resident.altPhone.isNotEmpty)
                    _DetailRow(
                      icon: Icons.phone_in_talk_rounded,
                      label: 'Alternate / Intercom',
                      value: resident.altPhone,
                      onCopy: () => _copyText(
                        context,
                        'alternate phone',
                        resident.altPhone,
                      ),
                    ),
                  if (resident.email.isNotEmpty)
                    _DetailRow(
                      icon: Icons.email_rounded,
                      label: 'Email',
                      value: resident.email,
                      onCopy: () =>
                          _copyText(context, 'email address', resident.email),
                    ),
                ]
              : [
                  const _DetailRow(
                    icon: Icons.lock_outline_rounded,
                    label: 'Personal Contact Private',
                    value:
                        'Phone numbers for owners and residents are hidden. Use Call Portal for verified service providers.',
                  ),
                ],
        );

        final emergencyCard = canViewPersonalPhone &&
                (resident.emergencyContactName.isNotEmpty ||
                    resident.emergencyContactPhone.isNotEmpty)
            ? _DetailSection(
                icon: Icons.emergency_rounded,
                iconColor: AppTheme.emergencyRed,
                title: 'Emergency Contact',
                children: [
                  if (resident.emergencyContactName.isNotEmpty)
                    _DetailRow(
                      icon: Icons.health_and_safety_rounded,
                      label: 'Contact Person',
                      value: resident.emergencyContactName,
                    ),
                  if (resident.emergencyContactPhone.isNotEmpty)
                    _DetailRow(
                      icon: Icons.phone_rounded,
                      label: 'Emergency Phone',
                      value: resident.emergencyContactPhone,
                      onCopy: () => _copyText(
                        context,
                        'emergency phone',
                        resident.emergencyContactPhone,
                      ),
                    ),
                ],
              )
            : null;

        final householdCard = _DetailSection(
          icon: Icons.home_work_rounded,
          title: 'Household & Community Details',
          children: [
            const _DetailRow(
              icon: Icons.lock_rounded,
              label: 'Community Location (Fixed)',
              value: AppConstants.location,
            ),
            _DetailRow(
              icon: Icons.apartment_rounded,
              label: 'Block / Zone',
              value: resident.block,
            ),
            _DetailRow(
              icon: Icons.door_front_door_rounded,
              label: 'Door / Plot Number',
              value: resident.doorNumber,
            ),
            _DetailRow(
              icon: Icons.family_restroom_rounded,
              label: 'Family Members',
              value: '${resident.familyCount}',
            ),
            if (resident.occupation.isNotEmpty)
              _DetailRow(
                icon: Icons.work_rounded,
                label: 'Occupation',
                value: resident.occupation,
              ),
            if (resident.vehicleNumber.isNotEmpty)
              _DetailRow(
                icon: Icons.directions_car_rounded,
                label: 'Vehicle Number',
                value: resident.vehicleNumber,
                onCopy: () => _copyText(
                  context,
                  'vehicle number',
                  resident.vehicleNumber,
                ),
              ),
          ],
        );

        final notesCard = resident.notes.isNotEmpty
            ? _DetailSection(
                icon: Icons.notes_rounded,
                title: 'Directory Notes',
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      resident.notes,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              )
            : null;

        final statusCard = Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.cardBorderColor(context)),
            boxShadow: AppTheme.softShadow(context),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text(
                  'Verified directory record',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  canToggleStatus
                      ? 'Mark once phone and door details are confirmed'
                      : 'Only owners/coordinators or admins can verify records',
                ),
                value: resident.isVerified,
                onChanged: canToggleStatus
                    ? (_) => controller.toggleVerified(resident.id)
                    : null,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text(
                  'Active resident',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  canToggleStatus
                      ? 'Turn off if household is temporarily away'
                      : 'Managed by owners/coordinators or admins',
                ),
                value: resident.isActive,
                onChanged: canToggleStatus
                    ? (_) => controller.toggleActive(resident.id)
                    : null,
              ),
            ],
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Resident Profile'),
            actions: [
              IconButton(
                tooltip: resident.isFavorite
                    ? 'Remove favorite'
                    : 'Add to favorites',
                onPressed: () => controller.toggleFavorite(resident.id),
                icon: Icon(
                  resident.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: resident.isFavorite ? AppTheme.pinnedAmber : null,
                ),
              ),
              if (canEdit)
                IconButton(
                  tooltip: 'Edit resident',
                  onPressed: () => AppRoutes.openResidentForm(
                    context,
                    controller: controller,
                    authController: authController,
                    existing: resident,
                  ),
                  icon: const Icon(Icons.edit_rounded),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 860;
                    final hPad = isWide ? 24.0 : 16.0;

                    return ListView(
                      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
                      children: [
                        Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            gradient: AppTheme.heroGradient(context),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x241565C0),
                                blurRadius: 20,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(isWide ? 28 : 22),
                            child: Column(
                              children: [
                                Container(
                                  width: 78,
                                  height: 78,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.65),
                                      width: 2.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    Formatters.initials(resident.fullName),
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        resident.fullName,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (resident.isVerified) ...[
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.verified_rounded,
                                        size: 22,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  resident.unitLabel,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    _HeaderPill(label: resident.residencyType),
                                    _HeaderPill(label: resident.role),
                                    _HeaderPill(
                                      label: resident.isActive
                                          ? 'Active'
                                          : 'Inactive',
                                    ),
                                    if (resident.bloodGroup.isNotEmpty)
                                      _HeaderPill(
                                        label: 'Blood ${resident.bloodGroup}',
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    if (canViewPersonalPhone)
                                      FilledButton.icon(
                                        onPressed: () => _copyText(
                                          context,
                                          'phone number',
                                          resident.phone,
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: AppTheme.royalBlue,
                                        ),
                                        icon: const Icon(Icons.copy_rounded),
                                        label: const Text('Copy Phone'),
                                      ),
                                    OutlinedButton.icon(
                                      onPressed: () => _copyText(
                                        context,
                                        'contact card',
                                        Formatters.residentShareCard(
                                          resident,
                                          includePhones: canViewPersonalPhone,
                                        ),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor:
                                            Colors.white.withValues(alpha: 0.12),
                                        side: BorderSide(
                                          color: Colors.white
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                      icon: const Icon(Icons.badge_rounded),
                                      label: const Text('Copy Card'),
                                    ),
                                    if (canEdit)
                                      OutlinedButton.icon(
                                        onPressed: () =>
                                            AppRoutes.openResidentForm(
                                          context,
                                          controller: controller,
                                          authController: authController,
                                          existing: resident,
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: BorderSide(
                                            color: Colors.white
                                                .withValues(alpha: 0.45),
                                          ),
                                        ),
                                        icon: const Icon(Icons.edit_rounded),
                                        label: const Text('Edit'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    contactCard,
                                    if (emergencyCard != null) ...[
                                      const SizedBox(height: 14),
                                      emergencyCard,
                                    ],
                                    const SizedBox(height: 14),
                                    statusCard,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  children: [
                                    householdCard,
                                    if (notesCard != null) ...[
                                      const SizedBox(height: 14),
                                      notesCard,
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          )
                        else ...[
                          contactCard,
                          const SizedBox(height: 14),
                          householdCard,
                          if (emergencyCard != null) ...[
                            const SizedBox(height: 14),
                            emergencyCard,
                          ],
                          if (notesCard != null) ...[
                            const SizedBox(height: 14),
                            notesCard,
                          ],
                          const SizedBox(height: 14),
                          statusCard,
                        ],
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            'Last updated: ${Formatters.fullDate(resident.updatedAt)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (canDelete) ...[
                          const SizedBox(height: 16),
                          Center(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _confirmDelete(context, resident),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.emergencyRed,
                                side: BorderSide(
                                  color: AppTheme.emergencyRed
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Delete Resident Record'),
                            ),
                          ),
                        ],
                      ],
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

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.children,
    this.iconColor,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = iconColor ?? colors.primary;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 17, color: tint),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              tooltip: 'Copy $label',
              visualDensity: VisualDensity.compact,
              onPressed: onCopy,
              icon: Icon(
                Icons.copy_rounded,
                size: 18,
                color: colors.primary,
              ),
            ),
        ],
      ),
    );
  }
}
