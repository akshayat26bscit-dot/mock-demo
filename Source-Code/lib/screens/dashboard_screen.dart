import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/apartment_structure.dart';
import '../models/resident.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/complaint_notifications_sheet.dart';
import '../widgets/resident_card.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.authController,
    required this.onOpenApartments,
    required this.onOpenDirectory,
    required this.onOpenContacts,
  });

  final CommunityController controller;
  final AuthController authController;
  final ValueChanged<String?> onOpenApartments;
  final VoidCallback onOpenDirectory;
  final VoidCallback onOpenContacts;

  Future<void> _copyPhone(BuildContext context, String name, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $name phone: $phone')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final blockCounts = controller.blockCounts;
    final allUnits = ApartmentStructure.buildAllUnits(controller.residents);
    final occupiedFlats = allUnits.where((u) => u.isOccupied).length;
    final favorites = controller.favoriteResidents;
    final recent = controller.recentlyUpdatedResidents;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 640;
              final isDesktop = constraints.maxWidth >= 960;

              return ListView(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 28 : 16,
                  isDesktop ? 22 : 16,
                  isDesktop ? 28 : 16,
                  32,
                ),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (!isDesktop) ...[
                        const BrandLogo(size: 42),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (isDesktop
                                      ? theme.textTheme.headlineMedium
                                      : theme.textTheme.headlineSmall)
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 15,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    AppConstants.location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.lock_rounded,
                                  size: 13,
                                  color: colors.primary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (authController.currentUser != null) ...[
                        Builder(
                          builder: (bellContext) {
                            final canSeeCoordinator = authController
                                .permissions.canReceiveComplaintNotifications;
                            final userId = authController.currentUser!.id;
                            final unread = canSeeCoordinator
                                ? controller.unreadComplaintNotificationsCount
                                : controller
                                    .unreadResidentNotificationsCount(userId);
                            return IconButton(
                              tooltip: canSeeCoordinator
                                  ? 'Coordinator complaint alerts'
                                  : 'My status updates',
                              onPressed: () async {
                                final selected =
                                    await ComplaintNotificationsSheet.show(
                                  bellContext,
                                  controller: controller,
                                  residentUserId:
                                      canSeeCoordinator ? null : userId,
                                );
                                if (selected == null || !bellContext.mounted) {
                                  return;
                                }
                                if (canSeeCoordinator) {
                                  AppRoutes.openIssuePortal(
                                    bellContext,
                                    controller: controller,
                                    authController: authController,
                                  );
                                } else {
                                  final issue =
                                      controller.issueById(selected);
                                  AppRoutes.openTrackComplaint(
                                    bellContext,
                                    controller: controller,
                                    authController: authController,
                                    initialComplaintId:
                                        issue?.displayComplaintId,
                                  );
                                }
                              },
                              icon: Badge(
                                isLabelVisible: unread > 0,
                                backgroundColor: AppTheme.emergencyRed,
                                label: Text('$unread'),
                                child: const Icon(Icons.notifications_outlined),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 4),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.offline_pin_rounded,
                              size: 15,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Offline Ready',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _HeroBanner(
                    occupiedFlats: occupiedFlats,
                    totalFlats: ApartmentStructure.totalFlats,
                    totalMembers: controller.totalPeopleCount,
                    buildingCount: ApartmentStructure.totalBuildings,
                    isWide: isTablet,
                    userName: authController.currentUser?.fullName,
                    roleLabel: authController.currentRole.label,
                    canAccessAdmin:
                        authController.permissions.canAccessAdminManagement,
                    onOpenApartments: () => onOpenApartments(null),
                    onOpenDirectory: onOpenDirectory,
                    onOpenAdmin: () => AppRoutes.openAdminManagement(
                      context,
                      controller: controller,
                      authController: authController,
                    ),
                    onOpenContacts: onOpenContacts,
                    onOpenIssues: () => AppRoutes.openIssuePortal(
                      context,
                      controller: controller,
                      authController: authController,
                    ),
                    onOpenEmergency: () => AppRoutes.openEmergencyHelp(context),
                  ),
                  const SizedBox(height: 22),
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isTablet ? 4 : 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 162,
                    ),
                    children: [
                      StatCard(
                        icon: Icons.people_rounded,
                        label: 'Residents',
                        value: '${controller.totalResidents}',
                        accentColor: colors.primary,
                        subtitle: '${controller.activeCount} active',
                        onTap: () {
                          controller.clearFilters();
                          onOpenDirectory();
                        },
                      ),
                      StatCard(
                        icon: Icons.verified_rounded,
                        label: 'Verified',
                        value: '${controller.verifiedCount}',
                        accentColor: AppTheme.verifiedGreen,
                        subtitle:
                            '${controller.totalResidents - controller.verifiedCount} pending',
                        onTap: () {
                          controller.clearFilters();
                          controller.toggleVerifiedFilter();
                          onOpenDirectory();
                        },
                      ),
                      StatCard(
                        icon: Icons.groups_rounded,
                        label: 'Committee',
                        value: '${controller.committeeCount}',
                        accentColor: AppTheme.oceanBlue,
                        subtitle:
                            '${controller.ownerCount} owners · ${controller.tenantCount} tenants',
                        onTap: () {
                          controller.clearFilters();
                          controller.toggleCommitteeFilter();
                          onOpenDirectory();
                        },
                      ),
                      StatCard(
                        icon: Icons.handyman_rounded,
                        label: 'Services',
                        value: '${controller.contacts.length}',
                        accentColor: AppTheme.emergencyRed,
                        subtitle:
                            '${AppConstants.contactCategories.length} categories',
                        onTap: onOpenContacts,
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  _SectionHeader(
                    icon: Icons.apartment_rounded,
                    title: 'Apartment Buildings (30 Flats)',
                    actionLabel: 'View all 30',
                    onAction: () => onOpenApartments(null),
                  ),
                  const SizedBox(height: 12),
                  if (isTablet)
                    Row(
                      children: List<Widget>.generate(
                        ApartmentStructure.buildings.length,
                        (index) {
                          final building = ApartmentStructure.buildings[index];
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index ==
                                        ApartmentStructure.buildings.length - 1
                                    ? 0
                                    : 12,
                              ),
                              child: _BlockTile(
                                block: building.displayName,
                                badgeText: controller
                                        .isBuildingOwnershipConfigured(
                                      building.code,
                                    )
                                    ? '${controller.soldCountForBuilding(building.code)} sold · '
                                        '${controller.unsoldCountForBuilding(building.code)} unsold'
                                    : '${blockCounts[building.displayName] ?? 0} / '
                                        '${ApartmentStructure.flatsPerBuilding} occupied',
                                onTap: () => onOpenApartments(building.code),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  else
                    SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: ApartmentStructure.buildings.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final building = ApartmentStructure.buildings[index];
                          return SizedBox(
                            width: 184,
                            child: _BlockTile(
                              block: building.displayName,
                              badgeText: controller
                                      .isBuildingOwnershipConfigured(
                                    building.code,
                                  )
                                  ? '${controller.soldCountForBuilding(building.code)} sold · '
                                      '${controller.unsoldCountForBuilding(building.code)} unsold'
                                  : '${blockCounts[building.displayName] ?? 0} / '
                                      '${ApartmentStructure.flatsPerBuilding} occupied',
                              onTap: () => onOpenApartments(building.code),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.cardBorderColor(context),
                      ),
                      boxShadow: AppTheme.softShadow(context),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.home_work_rounded,
                          color: colors.primary,
                        ),
                      ),
                      title: const Text(
                        'Rental Building (6 Houses)',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${controller.occupiedRentalCount} Occupied · '
                        '${controller.vacantRentalCount} Vacant (R-1 to R-6)',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openRentalBuilding(
                        context,
                        controller: controller,
                        authController: authController,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.cardBorderColor(context),
                      ),
                      boxShadow: AppTheme.softShadow(context),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.pinnedAmber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.report_problem_rounded,
                          color: AppTheme.pinnedAmber,
                        ),
                      ),
                      title: const Text(
                        'Issue Portal',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${controller.activeIssuesCount} Active · '
                        '${controller.resolvedIssuesCount} Resolved'
                        '${controller.unassignedIssuesCount > 0 ? ' · ${controller.unassignedIssuesCount} Unassigned' : ''}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openIssuePortal(
                        context,
                        controller: controller,
                        authController: authController,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.emergencyRed.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.emergencyRed.withValues(alpha: 0.28),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.emergencyRed.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.emergency_rounded,
                          color: AppTheme.emergencyRed,
                        ),
                      ),
                      title: const Text(
                        'Emergency Help (112)',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.emergencyRed,
                        ),
                      ),
                      subtitle: const Text(
                        'India 112 · Ambulance (108) · Fire (101) · Police (100)',
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.emergencyRed,
                      ),
                      onTap: () => AppRoutes.openEmergencyHelp(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.cardBorderColor(context),
                      ),
                      boxShadow: AppTheme.softShadow(context),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.campaign_rounded,
                          color: colors.primary,
                        ),
                      ),
                      title: const Text(
                        'Community Announcements',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        controller.announcements.isEmpty
                            ? 'Water, electricity, cleaning, maintenance & meeting notices'
                            : '${controller.announcements.length} Notice(s)'
                                '${controller.pinnedAnnouncementsCount > 0 ? ' · ${controller.pinnedAnnouncementsCount} Pinned' : ''}'
                                ' · Latest: ${controller.announcements.first.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openAnnouncements(
                        context,
                        controller: controller,
                        authController: authController,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.cardBorderColor(context),
                      ),
                      boxShadow: AppTheme.softShadow(context),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.help_outline_rounded,
                          color: colors.primary,
                        ),
                      ),
                      title: const Text(
                        'How It Works & Support',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: const Text(
                        'Guides for login, directory, calling, complaints, announcements & help',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppRoutes.openHowItWorks(
                        context,
                        controller: controller,
                        authController: authController,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _RecentSection(
                            controller: controller,
                            authController: authController,
                            recent: recent,
                            canViewPhone: authController
                                .permissions.canAccessAdminManagement,
                            onOpenDirectory: onOpenDirectory,
                            onCopyPhone: (name, phone) =>
                                _copyPhone(context, name, phone),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 2,
                          child: _PinnedSection(
                            controller: controller,
                            authController: authController,
                            favorites: favorites,
                            canViewPhone: authController
                                .permissions.canAccessAdminManagement,
                            onOpenDirectory: onOpenDirectory,
                            onCopyPhone: (name, phone) =>
                                _copyPhone(context, name, phone),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    if (favorites.isNotEmpty) ...[
                      _PinnedSection(
                        controller: controller,
                        authController: authController,
                        favorites: favorites,
                        canViewPhone: authController
                            .permissions.canAccessAdminManagement,
                        onOpenDirectory: onOpenDirectory,
                        onCopyPhone: (name, phone) =>
                            _copyPhone(context, name, phone),
                      ),
                      const SizedBox(height: 22),
                    ],
                    _RecentSection(
                      controller: controller,
                      authController: authController,
                      recent: recent,
                      canViewPhone:
                          authController.permissions.canAccessAdminManagement,
                      onOpenDirectory: onOpenDirectory,
                      onCopyPhone: (name, phone) =>
                          _copyPhone(context, name, phone),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.occupiedFlats,
    required this.totalFlats,
    required this.totalMembers,
    required this.buildingCount,
    required this.isWide,
    required this.roleLabel,
    required this.canAccessAdmin,
    required this.onOpenApartments,
    required this.onOpenDirectory,
    required this.onOpenAdmin,
    required this.onOpenContacts,
    required this.onOpenIssues,
    required this.onOpenEmergency,
    this.userName,
  });

  final int occupiedFlats;
  final int totalFlats;
  final int totalMembers;
  final int buildingCount;
  final bool isWide;
  final String? userName;
  final String roleLabel;
  final bool canAccessAdmin;
  final VoidCallback onOpenApartments;
  final VoidCallback onOpenDirectory;
  final VoidCallback onOpenAdmin;
  final VoidCallback onOpenContacts;
  final VoidCallback onOpenIssues;
  final VoidCallback onOpenEmergency;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient(context),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x281565C0),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -70,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isWide ? 28 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          userName == null
                              ? 'SENJERIMALAI DIRECTORY HUB'
                              : '${roleLabel.toUpperCase()} · $userName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            letterSpacing: 0.7,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Organize, update, and retrieve community records in seconds',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isWide ? 26 : 21,
                    height: 1.22,
                    letterSpacing: -0.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$buildingCount buildings  ·  $totalFlats flats ($occupiedFlats occupied)  ·  $totalMembers family members',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: onOpenDirectory,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.royalBlue,
                      ),
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Open Directory'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onOpenApartments,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                      ),
                      icon: const Icon(Icons.apartment_rounded),
                      label: const Text('30 Flats'),
                    ),
                    if (canAccessAdmin)
                      OutlinedButton.icon(
                        onPressed: onOpenAdmin,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                        icon: const Icon(Icons.admin_panel_settings_rounded),
                        label: const Text('Admin Panel'),
                      ),
                    OutlinedButton.icon(
                      onPressed: onOpenContacts,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                      icon: const Icon(Icons.call_rounded),
                      label: const Text('Call Portal'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onOpenIssues,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                      icon: const Icon(Icons.report_problem_rounded),
                      label: const Text('Issues'),
                    ),
                    FilledButton.icon(
                      onPressed: onOpenEmergency,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.emergencyRed,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.emergency_rounded),
                      label: const Text('112 SOS'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlockTile extends StatelessWidget {
  const _BlockTile({
    required this.block,
    required this.badgeText,
    required this.onTap,
  });

  final String block;
  final String badgeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final parts = block.split(' - ');
    final shortTitle = parts.first;
    final zoneName = parts.length > 1 ? parts[1] : block;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                decoration: const BoxDecoration(
                  gradient: AppTheme.avatarGradient,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.apartment_rounded,
                          size: 16,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            shortTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      zoneName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badgeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

class _PinnedSection extends StatelessWidget {
  const _PinnedSection({
    required this.controller,
    required this.authController,
    required this.favorites,
    required this.canViewPhone,
    required this.onOpenDirectory,
    required this.onCopyPhone,
  });

  final CommunityController controller;
  final AuthController authController;
  final List<Resident> favorites;
  final bool canViewPhone;
  final VoidCallback onOpenDirectory;
  final void Function(String name, String phone) onCopyPhone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.star_rounded,
          iconColor: AppTheme.pinnedAmber,
          title: 'Pinned Contacts',
          actionLabel: 'Favorites (${favorites.length})',
          onAction: () {
            controller.clearFilters();
            controller.toggleFavoritesFilter();
            onOpenDirectory();
          },
        ),
        const SizedBox(height: 10),
        if (favorites.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Star key residents to pin them here for quick access.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...favorites.take(3).map(
                (resident) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ResidentCard(
                    resident: resident,
                    compact: true,
                    canViewPhone: canViewPhone,
                    onTap: () => AppRoutes.openResidentDetail(
                      context,
                      controller: controller,
                      authController: authController,
                      residentId: resident.id,
                    ),
                    onToggleFavorite: () =>
                        controller.toggleFavorite(resident.id),
                    onCopyPhone: () =>
                        onCopyPhone(resident.fullName, resident.phone),
                  ),
                ),
              ),
      ],
    );
  }
}

class _RecentSection extends StatelessWidget {
  const _RecentSection({
    required this.controller,
    required this.authController,
    required this.recent,
    required this.canViewPhone,
    required this.onOpenDirectory,
    required this.onCopyPhone,
  });

  final CommunityController controller;
  final AuthController authController;
  final List<Resident> recent;
  final bool canViewPhone;
  final VoidCallback onOpenDirectory;
  final void Function(String name, String phone) onCopyPhone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.history_rounded,
          title: 'Recently Updated',
          actionLabel: 'Directory',
          onAction: () {
            controller.clearFilters();
            onOpenDirectory();
          },
        ),
        const SizedBox(height: 10),
        if (recent.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No directory entries yet. Authorized administrators can add records in Admin Management.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...recent.take(4).map(
                (resident) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ResidentCard(
                    resident: resident,
                    canViewPhone: canViewPhone,
                    onTap: () => AppRoutes.openResidentDetail(
                      context,
                      controller: controller,
                      authController: authController,
                      residentId: resident.id,
                    ),
                    onToggleFavorite: () =>
                        controller.toggleFavorite(resident.id),
                    onCopyPhone: () =>
                        onCopyPhone(resident.fullName, resident.phone),
                  ),
                ),
              ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    this.iconColor,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor ?? colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
