import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_directory_entry.dart';
import '../models/resident.dart';
import '../models/user_account.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/official_directory_card.dart';
import '../widgets/resident_card.dart';

enum _DirectoryMode { official, members }

enum _OfficialKindFilter { all, owners, rented }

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
  final TextEditingController _officialSearchController =
      TextEditingController();

  _DirectoryMode _mode = _DirectoryMode.official;
  _OfficialKindFilter _officialKind = _OfficialKindFilter.all;
  String _officialBuildingFilter = 'ALL';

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
    _officialSearchController.dispose();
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
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        widget.authController,
      ]),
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

        final officialEntries = widget.controller.officialDirectoryEntries;
        final ownerCount = widget.controller.officialOwnerEntriesCount;
        final rentalCount = widget.controller.officialRentalEntriesCount;
        final enteredCount = widget.controller.enteredOfficialEntriesCount;
        final isOfficialMode = _mode == _DirectoryMode.official;
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Community Directory'),
            actions: [
              if (!isOfficialMode) ...[
                IconButton(
                  tooltip: filter.groupByBlock
                      ? 'Switch to flat list'
                      : 'Group by building',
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
            ],
          ),
          floatingActionButton: null,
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
                          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<_DirectoryMode>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment<_DirectoryMode>(
                                  value: _DirectoryMode.official,
                                  label: Text(
                                    'Official (${officialEntries.length})',
                                  ),
                                  icon: const Icon(Icons.verified_user_rounded),
                                ),
                                const ButtonSegment<_DirectoryMode>(
                                  value: _DirectoryMode.members,
                                  label: Text('Member Records'),
                                  icon: Icon(Icons.contacts_rounded),
                                ),
                              ],
                              selected: <_DirectoryMode>{_mode},
                              onSelectionChanged: (sel) {
                                if (sel.isNotEmpty) {
                                  setState(() => _mode = sel.first);
                                }
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: isOfficialMode
                              ? _buildOfficialDirectory(
                                  context,
                                  entries: officialEntries,
                                  ownerCount: ownerCount,
                                  rentalCount: rentalCount,
                                  enteredCount: enteredCount,
                                  useTwoColumn: useGrid,
                                  hPad: hPad,
                                )
                              : _buildMemberRecordsDirectory(
                                  context,
                                  useGrid: useGrid,
                                  hPad: hPad,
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

  Widget _buildOfficialDirectory(
    BuildContext context, {
    required List<CommunityDirectoryEntry> entries,
    required int ownerCount,
    required int rentalCount,
    required int enteredCount,
    required bool useTwoColumn,
    required double hPad,
  }) {
    final viewerRole = widget.authController.currentRole;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final b1Count = entries.where((e) => e.buildingCode == 'A').length;
    final b2Count = entries.where((e) => e.buildingCode == 'B').length;
    final b3Count = entries.where((e) => e.buildingCode == 'C').length;
    final rCount = entries.where((e) => e.buildingCode == 'R').length;

    final filtered = entries.where((entry) {
      if (_officialKind == _OfficialKindFilter.owners && !entry.isOwner) {
        return false;
      }
      if (_officialKind == _OfficialKindFilter.rented && !entry.isRentedFamily) {
        return false;
      }
      if (_officialBuildingFilter != 'ALL' &&
          entry.buildingCode != _officialBuildingFilter) {
        return false;
      }
      return entry.matchesQuery(
        _officialSearchController.text,
        viewerRole: viewerRole,
      );
    }).toList();

    final hasFilter = _officialSearchController.text.trim().isNotEmpty ||
        _officialKind != _OfficialKindFilter.all ||
        _officialBuildingFilter != 'ALL';

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 18, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$ownerCount Apartment Owners + $rentalCount Rented Families '
                    '(${entries.length} total) · $enteredCount actual entered. '
                    'No invented personal info is displayed.',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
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
              controller: _officialSearchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText:
                    'Search building, flat/house no., or entered name...',
                prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
                suffixIcon: _officialSearchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _officialSearchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: hPad),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('All (${entries.length})'),
                  selected: _officialBuildingFilter == 'ALL',
                  onSelected: (_) =>
                      setState(() => _officialBuildingFilter = 'ALL'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('Building 1 ($b1Count)'),
                  selected: _officialBuildingFilter == 'A',
                  onSelected: (_) =>
                      setState(() => _officialBuildingFilter = 'A'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('Building 2 ($b2Count)'),
                  selected: _officialBuildingFilter == 'B',
                  onSelected: (_) =>
                      setState(() => _officialBuildingFilter = 'B'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('Building 3 ($b3Count)'),
                  selected: _officialBuildingFilter == 'C',
                  onSelected: (_) =>
                      setState(() => _officialBuildingFilter = 'C'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('Rental Bldg ($rCount)'),
                  selected: _officialBuildingFilter == 'R',
                  onSelected: (_) =>
                      setState(() => _officialBuildingFilter = 'R'),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 6),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All Types'),
                        selected: _officialKind == _OfficialKindFilter.all,
                        onSelected: (_) => setState(
                          () => _officialKind = _OfficialKindFilter.all,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text('Owners ($ownerCount)'),
                        selected: _officialKind == _OfficialKindFilter.owners,
                        onSelected: (_) => setState(
                          () => _officialKind = _OfficialKindFilter.owners,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text('Rented ($rentalCount)'),
                        selected: _officialKind == _OfficialKindFilter.rented,
                        onSelected: (_) => setState(
                          () => _officialKind = _OfficialKindFilter.rented,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (hasFilter)
                TextButton(
                  onPressed: () {
                    _officialSearchController.clear();
                    setState(() {
                      _officialKind = _OfficialKindFilter.all;
                      _officialBuildingFilter = 'ALL';
                    });
                  },
                  child: const Text('Clear'),
                ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyState(
                  icon: Icons.person_search_rounded,
                  title: 'No matching directory entries',
                  message:
                      'Try another building, flat/house number, or reset filters.',
                  actionLabel: 'Show All ${entries.length}',
                  onAction: () {
                    _officialSearchController.clear();
                    setState(() {
                      _officialKind = _OfficialKindFilter.all;
                      _officialBuildingFilter = 'ALL';
                    });
                  },
                )
              : useTwoColumn
                  ? _buildTwoColumnOfficialList(
                      filtered,
                      viewerRole: viewerRole,
                      hPad: hPad,
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 32),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _buildOfficialCard(
                        filtered[index],
                        viewerRole: viewerRole,
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildTwoColumnOfficialList(
    List<CommunityDirectoryEntry> items, {
    required UserRole viewerRole,
    required double hPad,
  }) {
    final rowCount = (items.length + 1) ~/ 2;
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 32),
      itemCount: rowCount,
      itemBuilder: (context, rowIndex) {
        final leftIdx = rowIndex * 2;
        final rightIdx = leftIdx + 1;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildOfficialCard(
                  items[leftIdx],
                  viewerRole: viewerRole,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: rightIdx < items.length
                    ? _buildOfficialCard(
                        items[rightIdx],
                        viewerRole: viewerRole,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOfficialCard(
    CommunityDirectoryEntry entry, {
    required UserRole viewerRole,
  }) {
    final canCopy =
        viewerRole == UserRole.admin && entry.phone.isNotEmpty;
    return OfficialDirectoryCard(
      entry: entry,
      viewerRole: viewerRole,
      onCopyPhone: canCopy
          ? () => _copyPhone(entry.unitLabel, entry.phone)
          : null,
      // Add/edit/delete actions are centralized inside Admin Management.
      onEdit: null,
    );
  }

  Widget _buildMemberRecordsDirectory(
    BuildContext context, {
    required bool useGrid,
    required double hPad,
  }) {
    final filter = widget.controller.filter;
    final isAdmin = widget.authController.permissions.canAccessAdminManagement;
    final residents = widget.controller.filteredResidents
        .where(
          (r) => r.matchesQuery(
            filter.query,
            includePrivateFields: isAdmin,
          ),
        )
        .toList();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 10),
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
                hintText: isAdmin
                    ? 'Search name, door no., building, phone, blood group...'
                    : 'Search name, door no., building, blood group...',
                prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          widget.controller.updateSearchQuery('');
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
                  avatar: const Icon(Icons.verified_rounded, size: 16),
                  label: const Text('Verified'),
                  selected: filter.verifiedOnly,
                  onSelected: (_) => widget.controller.toggleVerifiedFilter(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  avatar: const Icon(Icons.star_rounded, size: 16),
                  label: const Text('Favorites'),
                  selected: filter.favoritesOnly,
                  onSelected: (_) => widget.controller.toggleFavoritesFilter(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  avatar: const Icon(Icons.groups_rounded, size: 16),
                  label: const Text('Committee'),
                  selected: filter.committeeOnly,
                  onSelected: (_) => widget.controller.toggleCommitteeFilter(),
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
                          ? filter.copyWith(residencyType: 'Owner')
                          : filter.copyWith(clearResidencyType: true),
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
                          ? filter.copyWith(residencyType: 'Tenant')
                          : filter.copyWith(clearResidencyType: true),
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
                    onDeleted: () => widget.controller.filterByBlock(null),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.filter_list_rounded, size: 16, color: colors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Showing ${residents.length} of '
                    '${widget.controller.totalResidents} sample records · '
                    '${filter.sortBy.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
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
                      padding: const EdgeInsets.symmetric(horizontal: 8),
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
                      : 'Authorized administrators can add member records inside Admin Management.',
                  actionLabel: filter.hasAnyFilter ? 'Clear filters' : null,
                  onAction: filter.hasAnyFilter ? _clearAllFilters : null,
                )
              : filter.groupByBlock
                  ? _buildGroupedList(residents, useGrid, hPad)
                  : useGrid
                      ? GridView.builder(
                          padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 96),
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
                          padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 96),
                          itemCount: residents.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) =>
                              _buildCard(residents[index]),
                        ),
        ),
      ],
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
    final canViewPhone =
        widget.authController.permissions.canAccessAdminManagement;
    return ResidentCard(
      resident: resident,
      canViewPhone: canViewPhone,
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
