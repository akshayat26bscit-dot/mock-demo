import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../models/provider_review.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/call_now_sheet.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';
import '../widgets/star_rating_widgets.dart';

class ProviderDetailScreen extends StatelessWidget {
  const ProviderDetailScreen({
    super.key,
    required this.controller,
    required this.authController,
    required this.contactId,
  });

  final CommunityController controller;
  final AuthController authController;
  final String contactId;

  Future<void> _copyVerifiedPhone(
    BuildContext context,
    CommunityContact contact,
  ) async {
    if (!contact.hasVerifiedPhone) return;
    await Clipboard.setData(ClipboardData(text: contact.phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${contact.name} phone: ${contact.phone}')),
    );
  }

  Future<void> _editProvider(
    BuildContext context,
    CommunityContact contact,
  ) async {
    final updated = await ContactFormSheet.show(
      context,
      contactId: contact.id,
      existing: contact,
    );
    if (updated == null || !context.mounted) return;
    await controller.updateContact(updated);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated profile: ${updated.name}')),
    );
  }

  Future<void> _submitReview(
    BuildContext context,
    CommunityContact contact,
    ProviderReview? existing,
  ) async {
    final user = authController.currentUser;
    if (user == null) return;
    final submission = await ReviewFormSheet.show(
      context,
      providerName: contact.name,
      existing: existing,
    );
    if (submission == null || !context.mounted) return;
    await controller.submitProviderReview(
      providerId: contact.id,
      authorUserId: user.id,
      authorName: user.fullName,
      rating: submission.rating,
      comment: submission.comment,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? 'Submitted ${submission.rating}-star review for ${contact.name}'
              : 'Updated your review for ${contact.name}',
        ),
      ),
    );
  }

  Future<void> _deleteReview(
    BuildContext context,
    ProviderReview review,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    await controller.deleteProviderReview(review.id);
    messenger.showSnackBar(
      const SnackBar(content: Text('Review removed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[controller, authController]),
      builder: (context, _) {
        final contact = controller.contactById(contactId);
        if (contact == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Provider Profile')),
            body: EmptyState(
              icon: Icons.person_off_rounded,
              title: 'Profile not found',
              message: 'This service provider entry may have been removed.',
              actionLabel: 'Back',
              onAction: () => Navigator.of(context).pop(),
            ),
          );
        }

        final isAdmin = authController.permissions.canAddOrEditContact;
        final currentUser = authController.currentUser;
        final reviews = controller.reviewsForProvider(contact.id);
        final summary = controller.ratingSummaryForProvider(contact.id);
        final myReview = currentUser == null
            ? null
            : controller.userReviewForProvider(contact.id, currentUser.id);
        final isPlaceholder = contact.isInactivePlaceholder;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Provider Profile'),
            actions: [
              if (isAdmin)
                IconButton(
                  tooltip: 'Edit / verify provider',
                  onPressed: () => _editProvider(context, contact),
                  icon: const Icon(Icons.edit_rounded),
                ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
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
                      child: Column(
                        children: [
                          Container(
                            width: 74,
                            height: 74,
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
                              Formatters.initials(contact.name),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            contact.name,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            contact.roleOrService,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _HeroPill(label: contact.category),
                              if (contact.isVerified)
                                const _HeroPill(
                                  label: 'Verified Provider',
                                  icon: Icons.verified_rounded,
                                )
                              else if (contact.isFictional)
                                const _HeroPill(
                                  label: 'Fictional Profile',
                                  icon: Icons.info_outline_rounded,
                                )
                              else
                                const _HeroPill(
                                  label: 'Verification Pending',
                                  icon: Icons.pending_outlined,
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const FixedLocationBanner(
                            compact: true,
                            onDarkBackground: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (contact.isFictional || isPlaceholder) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.pinnedAmber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.pinnedAmber.withValues(alpha: 0.38),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppTheme.pinnedAmber,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Fictional profile with an inactive placeholder contact number. Do not dial until an administrator replaces it with a verified phone number.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    _ProfileCard(
                      title: 'Contact Field',
                      icon: Icons.phone_rounded,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isPlaceholder
                                        ? 'Inactive Placeholder Number'
                                        : (contact.hasVerifiedPhone
                                            ? 'Verified Contact Number'
                                            : 'Unverified Contact Number'),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: contact.hasVerifiedPhone
                                          ? AppTheme.verifiedGreen
                                          : colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    contact.hasVerifiedPhone
                                        ? contact.phone
                                        : isPlaceholder
                                            ? (contact.hasPhone
                                                ? contact.phone
                                                : 'Not provided yet')
                                            : (isAdmin && contact.hasPhone
                                                ? contact.phone
                                                : 'Pending admin verification'),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: contact.hasVerifiedPhone
                                          ? colors.onSurface
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                  if (contact.alternatePhone.isNotEmpty &&
                                      (contact.hasVerifiedPhone ||
                                          isAdmin)) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Alternate: ${contact.alternatePhone}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (contact.hasVerifiedPhone)
                              IconButton(
                                tooltip: 'Copy number',
                                onPressed: () =>
                                    _copyVerifiedPhone(context, contact),
                                icon: Icon(
                                  Icons.copy_rounded,
                                  size: 20,
                                  color: colors.primary,
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isPlaceholder ? 'Inactive' : 'Unverified',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: contact.hasVerifiedPhone
                                ? () => CallNowSheet.show(
                                      context,
                                      contact: contact,
                                    )
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.verifiedGreen,
                              foregroundColor: Colors.white,
                            ),
                            icon: Icon(
                              contact.hasVerifiedPhone
                                  ? Icons.call_rounded
                                  : Icons.phone_disabled_rounded,
                              size: 18,
                            ),
                            label: Text(
                              contact.hasVerifiedPhone
                                  ? 'Call Now'
                                  : 'Call Now (Pending Verification)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _ProfileCard(
                      title: 'Availability & Coverage',
                      icon: Icons.schedule_rounded,
                      children: [
                        _DetailItem(
                          label: 'Service Category',
                          value: contact.category,
                        ),
                        _DetailItem(
                          label: 'Availability',
                          value: contact.availability.isNotEmpty
                              ? contact.availability
                              : 'Schedule pending',
                        ),
                        _DetailItem(
                          label: 'Service Area',
                          value: contact.serviceArea.isNotEmpty
                              ? contact.serviceArea
                              : 'Buildings 1-3 & Rental Building',
                        ),
                        _DetailItem(
                          label: 'Community Location',
                          value: AppConstants.location,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _ProfileCard(
                      title: 'Profile Details',
                      icon: Icons.badge_rounded,
                      children: [
                        Text(
                          contact.profileBio.isNotEmpty
                              ? contact.profileBio
                              : 'No additional profile notes entered yet.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _ProfileCard(
                      title: 'Ratings & Reviews',
                      icon: Icons.star_rounded,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  summary.hasAnyRating
                                      ? summary.averageRating.toStringAsFixed(1)
                                      : '—',
                                  style:
                                      theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                StarRatingDisplay(
                                  rating: summary.averageRating,
                                  size: 18,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  !summary.hasAnyRating
                                      ? 'No ratings yet'
                                      : summary.isShowingSampleOnly
                                          ? '${summary.sampleReviewCount} sample rating(s)'
                                          : '${summary.realReviewCount} resident review(s)',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                children: [5, 4, 3, 2, 1].map((star) {
                                  final count = summary.distribution[star] ?? 0;
                                  final ratio = summary.reviewCount == 0
                                      ? 0.0
                                      : count / summary.reviewCount;
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 2),
                                    child: Row(
                                      children: [
                                        Text(
                                          '$star',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 12,
                                          color: AppTheme.pinnedAmber,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: ratio,
                                              minHeight: 6,
                                              color: AppTheme.pinnedAmber,
                                              backgroundColor: colors
                                                  .surfaceContainerHighest,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        SizedBox(
                                          width: 18,
                                          child: Text(
                                            '$count',
                                            textAlign: TextAlign.end,
                                            style: theme.textTheme.labelSmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                        if (summary.isShowingSampleOnly) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.pinnedAmber.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Sample Data · Not real resident feedback yet. Replaced automatically once residents submit reviews.',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.pinnedAmber,
                              ),
                            ),
                          ),
                        ],
                        if (currentUser != null) ...[
                          const SizedBox(height: 12),
                          FilledButton.tonalIcon(
                            onPressed: () =>
                                _submitReview(context, contact, myReview),
                            icon: const Icon(Icons.rate_review_rounded, size: 18),
                            label: Text(
                              myReview == null
                                  ? 'Rate & Review'
                                  : 'Edit My Review',
                            ),
                          ),
                        ],
                        if (reviews.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          ...reviews.map((review) {
                            final canRemove = isAdmin ||
                                (!review.isSampleData &&
                                    currentUser?.id == review.authorUserId);
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          review.authorName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      if (review.isSampleData)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.pinnedAmber
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'Sample Data',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.pinnedAmber,
                                            ),
                                          ),
                                        ),
                                      if (canRemove)
                                        IconButton(
                                          tooltip: 'Delete review',
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () =>
                                              _deleteReview(context, review),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 17,
                                            color: AppTheme.emergencyRed,
                                          ),
                                        ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      StarRatingDisplay(
                                        rating: review.rating.toDouble(),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        Formatters.relativeDate(
                                          review.updatedAt,
                                        ),
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                  if (review.comment.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      review.comment,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                    if (isAdmin) ...[
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () => _editProvider(context, contact),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.verified_user_rounded),
                        label: Text(
                          contact.isVerified
                              ? 'Update Verified Profile'
                              : 'Add Verified Number & Details',
                        ),
                      ),
                    ],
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

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
              Icon(icon, size: 19, color: colors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
    );
  }
}
