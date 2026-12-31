import 'package:material_ui/material_ui.dart';

import '../models/community_directory_entry.dart';
import '../models/user_account.dart';
import '../theme/app_theme.dart';

class OfficialDirectoryCard extends StatelessWidget {
  const OfficialDirectoryCard({
    super.key,
    required this.entry,
    required this.viewerRole,
    this.onCopyPhone,
    this.onEdit,
  });

  final CommunityDirectoryEntry entry;
  final UserRole viewerRole;
  final VoidCallback? onCopyPhone;
  final VoidCallback? onEdit;

  bool get _canSeePhone =>
      viewerRole == UserRole.coordinator || viewerRole == UserRole.admin;
  bool get _canSeeAdminDetails => viewerRole == UserRole.admin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = entry.isOwner ? colors.primary : AppTheme.verifiedGreen;
    final hasName = entry.hasActualDetails;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasName
              ? AppTheme.cardBorderColor(context)
              : AppTheme.pinnedAmber.withValues(alpha: 0.4),
        ),
        boxShadow: AppTheme.softShadow(context),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  gradient: entry.isOwner
                      ? AppTheme.avatarGradient
                      : const LinearGradient(
                          colors: [AppTheme.verifiedGreen, Color(0xFF14B8A6)],
                        ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  entry.unitNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontStyle: hasName ? FontStyle.normal : FontStyle.italic,
                        color: hasName
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.buildingNumber} · ${entry.unitLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.isOwner ? 'Owner' : 'Rented',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _MetaChip(
                icon: Icons.apartment_rounded,
                label: entry.buildingName,
              ),
              if (_canSeePhone && entry.familyCount > 0)
                _MetaChip(
                  icon: Icons.people_rounded,
                  label:
                      '${entry.familyCount} member${entry.familyCount == 1 ? '' : 's'}',
                ),
              if (!hasName)
                const _MetaChip(
                  icon: Icons.pending_outlined,
                  label: 'Awaiting actual entry',
                ),
            ],
          ),
          if (_canSeePhone && entry.phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.phone_rounded, size: 15, color: colors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    entry.phone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                if (onCopyPhone != null)
                  IconButton(
                    tooltip: 'Copy phone',
                    visualDensity: VisualDensity.compact,
                    onPressed: onCopyPhone,
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: colors.primary,
                    ),
                  ),
              ],
            ),
          ],
          if (_canSeeAdminDetails && hasName) ...[
            if (entry.email.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Email: ${entry.email}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (entry.address.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Address: ${entry.address}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (entry.isOwner &&
                (entry.purchaseDate.isNotEmpty ||
                    entry.deedReference.isNotEmpty))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  [
                    if (entry.purchaseDate.isNotEmpty)
                      'Date: ${entry.purchaseDate}',
                    if (entry.deedReference.isNotEmpty)
                      'Deed: ${entry.deedReference}',
                  ].join('  ·  '),
                  style: theme.textTheme.labelSmall,
                ),
              ),
            if (entry.isRentedFamily &&
                (entry.leaseStartDate.isNotEmpty ||
                    entry.monthlyRent.isNotEmpty ||
                    entry.securityDeposit.isNotEmpty))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  [
                    if (entry.leaseStartDate.isNotEmpty)
                      'Lease: ${entry.leaseStartDate}',
                    if (entry.monthlyRent.isNotEmpty)
                      'Rent: ${entry.monthlyRent}',
                    if (entry.securityDeposit.isNotEmpty)
                      'Deposit: ${entry.securityDeposit}',
                  ].join('  ·  '),
                  style: theme.textTheme.labelSmall,
                ),
              ),
            if (entry.emergencyContact.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Emergency: ${entry.emergencyContact}',
                  style: theme.textTheme.labelSmall,
                ),
              ),
            if (entry.notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Notes: ${entry.notes}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                _canSeeAdminDetails
                    ? Icons.admin_panel_settings_rounded
                    : _canSeePhone
                        ? Icons.verified_user_outlined
                        : Icons.privacy_tip_outlined,
                size: 14,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _canSeeAdminDetails
                      ? 'Admin: full residential details visible'
                      : _canSeePhone
                          ? 'Coordinator: contact visible, private notes hidden'
                          : 'Resident view: phone & private details hidden',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: Icon(
                    hasName ? Icons.edit_rounded : Icons.person_add_alt_1_rounded,
                    size: 15,
                  ),
                  label: Text(hasName ? 'Edit' : 'Enter Details'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colors.onSurfaceVariant),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
