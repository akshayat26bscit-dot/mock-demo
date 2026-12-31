import 'package:material_ui/material_ui.dart';

import '../models/community_contact.dart';
import '../models/provider_review.dart';
import '../theme/app_theme.dart';
import 'call_portal_category_card.dart';
import 'star_rating_widgets.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.onCopyPhone,
    this.onCallNow,
    this.ratingSummary,
    this.showUnverifiedPhone = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final CommunityContact contact;
  final VoidCallback onCopyPhone;
  final VoidCallback? onCallNow;
  final ProviderRatingSummary? ratingSummary;
  final bool showUnverifiedPhone;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = CallPortalCategoryCard.accentFor(contact.category);
    final isPlaceholder = contact.isInactivePlaceholder;
    final hasVerifiedPhone = contact.hasVerifiedPhone;
    final canDisplayPhone =
        hasVerifiedPhone || isPlaceholder || showUnverifiedPhone;

    final String contactLabel;
    final Color contactAccent;
    final IconData contactIcon;
    if (hasVerifiedPhone) {
      contactLabel = 'Verified Contact Number';
      contactAccent = AppTheme.verifiedGreen;
      contactIcon = Icons.verified_user_rounded;
    } else if (isPlaceholder) {
      contactLabel = 'Pending Verification · Inactive Placeholder';
      contactAccent = colors.onSurfaceVariant;
      contactIcon = Icons.phone_disabled_rounded;
    } else {
      contactLabel = 'Unverified Contact Number';
      contactAccent = AppTheme.pinnedAmber;
      contactIcon = Icons.phone_rounded;
    }

    final String ratingLabel;
    final double ratingValue;
    if (ratingSummary != null && ratingSummary!.hasAnyRating) {
      ratingValue = ratingSummary!.averageRating;
      ratingLabel = ratingSummary!.isShowingSampleOnly
          ? '${ratingValue.toStringAsFixed(1)} · Sample Data'
          : '${ratingValue.toStringAsFixed(1)} (${ratingSummary!.realReviewCount} ${ratingSummary!.realReviewCount == 1 ? 'review' : 'reviews'})';
    } else {
      ratingValue = 0;
      ratingLabel = 'No ratings yet';
    }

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
                            CallPortalCategoryCard.iconFor(contact.category),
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
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StarRatingDisplay(rating: ratingValue, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            ratingLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: ratingValue > 0
                                  ? AppTheme.pinnedAmber
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            contact.availability.isNotEmpty
                                ? contact.availability
                                : 'Schedule pending',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            !isPlaceholder && contact.locationNote.isNotEmpty
                                ? contact.locationNote
                                : (contact.serviceArea.isNotEmpty
                                    ? contact.serviceArea
                                    : 'Buildings 1-3 & Rental Building'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          contactIcon,
                          size: 18,
                          color: contactAccent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contactLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: contactAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                hasVerifiedPhone
                                    ? (contact.alternatePhone.isEmpty
                                        ? contact.phone
                                        : '${contact.phone} · ${contact.alternatePhone}')
                                    : isPlaceholder
                                        ? (contact.hasPhone
                                            ? contact.phone
                                            : 'Contact details pending')
                                        : (canDisplayPhone && contact.hasPhone
                                            ? contact.phone
                                            : 'Pending admin verification'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: hasVerifiedPhone
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontStyle: hasVerifiedPhone
                                      ? FontStyle.normal
                                      : FontStyle.italic,
                                  color: hasVerifiedPhone
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hasVerifiedPhone)
                          IconButton(
                            tooltip: 'Copy number',
                            visualDensity: VisualDensity.compact,
                            onPressed: onCopyPhone,
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 18,
                              color: colors.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (onTap != null) ...[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: onTap,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(
                                Icons.person_outline_rounded,
                                size: 16,
                              ),
                              label: const Text('Profile'),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Tooltip(
                            message: hasVerifiedPhone
                                ? 'Call verified contact'
                                : 'Awaiting verified contact number',
                            child: FilledButton.icon(
                              onPressed: hasVerifiedPhone ? onCallNow : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.verifiedGreen,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 38),
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: Icon(
                                hasVerifiedPhone
                                    ? Icons.call_rounded
                                    : Icons.phone_disabled_rounded,
                                size: 16,
                              ),
                              label: const Text('Call Now'),
                            ),
                          ),
                        ),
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
