import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/resident.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/resident_card.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({
    super.key,
    required this.controller,
    required this.authController,
  });

  final CommunityController controller;
  final AuthController authController;

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.filter.query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyPhone(String name, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $name phone: $phone')),
    );
  }

  Future<void> _openFilters() async {
    final result = await DirectoryFilterSheet.show(
      context,
      initialFilter: widget.controller.filter,
      availableBlocks: widget.controller.availableBlocks,
    );
    if (result != null) {
      widget.controller.updateFilter(result);
    }
  }

  void _clearAllFilters() {
    _searchController.clear();
    widget.controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final filter = widget.controller.filter;
        if (filter.query.isEmpty && _searchController.text.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                widget.controller.filter.query.isEmpty &&
                _searchController.text.isNotEmpty) {
              _searchController.clear();
            }
          });
        }

        final residents = widget.controller.filteredResidents;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Community Directory'),
            actions: [
              IconButton(
                tooltip: filter.groupByBlock
                    ? 'Switch to flat list'
                    : 'Group by block',
                onPressed: widget.controller.toggleGroupByBlock,
                icon: Icon(
                  filter.groupByBlock
                      ? Icons.view_agenda_rounded
                      : Icons.workspaces_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Filter & sort',
                onPressed: _openFilters,
                icon: Badge(
                  isLabelVisible: filter.activeFacetCount > 0,
                  backgroundColor: colors.primary,
                  label: Text('${filter.activeFacetCount}'),
                  child: const Icon(Icons.tune_rounded),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          floatingActionButton: widget.authController.permissions.canAddResident
              ? FloatingActionButton.extended(
                  heroTag: 'add_resident_fab',
                  onPressed: () => AppRoutes.openResidentForm(
                    context,
                    controller: widget.controller,
                  ),
                  icon: const Icon(Icons.person_add_rounded),
                  label: const Text('Add Resident'),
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
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: AppTheme.softShadow(context),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: widget.controller.updateSearchQuery,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText:
                                    'Search name, door no., block, phone, blood group...',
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
                                          widget.controller
                                              .updateSearchQuery('');
                                        },
                                        icon: const Icon(Icons.close_rounded),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 44,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(horizontal: hPad),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  avatar: const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Verified'),
                                  selected: filter.verifiedOnly,
                                  onSelected: (_) =>
                                      widget.controller.toggleVerifiedFilter(),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  avatar: const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Favorites'),
                                  selected: filter.favoritesOnly,
                                  onSelected: (_) =>
                                      widget.controller.toggleFavoritesFilter(),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  avatar: const Icon(
                                    Icons.groups_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Committee'),
                                  selected: filter.committeeOnly,
                                  onSelected: (_) =>
                                      widget.controller.toggleCommitteeFilter(),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: const Text('Owners'),
                                  selected: filter.residencyType == 'Owner',
                                  onSelected: (selected) {
                                    widget.controller.updateFilter(
                                      selected
                                          ? filter.copyWith(
                                              residencyType: 'Owner',
                                            )
                                          : filter.copyWith(
                                              clearResidencyType: true,
                                            ),
                                    );
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: const Text('Tenants'),
                                  selected: filter.residencyType == 'Tenant',
                                  onSelected: (selected) {
                                    widget.controller.updateFilter(
                                      selected
                                          ? filter.copyWith(
                                              residencyType: 'Tenant',
                                            )
                                          : filter.copyWith(
                                              clearResidencyType: true,
                                            ),
                                    );
                                  },
                                ),
                              ),
                              if (filter.block != null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: InputChip(
                                    label: Text(filter.block!),
                                    selected: true,
                                    onDeleted: () =>
                                        widget.controller.filterByBlock(null),
                                  ),
                                ),
                              if (filter.bloodGroup != null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: InputChip(
                                    label: Text('Blood: ${filter.bloodGroup}'),
                                    selected: true,
                                    onDeleted: () =>
                                        widget.controller.updateFilter(
                                      filter.copyWith(clearBloodGroup: true),
                                    ),
                                  ),
                                ),
                              if (filter.role != null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: InputChip(
                                    label: Text(filter.role!),
                                    selected: true,
                                    onDeleted: () =>
                                        widget.controller.updateFilter(
                                      filter.copyWith(clearRole: true),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer
                                  .withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.filter_list_rounded,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Showing ${residents.length} of '
                                    '${widget.controller.totalResidents} records · '
                                    '${filter.sortBy.label}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: colors.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (filter.hasAnyFilter)
                                  TextButton(
                                    onPressed: _clearAllFilters,
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(0, 28),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('Clear'),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: residents.isEmpty
                              ? EmptyState(
                                  icon: Icons.person_search_rounded,
                                  title: 'No matching residents',
                                  message: filter.hasAnyFilter
                                      ? 'Try changing your search text or clearing active filters.'
                                      : 'Add the first resident record to start organizing your Senjerimalai directory.',
                                  actionLabel: filter.hasAnyFilter
                                      ? 'Clear filters'
                                      : widget.authController.permissions
                                              .canAddResident
                                          ? 'Add Resident'
                                          : null,
                                  onAction: filter.hasAnyFilter
                                      ? _clearAllFilters
                                      : widget.authController.permissions
                                              .canAddResident
                                          ? () => AppRoutes.openResidentForm(
                                                context,
                                                controller: widget.controller,
                                              )
                                          : null,
                                )
                              : filter.groupByBlock
                                  ? _buildGroupedList(residents, useGrid, hPad)
                                  : useGrid
                                      ? GridView.builder(
                                          padding: EdgeInsets.fromLTRB(
                                            hPad,
                                            6,
                                            hPad,
                                            96,
                                          ),
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            mainAxisSpacing: 12,
                                            crossAxisSpacing: 12,
                                            mainAxisExtent: 212,
                                          ),
                                          itemCount: residents.length,
                                          itemBuilder: (context, index) =>
                                              _buildCard(residents[index]),
                                        )
                                      : ListView.separated(
                                          padding: EdgeInsets.fromLTRB(
                                            hPad,
                                            6,
                                            hPad,
                                            96,
                                          ),
                                          itemCount: residents.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                          itemBuilder: (context, index) =>
                                              _buildCard(residents[index]),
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

  Widget _buildGroupedList(
    List<Resident> residents,
    bool useGrid,
    double hPad,
  ) {
    final grouped = <String, List<Resident>>{};
    for (final resident in residents) {
      grouped.putIfAbsent(resident.block, () => <Resident>[]).add(resident);
    }
    final blockKeys = grouped.keys.toList()..sort();

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 96),
      itemCount: blockKeys.length,
      itemBuilder: (context, index) {
        final block = blockKeys[index];
        final entries = grouped[block]!;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 4 : 18, bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.cardBorderColor(context)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.apartment_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        block,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppTheme.avatarGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${entries.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (useGrid)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 212,
                ),
                itemCount: entries.length,
                itemBuilder: (context, itemIndex) =>
                    _buildCard(entries[itemIndex]),
              )
            else
              ...entries.map(
                (resident) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildCard(resident),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCard(Resident resident) {
    return ResidentCard(
      resident: resident,
      onTap: () => AppRoutes.openResidentDetail(
        context,
        controller: widget.controller,
        authController: widget.authController,
        residentId: resident.id,
      ),
      onToggleFavorite: () => widget.controller.toggleFavorite(resident.id),
      onCopyPhone: () => _copyPhone(resident.fullName, resident.phone),
    );
  }
}
