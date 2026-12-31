import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/apartment_structure.dart';
import '../models/community_contact.dart';
import '../models/resident.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({
    super.key,
    required this.controller,
    required this.authController,
  });

  final CommunityController controller;
  final AuthController authController;

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  final TextEditingController _residentQueryController =
      TextEditingController();
  final TextEditingController _serviceQueryController = TextEditingController();

  @override
  void dispose() {
    _residentQueryController.dispose();
    _serviceQueryController.dispose();
    super.dispose();
  }

  Future<void> _deleteResident(Resident resident) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete resident record?'),
        content: Text(
          'Remove ${resident.fullName} (${resident.unitLabel}) from the directory?',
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
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteResident(resident.id);
    if (removed == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed ${removed.fullName}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.controller.restoreResident(removed),
        ),
      ),
    );
  }

  Future<void> _addOrEditServiceProvider({CommunityContact? existing}) async {
    final result = await ContactFormSheet.show(
      context,
      contactId: existing?.id ?? widget.controller.generateContactId(),
      existing: existing,
    );
    if (result == null || !mounted) return;
    if (existing == null) {
      await widget.controller.addContact(result);
    } else {
      await widget.controller.updateContact(result);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? 'Added service provider: ${result.name}'
              : 'Updated service provider: ${result.name}',
        ),
      ),
    );
  }

  Future<void> _deleteServiceProvider(CommunityContact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete service provider?'),
        content: Text('Remove ${contact.name} from community service records?'),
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
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        widget.authController,
      ]),
      builder: (context, _) {
        if (!widget.authController.permissions.canAccessAdminManagement) {
          return Scaffold(
            appBar: AppBar(title: const Text('Admin Management')),
            body: const EmptyState(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Authorized administrator access required',
              message:
                  'Only administrators can add, edit, or delete apartment, rental, resident, and service provider records.',
            ),
          );
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final resQuery = _residentQueryController.text.trim().toLowerCase();
        final residents = widget.controller.residents
            .where((r) => resQuery.isEmpty || r.matchesQuery(resQuery))
            .toList()
          ..sort(
            (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
          );

        final svcQuery = _serviceQueryController.text.trim().toLowerCase();
        final services =
            widget.controller.filteredContacts(query: svcQuery);

        final soldTotal =
            widget.controller.flatOwnership.where((r) => r.isSold).length;
        final unsoldTotal =
            widget.controller.flatOwnership.where((r) => r.isUnsold).length;

        return Scaffold(
          appBar: AppBar(title: const Text('Admin Management')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppTheme.heroGradient(context),
                        borderRadius: BorderRadius.circular(22),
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
                            'Authorized Record Management',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Centralized Administrator console to add, edit, and delete apartment, rental, resident, and service provider records.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _AdminSection(
                      icon: Icons.apartment_rounded,
                      title: 'Apartment Records',
                      subtitle:
                          '30 flats · $soldTotal Sold · $unsoldTotal Unsold',
                      child: Column(
                        children: List<Widget>.generate(
                          ApartmentStructure.buildings.length,
                          (index) {
                            final b = ApartmentStructure.buildings[index];
                            final sold = widget.controller
                                .soldCountForBuilding(b.code);
                            final unsold = widget.controller
                                .unsoldCountForBuilding(b.code);
                            final entered = widget.controller
                                .enteredOwnersCountForBuilding(b.code);
                            return Column(
                              children: [
                                if (index > 0) const Divider(height: 1),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: colors.primaryContainer,
                                    foregroundColor: colors.onPrimaryContainer,
                                    child: Text(
                                      b.code,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    'Building ${index + 1} · ${b.displayName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '$sold Sold · $unsold Unsold · $entered/$sold owners entered',
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () => AppRoutes.openBuildingOwnership(
                                    context,
                                    controller: widget.controller,
                                    authController: widget.authController,
                                    buildingCode: b.code,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _AdminSection(
                      icon: Icons.home_work_rounded,
                      title: 'Rental Building Records',
                      subtitle:
                          '${widget.controller.rentalHouses.length} houses · '
                          '${widget.controller.occupiedRentalCount} Occupied · '
                          '${widget.controller.vacantRentalCount} Vacant',
                      trailing: FilledButton.tonalIcon(
                        onPressed: () => AppRoutes.openRentalBuilding(
                          context,
                          controller: widget.controller,
                          authController: widget.authController,
                        ),
                        icon: const Icon(Icons.edit_rounded, size: 16),
                        label: const Text('Manage'),
                      ),
                      child: Text(
                        '${widget.controller.enteredRentalFamiliesCount} of '
                        '${widget.controller.occupiedRentalCount} rented family records entered (R-1 to R-6).',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _AdminSection(
                      icon: Icons.people_rounded,
                      title: 'Resident Records',
                      subtitle: '${widget.controller.totalResidents} records',
                      trailing: FilledButton.icon(
                        onPressed: () => AppRoutes.openResidentForm(
                          context,
                          controller: widget.controller,
                          authController: widget.authController,
                        ),
                        icon: const Icon(Icons.person_add_rounded, size: 17),
                        label: const Text('Add Resident'),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _residentQueryController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Filter resident records...',
                              prefixIcon: Icon(Icons.search_rounded),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (residents.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('No resident records found.'),
                            )
                          else
                            ...residents.take(25).map(
                                  (r) => Column(
                                    children: [
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                          r.fullName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${r.unitLabel} · ${r.phone}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'Edit resident',
                                              onPressed: () =>
                                                  AppRoutes.openResidentForm(
                                                context,
                                                controller: widget.controller,
                                                authController:
                                                    widget.authController,
                                                existing: r,
                                              ),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 19,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Delete resident',
                                              onPressed: () =>
                                                  _deleteResident(r),
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                size: 19,
                                                color: AppTheme.emergencyRed,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Divider(height: 1),
                                    ],
                                  ),
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _AdminSection(
                      icon: Icons.handyman_rounded,
                      title: 'Service Providers',
                      subtitle:
                          '${widget.controller.contacts.length} records · '
                          '${AppConstants.contactCategories.length} categories',
                      trailing: FilledButton.icon(
                        onPressed: () => _addOrEditServiceProvider(),
                        icon: const Icon(Icons.add_call, size: 17),
                        label: const Text('Add Provider'),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _serviceQueryController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Filter service providers...',
                              prefixIcon: Icon(Icons.search_rounded),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (services.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('No service provider records found.'),
                            )
                          else
                            ...services.map(
                              (c) => Column(
                                children: [
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      c.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(
                                      c.hasPhone
                                          ? '${c.category} · ${c.phone}'
                                          : '${c.category} · Contact pending',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Edit service provider',
                                          onPressed: () =>
                                              _addOrEditServiceProvider(
                                            existing: c,
                                          ),
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 19,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete service provider',
                                          onPressed: () =>
                                              _deleteServiceProvider(c),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 19,
                                            color: AppTheme.emergencyRed,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Divider(height: 1),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _AdminSection(
                      icon: Icons.admin_panel_settings_rounded,
                      title: 'User Accounts & Roles',
                      subtitle:
                          '${widget.authController.users.length} accounts · '
                          '${widget.authController.pendingCoordinatorCount} pending approval(s)',
                      trailing: FilledButton.tonalIcon(
                        onPressed: () => AppRoutes.openUserManagement(
                          context,
                          authController: widget.authController,
                        ),
                        icon: const Icon(Icons.manage_accounts_rounded, size: 17),
                        label: const Text('Open'),
                      ),
                      child: Text(
                        'Approve coordinator requests and control who has Administrator privileges.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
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

class _AdminSection extends StatelessWidget {
  const _AdminSection({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 19, color: colors.primary),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
