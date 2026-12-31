import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_card.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/empty_state.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key, required this.controller});

  final CommunityController controller;

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyPhone(CommunityContact contact) async {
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
        final contacts = widget.controller.filteredContacts(
          query: _searchController.text,
          category: _selectedCategory,
        );
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Essential Contacts')),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'add_contact_fab',
            onPressed: _addContact,
            icon: const Icon(Icons.add_call),
            label: const Text('Add Contact'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.emergencyRed.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.emergencyRed.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              size: 18,
                              color: AppTheme.emergencyRed,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Local service entries use sample placeholder numbers. Update them with live Senjerimalai contacts anytime.',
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
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText:
                              'Search gate security, clinic, plumber, EB...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          return ChoiceChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: contacts.isEmpty
                          ? EmptyState(
                              icon: Icons.contact_phone_outlined,
                              title: 'No matching contacts',
                              message:
                                  'Try another category or add a new local service contact.',
                              actionLabel: 'Reset filter',
                              onAction: () {
                                _searchController.clear();
                                setState(() => _selectedCategory = 'All');
                              },
                            )
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 6, 16, 92),
                              itemCount: contacts.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final contact = contacts[index];
                                return ContactCard(
                                  contact: contact,
                                  onCopyPhone: () => _copyPhone(contact),
                                  onEdit: () => _editContact(contact),
                                  onDelete: () => _deleteContact(contact),
                                );
                              },
                            ),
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
