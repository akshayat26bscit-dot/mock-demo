import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_constants.dart';
import '../models/resident.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';

class ResidentDetailScreen extends StatelessWidget {
  const ResidentDetailScreen({
    super.key,
    required this.controller,
    required this.residentId,
  });

  final CommunityController controller;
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
              icon: Icons.person_off_outlined,
              title: 'Record not found',
              message: 'This resident entry may have been removed.',
              actionLabel: 'Back to Directory',
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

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
                  resident.isFavorite ? Icons.star : Icons.star_outline,
                  color: resident.isFavorite ? AppTheme.hillAccent : null,
                ),
              ),
              IconButton(
                tooltip: 'Edit resident',
                onPressed: () => AppRoutes.openResidentForm(
                  context,
                  controller: controller,
                  existing: resident,
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.onPrimaryContainer,
                              child: Text(
                                Formatters.initials(resident.fullName),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    resident.fullName,
                                    textAlign: TextAlign.center,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (resident.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified,
                                    size: 20,
                                    color: AppTheme.verifiedGreen,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              resident.unitLabel,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                _StatusPill(
                                  label: resident.residencyType,
                                  bg: colors.secondaryContainer,
                                  fg: colors.onSecondaryContainer,
                                ),
                                _StatusPill(
                                  label: resident.role,
                                  bg: colors.primaryContainer,
                                  fg: colors.onPrimaryContainer,
                                ),
                                _StatusPill(
                                  label:
                                      resident.isActive ? 'Active' : 'Inactive',
                                  bg: resident.isActive
                                      ? AppTheme.verifiedGreen
                                          .withValues(alpha: 0.14)
                                      : colors.surfaceContainerHighest,
                                  fg: resident.isActive
                                      ? AppTheme.verifiedGreen
                                      : colors.onSurfaceVariant,
                                ),
                                if (resident.bloodGroup.isNotEmpty)
                                  _StatusPill(
                                    label: 'Blood ${resident.bloodGroup}',
                                    bg: AppTheme.emergencyRed
                                        .withValues(alpha: 0.12),
                                    fg: AppTheme.emergencyRed,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: [
                                FilledButton.icon(
                                  onPressed: () => _copyText(
                                    context,
                                    'phone number',
                                    resident.phone,
                                  ),
                                  icon: const Icon(Icons.copy_outlined),
                                  label: const Text('Copy Phone'),
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: () => _copyText(
                                    context,
                                    'contact card',
                                    Formatters.residentShareCard(resident),
                                  ),
                                  icon: const Icon(Icons.badge_outlined),
                                  label: const Text('Copy Card'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => AppRoutes.openResidentForm(
                                    context,
                                    controller: controller,
                                    existing: resident,
                                  ),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Edit'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _DetailSection(
                      title: 'Contact Information',
                      children: [
                        _DetailRow(
                          icon: Icons.phone_outlined,
                          label: 'Primary Phone',
                          value: resident.phone,
                          onCopy: () => _copyText(
                            context,
                            'primary phone',
                            resident.phone,
                          ),
                        ),
                        if (resident.altPhone.isNotEmpty)
                          _DetailRow(
                            icon: Icons.phone_in_talk_outlined,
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
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: resident.email,
                            onCopy: () => _copyText(
                              context,
                              'email address',
                              resident.email,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _DetailSection(
                      title: 'Household & Community Details',
                      children: [
                        _DetailRow(
                          icon: Icons.apartment_outlined,
                          label: 'Block / Zone',
                          value: resident.block,
                        ),
                        _DetailRow(
                          icon: Icons.door_front_door_outlined,
                          label: 'Door / Plot Number',
                          value: resident.doorNumber,
                        ),
                        _DetailRow(
                          icon: Icons.family_restroom_outlined,
                          label: 'Family Members',
                          value: '${resident.familyCount}',
                        ),
                        if (resident.occupation.isNotEmpty)
                          _DetailRow(
                            icon: Icons.work_outline,
                            label: 'Occupation',
                            value: resident.occupation,
                          ),
                        if (resident.vehicleNumber.isNotEmpty)
                          _DetailRow(
                            icon: Icons.directions_car_outlined,
                            label: 'Vehicle Number',
                            value: resident.vehicleNumber,
                            onCopy: () => _copyText(
                              context,
                              'vehicle number',
                              resident.vehicleNumber,
                            ),
                          ),
                      ],
                    ),
                    if (resident.emergencyContactName.isNotEmpty ||
                        resident.emergencyContactPhone.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _DetailSection(
                        title: 'Emergency Contact',
                        children: [
                          if (resident.emergencyContactName.isNotEmpty)
                            _DetailRow(
                              icon: Icons.health_and_safety_outlined,
                              label: 'Contact Person',
                              value: resident.emergencyContactName,
                            ),
                          if (resident.emergencyContactPhone.isNotEmpty)
                            _DetailRow(
                              icon: Icons.emergency_outlined,
                              label: 'Emergency Phone',
                              value: resident.emergencyContactPhone,
                              onCopy: () => _copyText(
                                context,
                                'emergency phone',
                                resident.emergencyContactPhone,
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (resident.notes.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _DetailSection(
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
                      ),
                    ],
                    const SizedBox(height: 14),
                    Card(
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Verified directory record'),
                            subtitle: const Text(
                              'Mark once phone and door details are confirmed',
                            ),
                            value: resident.isVerified,
                            onChanged: (_) =>
                                controller.toggleVerified(resident.id),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Active resident'),
                            subtitle: const Text(
                              'Turn off if household is temporarily away',
                            ),
                            value: resident.isActive,
                            onChanged: (_) =>
                                controller.toggleActive(resident.id),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        'Last updated: ${Formatters.fullDate(resident.updatedAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: () => _confirmDelete(context, resident),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.emergencyRed,
                        side: BorderSide(
                          color: AppTheme.emergencyRed.withValues(alpha: 0.5),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete Resident Record'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 6),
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
                    fontWeight: FontWeight.w600,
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
              icon: const Icon(Icons.copy_outlined, size: 18),
            ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
