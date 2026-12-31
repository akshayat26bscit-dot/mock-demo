import 'package:material_ui/material_ui.dart';

import '../models/community_contact.dart';
import '../models/provider_review.dart';
import '../theme/app_theme.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.onCopyPhone,
    this.ratingSummary,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final CommunityContact contact;
  final VoidCallback onCopyPhone;
  final ProviderRatingSummary? ratingSummary;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Plumbing':
        return Icons.plumbing_rounded;
      case 'Electrical':
        return Icons.electrical_services_rounded;
      case 'Water Supply':
        return Icons.water_drop_rounded;
      case 'Cleaning':
        return Icons.cleaning_services_rounded;
      case 'Security':
        return Icons.security_rounded;
      case 'Carpentry':
        return Icons.carpenter_rounded;
      default:
        return Icons.handyman_rounded;
    }
  }

  Color _accentForCategory(ColorScheme colors, String category) {
    switch (category) {
      case 'Plumbing':
        return AppTheme.oceanBlue;
      case 'Electrical':
        return AppTheme.pinnedAmber;
      case 'Water Supply':
        return AppTheme.skyAccent;
      case 'Cleaning':
        return AppTheme.verifiedGreen;
      case 'Security':
        return AppTheme.emergencyRed;
      case 'Carpentry':
        return const Color(0xFF9A5B25);
      default:
        return colors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = _accentForCategory(colors, contact.category);
    final isPlaceholder = contact.isInactivePlaceholder;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: accent),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 14, 14, 14),
            child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _iconForCategory(contact.category),
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contact.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                contact.roleOrService,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (onEdit != null || onDelete != null)
                          PopupMenuButton<String>(
                            tooltip: 'Contact options',
                            onSelected: (value) {
                              if (value == 'edit') {
                                onEdit?.call();
                              } else if (value == 'delete') {
                                onDelete?.call();
                              }
                            },
                            itemBuilder: (context) => [
                              if (onEdit != null)
                                const PopupMenuItem<String>(
                                  value: 'edit',
                                  child: ListTile(
                                    leading: Icon(Icons.edit_outlined),
                                    title: Text('Edit'),
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                              if (onDelete != null)
                                const PopupMenuItem<String>(
                                  value: 'delete',
                                  child: ListTile(
                                    leading: Icon(Icons.delete_outline),
                                    title: Text('Delete'),
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            contact.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                        if (contact.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.verifiedGreen
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Verified',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.verifiedGreen,
                              ),
                            ),
                          )
                        else if (contact.isFictional)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.pinnedAmber
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Fictional Profile',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.pinnedAmber,
                              ),
                            ),
                          ),
                        if (ratingSummary != null &&
                            ratingSummary!.hasAnyRating)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.pinnedAmber.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 12,
                                  color: AppTheme.pinnedAmber,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  ratingSummary!.isShowingSampleOnly
                                      ? '${ratingSummary!.averageRating.toStringAsFixed(1)} · Sample'
                                      : '${ratingSummary!.averageRating.toStringAsFixed(1)} (${ratingSummary!.realReviewCount})',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.pinnedAmber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (contact.availability.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 12,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  contact.availability,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (contact.locationNote.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.place_outlined,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              contact.locationNote,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          isPlaceholder
                              ? Icons.phone_disabled_rounded
                              : Icons.phone_rounded,
                          size: 16,
                          color: isPlaceholder
                              ? colors.onSurfaceVariant
                              : accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            contact.hasPhone
                                ? (isPlaceholder
                                    ? '${contact.phone} · Inactive'
                                    : (contact.alternatePhone.isEmpty
                                        ? contact.phone
                                        : '${contact.phone}  ·  ${contact.alternatePhone}'))
                                : 'Contact details pending',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isPlaceholder
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                              fontStyle: isPlaceholder
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              color: isPlaceholder
                                  ? colors.onSurfaceVariant
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                        if (!isPlaceholder && contact.hasPhone) ...[
                          const SizedBox(width: 8),
                          FilledButton.tonalIcon(
                            onPressed: onCopyPhone,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 15),
                            label: const Text('Copy'),
                          ),
                        ] else if (onTap != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            'View Profile',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
