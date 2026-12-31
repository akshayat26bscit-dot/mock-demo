import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_card.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/empty_state.dart';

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
  String _selectedCategory = 'All';
  bool _sortByRating = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyPhone(CommunityContact contact) async {
    if (!contact.hasPhone || contact.isInactivePlaceholder) return;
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
        content: Text('Remove ${contact.name} from essential contacts?'),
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
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text('Service Providers (${allContacts.length})'),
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
                    final useGrid = constraints.maxWidth >= 780;
                    final hPad = useGrid ? 24.0 : 16.0;

                    return Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer
                                  .withValues(alpha: 0.48),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_rounded,
                                  size: 18,
                                  color: colors.primary,
                                ),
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
                                hintText:
                                    'Search plumbing, electrical, cleaning, security...',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: colors.primary,
                                ),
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
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final cat = categories[index];
                              final count = cat == 'All'
                                  ? allContacts.length
                                  : (countsByCategory[cat] ?? 0);
                              return ChoiceChip(
                                label: Text('$cat ($count)'),
                                selected: _selectedCategory == cat,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = cat),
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
                                      padding: EdgeInsets.fromLTRB(
                                        hPad,
                                        4,
                                        hPad,
                                        96,
                                      ),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 12,
                                        crossAxisSpacing: 12,
                                        mainAxisExtent: 268,
                                      ),
                                      itemCount: contacts.length,
                                      itemBuilder: (context, index) {
                                        final contact = contacts[index];
                                        return ContactCard(
                                          contact: contact,
                                          ratingSummary: widget.controller
                                              .ratingSummaryForProvider(
                                            contact.id,
                                          ),
                                          onTap: () =>
                                              AppRoutes.openProviderDetail(
                                            context,
                                            controller: widget.controller,
                                            authController:
                                                widget.authController,
                                            contactId: contact.id,
                                          ),
                                          onCopyPhone: () =>
                                              _copyPhone(contact),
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
                                      padding: EdgeInsets.fromLTRB(
                                        hPad,
                                        4,
                                        hPad,
                                        96,
                                      ),
                                      itemCount: contacts.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 10),
                                      itemBuilder: (context, index) {
                                        final contact = contacts[index];
                                        return ContactCard(
                                          contact: contact,
                                          ratingSummary: widget.controller
                                              .ratingSummaryForProvider(
                                            contact.id,
                                          ),
                                          onTap: () =>
                                              AppRoutes.openProviderDetail(
                                            context,
                                            controller: widget.controller,
                                            authController:
                                                widget.authController,
                                            contactId: contact.id,
                                          ),
                                          onCopyPhone: () =>
                                              _copyPhone(contact),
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
