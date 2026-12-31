import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_constants.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/resident_card.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenDirectory,
    required this.onOpenContacts,
  });

  final CommunityController controller;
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
    final favorites = controller.favoriteResidents;
    final recent = controller.recentlyUpdatedResidents;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 640;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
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
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.offline_pin_outlined,
                              size: 15,
                              color: colors.onPrimaryContainer,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Offline Ready',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colors.primary,
                          Color.lerp(colors.primary, AppTheme.hillAccent, 0.35) ??
                              colors.tertiary,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SENJERIMALAI DIRECTORY HUB',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Maintain, organize, and find community records effortlessly',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${controller.totalHouseholds} households · '
                          '${controller.totalPeopleCount} total family members across '
                          '${controller.availableBlocks.length} blocks',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: onOpenDirectory,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: colors.primary,
                              ),
                              icon: const Icon(Icons.search),
                              label: const Text('Open Directory'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => AppRoutes.openResidentForm(
                                context,
                                controller: controller,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white70),
                              ),
                              icon: const Icon(Icons.person_add_outlined),
                              label: const Text('Add Resident'),
                            ),
                            OutlinedButton.icon(
                              onPressed: onOpenContacts,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white54),
                              ),
                              icon: const Icon(Icons.emergency_outlined),
                              label: const Text('Emergency'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 4 : 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 152,
                    ),
                    children: [
                      StatCard(
                        icon: Icons.people_outline,
                        label: 'Residents',
                        value: '${controller.totalResidents}',
                        subtitle: '${controller.activeCount} active',
                        onTap: () {
                          controller.clearFilters();
                          onOpenDirectory();
                        },
                      ),
                      StatCard(
                        icon: Icons.verified_outlined,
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
                        icon: Icons.groups_outlined,
                        label: 'Committee',
                        value: '${controller.committeeCount}',
                        accentColor: AppTheme.hillAccent,
                        subtitle:
                            '${controller.ownerCount} owners · ${controller.tenantCount} tenants',
                        onTap: () {
                          controller.clearFilters();
                          controller.toggleCommitteeFilter();
                          onOpenDirectory();
                        },
                      ),
                      StatCard(
                        icon: Icons.contact_phone_outlined,
                        label: 'Emergency',
                        value: '${controller.emergencyContactCount}',
                        accentColor: AppTheme.emergencyRed,
                        subtitle: '${controller.contacts.length} total contacts',
                        onTap: onOpenContacts,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'Browse by Block / Zone',
                    actionLabel: 'View all',
                    onAction: () {
                      controller.clearFilters();
                      onOpenDirectory();
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 102,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.availableBlocks.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final block = controller.availableBlocks[index];
                        final count = blockCounts[block] ?? 0;
                        final parts = block.split(' - ');
                        final shortTitle = parts.first;
                        final zoneName = parts.length > 1 ? parts[1] : block;
                        return SizedBox(
                          width: 158,
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                controller.clearFilters();
                                controller.filterByBlock(block);
                                onOpenDirectory();
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.apartment_outlined,
                                          size: 16,
                                          color: colors.primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            shortTitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      zoneName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      '$count ${count == 1 ? 'record' : 'records'}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (favorites.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: 'Pinned Contacts',
                      actionLabel: 'Favorites (${favorites.length})',
                      onAction: () {
                        controller.clearFilters();
                        controller.toggleFavoritesFilter();
                        onOpenDirectory();
                      },
                    ),
                    const SizedBox(height: 10),
                    ...favorites.take(3).map(
                          (resident) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ResidentCard(
                              resident: resident,
                              compact: true,
                              onTap: () => AppRoutes.openResidentDetail(
                                context,
                                controller: controller,
                                residentId: resident.id,
                              ),
                              onToggleFavorite: () =>
                                  controller.toggleFavorite(resident.id),
                              onCopyPhone: () => _copyPhone(
                                context,
                                resident.fullName,
                                resident.phone,
                              ),
                            ),
                          ),
                        ),
                  ],
                  const SizedBox(height: 20),
                  _SectionHeader(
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
                          'No directory entries yet. Tap "Add Resident" to get started.',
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
                              onTap: () => AppRoutes.openResidentDetail(
                                context,
                                controller: controller,
                                residentId: resident.id,
                              ),
                              onToggleFavorite: () =>
                                  controller.toggleFavorite(resident.id),
                              onCopyPhone: () => _copyPhone(
                                context,
                                resident.fullName,
                                resident.phone,
                              ),
                            ),
                          ),
                        ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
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
