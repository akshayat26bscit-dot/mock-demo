import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../models/service_catalog.dart';
import '../models/user_account.dart';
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

enum _CallPortalView { categories, providers }

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({
    super.key,
    required this.controller,
    required this.authController,
  });

  final CommunityController controller;
  final AuthController authController;

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _CallPortalView _viewMode = _CallPortalView.categories;
  String _selectedCategory = 'All';
  bool _sortByRating = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCategory(String category) {
    AppRoutes.openCategoryProviders(
      context,
      controller: widget.controller,
      authController: widget.authController,
      category: category,
    );
  }

  Future<void> _copyPhone(CommunityContact contact) async {
    if (!contact.hasVerifiedPhone) return;
    await Clipboard.setData(ClipboardData(text: contact.phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${contact.name}: ${contact.phone}')),
    );
  }

  Future<void> _addContact() async {
    final created = await ContactFormSheet.show(
      context,
      contactId: widget.controller.generateContactId(),
    );
    if (created == null || !mounted) return;
    await widget.controller.addContact(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved contact: ${created.name}')),
    );
  }

  Future<void> _editContact(CommunityContact contact) async {
    final updated = await ContactFormSheet.show(
      context,
      contactId: contact.id,
      existing: contact,
    );
    if (updated == null || !mounted) return;
    await widget.controller.updateContact(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated contact: ${updated.name}')),
    );
  }

  Future<void> _deleteContact(CommunityContact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete contact?'),
        content: Text('Remove ${contact.name} from service providers?'),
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
    final categories = <String>['All', ...AppConstants.contactCategories];

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allContacts = widget.controller.contacts;
        final countsByCategory = <String, int>{
          for (final cat in AppConstants.contactCategories)
            cat: allContacts.where((c) => c.category == cat).length,
        };
        final verifiedByCategory = <String, int>{
          for (final cat in AppConstants.contactCategories)
            cat: allContacts
                .where((c) => c.category == cat && c.isVerified)
                .length,
        };
        final totalVerified = allContacts.where((c) => c.isVerified).length;

        final contacts = widget.controller.filteredContacts(
          query: _searchController.text,
          category: _selectedCategory,
        );
        if (_sortByRating) {
          contacts.sort((a, b) {
            final ra = widget.controller.ratingSummaryForProvider(a.id);
            final rb = widget.controller.ratingSummaryForProvider(b.id);
            final cmp = rb.averageRating.compareTo(ra.averageRating);
            if (cmp != 0) return cmp;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
        }
        final perms = widget.authController.permissions;
        final isCategoryView = _viewMode == _CallPortalView.categories;

        return Scaffold(
          appBar: AppBar(
            title: Text('Call Portal (${allContacts.length})'),
            actions: [
              if (!isCategoryView)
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
                  heroTag: 'add_contact_fab',
                  onPressed: _addContact,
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

                    return Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 10),
                          child: SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<_CallPortalView>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment<_CallPortalView>(
                                  value: _CallPortalView.categories,
                                  label: Text(
                                    'Categories (${AppConstants.contactCategories.length})',
                                  ),
                                  icon: const Icon(Icons.grid_view_rounded),
                                ),
                                ButtonSegment<_CallPortalView>(
                                  value: _CallPortalView.providers,
                                  label: Text(
                                    'All Providers (${allContacts.length})',
                                  ),
                                  icon: const Icon(Icons.list_alt_rounded),
                                ),
                              ],
                              selected: <_CallPortalView>{_viewMode},
                              onSelectionChanged: (sel) {
                                if (sel.isNotEmpty) {
                                  setState(() => _viewMode = sel.first);
                                }
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: isCategoryView
                              ? _buildCategoriesPortal(
                                  context,
                                  width: width,
                                  hPad: hPad,
                                  totalProviders: allContacts.length,
                                  totalVerified: totalVerified,
                                  countsByCategory: countsByCategory,
                                  verifiedByCategory: verifiedByCategory,
                                )
                              : _buildProvidersList(
                                  context,
                                  width: width,
                                  hPad: hPad,
                                  categories: categories,
                                  allContacts: allContacts,
                                  contacts: contacts,
                                  countsByCategory: countsByCategory,
                                  perms: perms,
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

  Widget _buildCategoriesPortal(
    BuildContext context, {
    required double width,
    required double hPad,
    required int totalProviders,
    required int totalVerified,
    required Map<String, int> countsByCategory,
    required Map<String, int> verifiedByCategory,
  }) {
    final crossAxisCount = width >= 1020
        ? 4
        : width >= 720
            ? 3
            : width >= 480
                ? 2
                : 1;

    return ListView(
      padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppTheme.heroGradient(context),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x221565C0),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FixedLocationBanner(
                compact: true,
                onDarkBackground: true,
              ),
              const SizedBox(height: 12),
              const Text(
                'Senjerimalai Call Portal',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select any of the ${ServiceCatalog.totalCategories} service categories to browse $totalProviders provider profiles, check ratings, and view contact status.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _PortalPill(
                    icon: Icons.category_rounded,
                    label: '${ServiceCatalog.totalCategories} Categories',
                  ),
                  _PortalPill(
                    icon: Icons.support_agent_rounded,
                    label: '$totalProviders Providers',
                  ),
                  _PortalPill(
                    icon: Icons.verified_rounded,
                    label: '$totalVerified Verified',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.emergencyRed.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.emergencyRed.withValues(alpha: 0.3),
            ),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppTheme.emergencyRed,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.emergency_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            title: const Text(
              'Need Urgent Emergency Help? Call 112',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                color: AppTheme.emergencyRed,
              ),
            ),
            subtitle: const Text(
              'Ambulance 108 · Fire 101 · Police 100',
              style: TextStyle(fontSize: 12),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.emergencyRed,
            ),
            onTap: () => AppRoutes.openEmergencyHelp(context),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            mainAxisExtent: crossAxisCount == 1 ? 186 : 206,
          ),
          itemCount: ServiceCatalog.categories.length,
          itemBuilder: (context, index) {
            final spec = ServiceCatalog.categories[index];
            return CallPortalCategoryCard(
              category: spec.name,
              roleSummary: spec.roleTitle,
              providerCount: countsByCategory[spec.name] ?? spec.providerCount,
              verifiedCount: verifiedByCategory[spec.name] ?? 0,
              isSelected: _selectedCategory == spec.name,
              onTap: () => _openCategory(spec.name),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProvidersList(
    BuildContext context, {
    required double width,
    required double hPad,
    required List<String> categories,
    required List<CommunityContact> allContacts,
    required List<CommunityContact> contacts,
    required Map<String, int> countsByCategory,
    required RolePermissions perms,
  }) {
    final useGrid = width >= 780;
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.info_rounded, size: 18, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${AppConstants.contactCategories.length} categories with '
                    '${allContacts.length} fictional provider profiles using inactive placeholder numbers (00000 000xx) until administrators add verified numbers.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: colors.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: AppTheme.softShadow(context),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search plumbing, electrical, cleaning, security...',
                prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: hPad),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final count =
                  cat == 'All' ? allContacts.length : (countsByCategory[cat] ?? 0);
              return ChoiceChip(
                label: Text('$cat ($count)'),
                selected: _selectedCategory == cat,
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: contacts.isEmpty
              ? EmptyState(
                  icon: Icons.contact_phone_rounded,
                  title: 'No matching contacts',
                  message:
                      'Try another category or add a new local service contact.',
                  actionLabel: 'Reset filter',
                  onAction: () {
                    _searchController.clear();
                    setState(() => _selectedCategory = 'All');
                  },
                )
              : useGrid
                  ? GridView.builder(
                      padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 96),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 320,
                      ),
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        final contact = contacts[index];
                        return ContactCard(
                          contact: contact,
                          ratingSummary: widget.controller
                              .ratingSummaryForProvider(contact.id),
                          showUnverifiedPhone: perms.canAddOrEditContact,
                          onTap: () => AppRoutes.openProviderDetail(
                            context,
                            controller: widget.controller,
                            authController: widget.authController,
                            contactId: contact.id,
                          ),
                          onCopyPhone: () => _copyPhone(contact),
                          onCallNow: () => CallNowSheet.show(
                            context,
                            contact: contact,
                          ),
                          onEdit: perms.canAddOrEditContact
                              ? () => _editContact(contact)
                              : null,
                          onDelete: perms.canDeleteContact
                              ? () => _deleteContact(contact)
                              : null,
                        );
                      },
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 96),
                      itemCount: contacts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final contact = contacts[index];
                        return ContactCard(
                          contact: contact,
                          ratingSummary: widget.controller
                              .ratingSummaryForProvider(contact.id),
                          showUnverifiedPhone: perms.canAddOrEditContact,
                          onTap: () => AppRoutes.openProviderDetail(
                            context,
                            controller: widget.controller,
                            authController: widget.authController,
                            contactId: contact.id,
                          ),
                          onCopyPhone: () => _copyPhone(contact),
                          onCallNow: () => CallNowSheet.show(
                            context,
                            contact: contact,
                          ),
                          onEdit: perms.canAddOrEditContact
                              ? () => _editContact(contact)
                              : null,
                          onDelete: perms.canDeleteContact
                              ? () => _deleteContact(contact)
                              : null,
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _PortalPill extends StatelessWidget {
  const _PortalPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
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
