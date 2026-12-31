import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';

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
    if (contact.isInactivePlaceholder) return;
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
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isPlaceholder
                                        ? 'Inactive Placeholder Number'
                                        : 'Verified Contact Number',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    contact.hasPhone
                                        ? contact.phone
                                        : 'Not provided yet',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isPlaceholder
                                          ? colors.onSurfaceVariant
                                          : colors.onSurface,
                                    ),
                                  ),
                                  if (contact.alternatePhone.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Alternate: ${contact.alternatePhone}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (!isPlaceholder && contact.hasPhone)
                              FilledButton.tonalIcon(
                                onPressed: () =>
                                    _copyVerifiedPhone(context, contact),
                                icon: const Icon(Icons.copy_rounded, size: 16),
                                label: const Text('Copy'),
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
                                  'Inactive',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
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
