import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/apartment_structure.dart';
import '../models/flat_ownership.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';
import '../widgets/flat_ownership_sheet.dart';

enum _OccupancyFilter { all, occupied, vacant }

class ApartmentsScreen extends StatefulWidget {
  const ApartmentsScreen({
    super.key,
    required this.controller,
    required this.authController,
    this.initialBuildingCode,
  });

  final CommunityController controller;
  final AuthController authController;
  final String? initialBuildingCode;

  @override
  State<ApartmentsScreen> createState() => _ApartmentsScreenState();
}

class _ApartmentsScreenState extends State<ApartmentsScreen> {
  String _selectedBuildingCode = 'ALL';
  _OccupancyFilter _occupancyFilter = _OccupancyFilter.all;

  @override
  void initState() {
    super.initState();
    if (widget.initialBuildingCode != null &&
        widget.initialBuildingCode!.isNotEmpty) {
      _selectedBuildingCode = widget.initialBuildingCode!.toUpperCase();
    }
  }

  @override
  void didUpdateWidget(covariant ApartmentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialBuildingCode != oldWidget.initialBuildingCode &&
        widget.initialBuildingCode != null &&
        widget.initialBuildingCode!.isNotEmpty) {
      _selectedBuildingCode = widget.initialBuildingCode!.toUpperCase();
    }
  }

  Future<void> _onTapUnit(
    ApartmentUnit unit,
    FlatOwnershipRecord? ownership,
  ) async {
    final isAdmin = widget.authController.permissions.canManageFlatOwnership;
    if (isAdmin && ownership != null && ownership.isConfigured) {
      final idx = ApartmentStructure.buildings
          .indexWhere((b) => b.code == unit.building.code);
      final buildingNum = idx == -1 ? 1 : idx + 1;
      final updated = await FlatOwnershipSheet.show(
        context,
        record: ownership,
        buildingLabel: 'Building $buildingNum · ${unit.building.displayName}',
      );
      if (updated == null || !mounted) return;
      await widget.controller.saveFlatOwnership(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated.isSold
                ? (updated.hasOwnerDetails
                    ? 'Saved owner for ${updated.unitCode}: ${updated.ownerName}'
                    : 'Marked ${updated.unitCode} as Sold (owner details pending)')
                : 'Marked ${updated.unitCode} as Unsold',
          ),
        ),
      );
      return;
    }

    if (unit.resident != null) {
      AppRoutes.openResidentDetail(
        context,
        controller: widget.controller,
        authController: widget.authController,
        residentId: unit.resident!.id,
      );
      return;
    }

    if (widget.authController.permissions.canAddResident) {
      AppRoutes.openResidentForm(
        context,
        controller: widget.controller,
        authController: widget.authController,
        initialBlock: unit.building.displayName,
        initialDoorNumber: unit.unitCode,
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${unit.building.title} · Flat ${unit.unitCode} is currently vacant.',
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
        final allUnits =
            ApartmentStructure.buildAllUnits(widget.controller.residents);
        final occupiedTotal = allUnits.where((u) => u.isOccupied).length;
        final vacantTotal = allUnits.length - occupiedTotal;
        final soldTotal =
            widget.controller.flatOwnership.where((r) => r.isSold).length;
        final unsoldTotal =
            widget.controller.flatOwnership.where((r) => r.isUnsold).length;

        final buildingsToShow = _selectedBuildingCode == 'ALL'
            ? ApartmentStructure.buildings
            : ApartmentStructure.buildings
                .where((b) => b.code == _selectedBuildingCode)
                .toList();

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Apartments (30 Flats)'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final crossAxisCount = width >= 960
                        ? 5
                        : width >= 600
                            ? 3
                            : 2;
                    final hPad = width >= 780 ? 24.0 : 16.0;

                    final sections = <Widget>[];
                    var totalMatchingUnits = 0;

                    for (final building in buildingsToShow) {
                      final buildingUnits = allUnits
                          .where((u) => u.building.code == building.code)
                          .toList();
                      final buildingOccupied =
                          buildingUnits.where((u) => u.isOccupied).length;

                      final filteredUnits = buildingUnits.where((unit) {
                        switch (_occupancyFilter) {
                          case _OccupancyFilter.all:
                            return true;
                          case _OccupancyFilter.occupied:
                            return unit.isOccupied;
                          case _OccupancyFilter.vacant:
                            return !unit.isOccupied;
                        }
                      }).toList();

                      if (filteredUnits.isEmpty) continue;
                      totalMatchingUnits += filteredUnits.length;

                      final isConfigured = widget.controller
                          .isBuildingOwnershipConfigured(building.code);
                      final soldCount =
                          widget.controller.soldCountForBuilding(building.code);
                      final unsoldCount = widget.controller
                          .unsoldCountForBuilding(building.code);
                      final enteredCount = widget.controller
                          .enteredOwnersCountForBuilding(building.code);
                      final ownershipMap = <String, FlatOwnershipRecord>{
                        for (final rec in widget.controller
                            .ownershipForBuilding(building.code))
                          rec.unitCode.toUpperCase(): rec,
                      };

                      sections.add(
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: _BuildingSection(
                            building: building,
                            units: filteredUnits,
                            ownershipMap: ownershipMap,
                            isOwnershipConfigured: isConfigured,
                            soldCount: soldCount,
                            unsoldCount: unsoldCount,
                            enteredOwnersCount: enteredCount,
                            occupiedCount: buildingOccupied,
                            totalCount: buildingUnits.length,
                            crossAxisCount: crossAxisCount,
                            canManageOwnership: widget
                                .authController
                                .permissions
                                .canManageFlatOwnership,
                            onManageOwners: () =>
                                AppRoutes.openBuildingOwnership(
                              context,
                              controller: widget.controller,
                              authController: widget.authController,
                              buildingCode: building.code,
                            ),
                            onTapUnit: (unit) => _onTapUnit(
                              unit,
                              ownershipMap[unit.unitCode.toUpperCase()],
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView(
                      padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 32),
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
                                '3 Buildings · 10 Flats Each · 30 Total Flats',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Building A (A-101 to A-110) · Building B (B-101 to B-110) · Building C (C-101 to C-110)',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  _HeroMetricPill(
                                    icon: Icons.apartment_rounded,
                                    label: '3 Buildings',
                                  ),
                                  _HeroMetricPill(
                                    icon: Icons.grid_view_rounded,
                                    label: '30 Flats',
                                  ),
                                  _HeroMetricPill(
                                    icon: Icons.verified_rounded,
                                    label: '$soldTotal Sold',
                                  ),
                                  _HeroMetricPill(
                                    icon: Icons.sell_outlined,
                                    label: '$unsoldTotal Unsold',
                                  ),
                                  _HeroMetricPill(
                                    icon: Icons.check_circle_rounded,
                                    label: '$occupiedTotal Occupied',
                                  ),
                                  _HeroMetricPill(
                                    icon: Icons.meeting_room_outlined,
                                    label: '$vacantTotal Vacant',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: const Text('All (30)'),
                                  selected: _selectedBuildingCode == 'ALL',
                                  onSelected: (_) => setState(
                                    () => _selectedBuildingCode = 'ALL',
                                  ),
                                ),
                              ),
                              ...ApartmentStructure.buildings.map((b) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text('${b.title} (10)'),
                                    selected: _selectedBuildingCode == b.code,
                                    onSelected: (_) => setState(
                                      () => _selectedBuildingCode = b.code,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilterChip(
                              label: const Text('All Status'),
                              selected:
                                  _occupancyFilter == _OccupancyFilter.all,
                              onSelected: (_) => setState(
                                () => _occupancyFilter = _OccupancyFilter.all,
                              ),
                            ),
                            FilterChip(
                              label: Text('Occupied ($occupiedTotal)'),
                              selected:
                                  _occupancyFilter == _OccupancyFilter.occupied,
                              onSelected: (_) => setState(
                                () => _occupancyFilter =
                                    _OccupancyFilter.occupied,
                              ),
                            ),
                            FilterChip(
                              label: Text('Vacant ($vacantTotal)'),
                              selected:
                                  _occupancyFilter == _OccupancyFilter.vacant,
                              onSelected: (_) => setState(
                                () =>
                                    _occupancyFilter = _OccupancyFilter.vacant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color:
                                colors.primaryContainer.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.authController.permissions
                                          .canAddResident
                                      ? 'Showing $totalMatchingUnits flat(s). Tap an occupied flat for details or a vacant flat to register a resident.'
                                      : 'Showing $totalMatchingUnits flat(s). Tap an occupied flat to view resident contact details.',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _SeparateRentalBanner(
                          occupiedCount: widget.controller.occupiedRentalCount,
                          vacantCount: widget.controller.vacantRentalCount,
                          totalHouses: widget.controller.rentalHouses.length,
                          onOpen: () => AppRoutes.openRentalBuilding(
                            context,
                            controller: widget.controller,
                            authController: widget.authController,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (sections.isEmpty)
                          EmptyState(
                            icon: Icons.apartment_rounded,
                            title: 'No flats match this filter',
                            message:
                                'Reset the building or occupancy filter to see all 30 flats.',
                            actionLabel: 'Show All 30 Flats',
                            onAction: () {
                              setState(() {
                                _selectedBuildingCode = 'ALL';
                                _occupancyFilter = _OccupancyFilter.all;
                              });
                            },
                          )
                        else
                          ...sections,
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

class _BuildingSection extends StatelessWidget {
  const _BuildingSection({
    required this.building,
    required this.units,
    required this.ownershipMap,
    required this.isOwnershipConfigured,
    required this.soldCount,
    required this.unsoldCount,
    required this.enteredOwnersCount,
    required this.occupiedCount,
    required this.totalCount,
    required this.crossAxisCount,
    required this.canManageOwnership,
    required this.onManageOwners,
    required this.onTapUnit,
  });

  final ApartmentBuilding building;
  final List<ApartmentUnit> units;
  final Map<String, FlatOwnershipRecord> ownershipMap;
  final bool isOwnershipConfigured;
  final int soldCount;
  final int unsoldCount;
  final int enteredOwnersCount;
  final int occupiedCount;
  final int totalCount;
  final int crossAxisCount;
  final bool canManageOwnership;
  final VoidCallback onManageOwners;
  final ValueChanged<ApartmentUnit> onTapUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: AppTheme.avatarGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  building.code,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      building.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${building.code}-101 to ${building.code}-110 · $totalCount flats',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$occupiedCount / $totalCount occupied',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (isOwnershipConfigured) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StatusBadge(
                  label: '$soldCount Sold',
                  color: AppTheme.verifiedGreen,
                ),
                _StatusBadge(
                  label: '$unsoldCount Unsold',
                  color: AppTheme.pinnedAmber,
                ),
                _StatusBadge(
                  label: '$enteredOwnersCount / $soldCount Owners Entered',
                  color: colors.primary,
                ),
                if (canManageOwnership)
                  FilledButton.tonalIcon(
                    onPressed: onManageOwners,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 17),
                    label: const Text('Manage Owners'),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 132,
            ),
            itemCount: units.length,
            itemBuilder: (context, index) {
              final unit = units[index];
              return _FlatTile(
                unit: unit,
                ownership: ownershipMap[unit.unitCode.toUpperCase()],
                onTap: () => onTapUnit(unit),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _FlatTile extends StatelessWidget {
  const _FlatTile({
    required this.unit,
    required this.onTap,
    this.ownership,
  });

  final ApartmentUnit unit;
  final FlatOwnershipRecord? ownership;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasSaleStatus = ownership != null && ownership!.isConfigured;
    final isSold = hasSaleStatus ? ownership!.isSold : unit.isOccupied;
    final occupied = unit.isOccupied;

    final statusColor = hasSaleStatus
        ? (isSold ? AppTheme.verifiedGreen : AppTheme.pinnedAmber)
        : (occupied ? AppTheme.verifiedGreen : colors.primary);
    final bgColor = statusColor.withValues(alpha: 0.08);
    final borderColor = hasSaleStatus
        ? statusColor.withValues(alpha: 0.35)
        : (occupied
            ? AppTheme.verifiedGreen.withValues(alpha: 0.35)
            : AppTheme.cardBorderColor(context));

    final subtitleText = hasSaleStatus
        ? (isSold
            ? (ownership!.hasOwnerDetails
                ? ownership!.ownerName
                : 'Owner pending')
            : 'Unsold flat')
        : (occupied ? unit.resident!.fullName : 'Available flat');
    final badgeLabel = hasSaleStatus
        ? (isSold ? 'Sold' : 'Unsold')
        : (occupied ? 'Occupied' : 'Vacant');
    final badgeIcon = hasSaleStatus
        ? (isSold ? Icons.verified_rounded : Icons.sell_outlined)
        : (occupied
            ? (unit.resident!.isVerified
                ? Icons.verified_rounded
                : Icons.person_rounded)
            : Icons.meeting_room_outlined);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      unit.building.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'F${unit.floorNumber}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unit.unitCode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: (hasSaleStatus
                              ? ownership!.hasOwnerDetails
                              : occupied)
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                      fontWeight: (hasSaleStatus
                              ? ownership!.hasOwnerDetails
                              : occupied)
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 12, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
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

class _SeparateRentalBanner extends StatelessWidget {
  const _SeparateRentalBanner({
    required this.occupiedCount,
    required this.vacantCount,
    required this.totalHouses,
    required this.onOpen,
  });

  final int occupiedCount;
  final int vacantCount;
  final int totalHouses;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
        boxShadow: AppTheme.softShadow(context),
      ),
      padding: const EdgeInsets.all(15),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.home_work_rounded, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Separate Rental Building ($totalHouses Houses)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$occupiedCount Occupied · $vacantCount Vacant (R-1 to R-6)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          FilledButton.tonalIcon(
            onPressed: onOpen,
            icon: const Icon(Icons.open_in_new_rounded, size: 17),
            label: const Text('Open Rental Building'),
          ),
        ],
      ),
    );
  }
}

class _HeroMetricPill extends StatelessWidget {
  const _HeroMetricPill({required this.icon, required this.label});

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
