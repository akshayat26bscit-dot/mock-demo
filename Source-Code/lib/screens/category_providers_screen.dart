import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../models/service_catalog.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/call_now_sheet.dart';
import '../widgets/call_portal_category_card.dart';
import '../widgets/contact_card.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';

class CategoryProvidersScreen extends StatefulWidget {
  const CategoryProvidersScreen({
    super.key,
    required this.controller,
    required this.authController,
    required this.category,
  });

  final CommunityController controller;
  final AuthController authController;
  final String category;

  @override
  State<CategoryProvidersScreen> createState() =>
      _CategoryProvidersScreenState();
}

class _CategoryProvidersScreenState extends State<CategoryProvidersScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _sortByRating = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ServiceCategorySpec? get _categorySpec {
    for (final spec in ServiceCatalog.categories) {
      if (spec.name == widget.category) return spec;
    }
    return null;
  }

  Future<void> _copyPhone(CommunityContact contact) async {
    if (!contact.hasVerifiedPhone) return;
    await Clipboard.setData(ClipboardData(text: contact.phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${contact.name}: ${contact.phone}')),
    );
  }

  Future<void> _addProvider() async {
    final created = await ContactFormSheet.show(
      context,
      contactId: widget.controller.generateContactId(),
      initialCategory: widget.category,
    );
    if (created == null || !mounted) return;
    await widget.controller.addContact(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved provider: ${created.name}')),
    );
  }

  Future<void> _editProvider(CommunityContact contact) async {
    final updated = await ContactFormSheet.show(
      context,
      contactId: contact.id,
      existing: contact,
    );
    if (updated == null || !mounted) return;
    await widget.controller.updateContact(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated provider: ${updated.name}')),
    );
  }

  Future<void> _deleteProvider(CommunityContact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete provider?'),
        content: Text('Remove ${contact.name} from ${widget.category}?'),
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

    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteContact(contact.id);
    if (removed == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed ${removed.name}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.controller.addContact(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = CallPortalCategoryCard.accentFor(widget.category);
    final icon = CallPortalCategoryCard.iconFor(widget.category);
    final spec = _categorySpec;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        widget.authController,
      ]),
      builder: (context, _) {
        final perms = widget.authController.permissions;
        final categoryProviders = widget.controller.contacts
            .where((c) => c.category == widget.category)
            .toList(growable: false);
        final verifiedCount =
            categoryProviders.where((c) => c.hasVerifiedPhone).length;
        final placeholderCount =
            categoryProviders.where((c) => c.isInactivePlaceholder).length;

        var ratingTotal = 0.0;
        var ratedCount = 0;
        for (final provider in categoryProviders) {
          final summary =
              widget.controller.ratingSummaryForProvider(provider.id);
          if (summary.hasAnyRating) {
            ratingTotal += summary.averageRating;
            ratedCount++;
          }
        }
        final avgRating = ratedCount > 0 ? ratingTotal / ratedCount : null;

        final filtered = widget.controller.filteredContacts(
          query: _searchController.text,
          category: widget.category,
        );
        if (_sortByRating) {
          filtered.sort((a, b) {
            final ra = widget.controller.ratingSummaryForProvider(a.id);
            final rb = widget.controller.ratingSummaryForProvider(b.id);
            final cmp = rb.averageRating.compareTo(ra.averageRating);
            if (cmp != 0) return cmp;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final heroEnd = Color.lerp(accent, colors.primary, 0.38) ?? accent;

        return Scaffold(
          appBar: AppBar(
            title: Text('${widget.category} (${categoryProviders.length})'),
            actions: [
              IconButton(
                tooltip: _sortByRating
                    ? 'Disable top-rated sort'
                    : 'Sort by top rated',
                onPressed: () =>
                    setState(() => _sortByRating = !_sortByRating),
                icon: Icon(
                  _sortByRating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: _sortByRating ? AppTheme.pinnedAmber : null,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: perms.canAddOrEditContact
              ? FloatingActionButton.extended(
                  heroTag: 'add_category_provider_fab',
                  onPressed: _addProvider,
                  icon: const Icon(Icons.add_call),
                  label: const Text('Add Provider'),
                )
              : null,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final hPad = width >= 780 ? 24.0 : 16.0;
                    final useGrid = width >= 780;

                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: <Color>[accent, heroEnd],
                                    ),
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                        color: accent.withValues(alpha: 0.28),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const FixedLocationBanner(
                                        compact: true,
                                        onDarkBackground: true,
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Container(
                                            width: 50,
                                            height: 50,
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.2),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: Icon(
                                              icon,
                                              color: Colors.white,
                                              size: 27,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  widget.category,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  spec?.roleTitle ??
                                                      'Community service providers',
                                                  style: TextStyle(
                                                    color: Colors.white
                                                        .withValues(
                                                            alpha: 0.9),
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          _CategoryStatPill(
                                            icon: Icons.groups_rounded,
                                            label:
                                                '${categoryProviders.length} ${categoryProviders.length == 1 ? 'Provider' : 'Providers'}',
                                          ),
                                          _CategoryStatPill(
                                            icon: Icons.verified_rounded,
                                            label: '$verifiedCount Verified',
                                          ),
                                          if (avgRating != null)
                                            _CategoryStatPill(
                                              icon: Icons.star_rounded,
                                              label:
                                                  '${avgRating.toStringAsFixed(1)} avg',
                                            ),
                                          if (placeholderCount > 0)
                                            _CategoryStatPill(
                                              icon:
                                                  Icons.phone_disabled_rounded,
                                              label:
                                                  '$placeholderCount Placeholder',
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (placeholderCount > 0) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.pinnedAmber
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppTheme.pinnedAmber
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.info_outline_rounded,
                                          size: 18,
                                          color: AppTheme.pinnedAmber,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            'Call Now stays disabled for inactive placeholder numbers (00000 000xx) until an administrator updates and verifies each contact number.',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: colors.onSurface,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: AppTheme.softShadow(context),
                                  ),
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Search ${widget.category.toLowerCase()} providers...',
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        color: colors.primary,
                                      ),
                                      suffixIcon:
                                          _searchController.text.isEmpty
                                              ? null
                                              : IconButton(
                                                  tooltip: 'Clear search',
                                                  onPressed: () {
                                                    _searchController.clear();
                                                    setState(() {});
                                                  },
                                                  icon: const Icon(
                                                    Icons.close_rounded,
                                                  ),
                                                ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ),
                        if (filtered.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: EmptyState(
                              icon: icon,
                              title: 'No matching providers',
                              message:
                                  'No ${widget.category.toLowerCase()} providers matched your search.',
                              actionLabel: 'Clear search',
                              onAction: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            ),
                          )
                        else if (useGrid)
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 96),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 320,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final provider = filtered[index];
                                  return ContactCard(
                                    contact: provider,
                                    ratingSummary: widget.controller
                                        .ratingSummaryForProvider(provider.id),
                                    showUnverifiedPhone:
                                        perms.canAddOrEditContact,
                                    onTap: () => AppRoutes.openProviderDetail(
                                      context,
                                      controller: widget.controller,
                                      authController: widget.authController,
                                      contactId: provider.id,
                                    ),
                                    onCopyPhone: () => _copyPhone(provider),
                                    onCallNow: () => CallNowSheet.show(
                                      context,
                                      contact: provider,
                                    ),
                                    onEdit: perms.canAddOrEditContact
                                        ? () => _editProvider(provider)
                                        : null,
                                    onDelete: perms.canDeleteContact
                                        ? () => _deleteProvider(provider)
                                        : null,
                                  );
                                },
                                childCount: filtered.length,
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 96),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final provider = filtered[index];
                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 12),
                                    child: ContactCard(
                                      contact: provider,
                                      ratingSummary: widget.controller
                                          .ratingSummaryForProvider(
                                        provider.id,
                                      ),
                                      showUnverifiedPhone:
                                          perms.canAddOrEditContact,
                                      onTap: () => AppRoutes.openProviderDetail(
                                        context,
                                        controller: widget.controller,
                                        authController: widget.authController,
                                        contactId: provider.id,
                                      ),
                                      onCopyPhone: () => _copyPhone(provider),
                                      onCallNow: () => CallNowSheet.show(
                                        context,
                                        contact: provider,
                                      ),
                                      onEdit: perms.canAddOrEditContact
                                          ? () => _editProvider(provider)
                                          : null,
                                      onDelete: perms.canDeleteContact
                                          ? () => _deleteProvider(provider)
                                          : null,
                                    ),
                                  );
                                },
                                childCount: filtered.length,
                              ),
                            ),
                          ),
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

class _CategoryStatPill extends StatelessWidget {
  const _CategoryStatPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
