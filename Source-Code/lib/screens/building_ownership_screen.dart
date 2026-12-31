import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/apartment_structure.dart';
import '../models/flat_ownership.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';
import '../widgets/flat_ownership_sheet.dart';

enum _OwnershipFilter { all, sold, unsold, pendingOwner }

class BuildingOwnershipScreen extends StatefulWidget {
  const BuildingOwnershipScreen({
    super.key,
    required this.controller,
    required this.authController,
    required this.buildingCode,
  });

  final CommunityController controller;
  final AuthController authController;
  final String buildingCode;

  @override
  State<BuildingOwnershipScreen> createState() =>
      _BuildingOwnershipScreenState();
}

class _BuildingOwnershipScreenState extends State<BuildingOwnershipScreen> {
  final TextEditingController _searchController = TextEditingController();
  _OwnershipFilter _filter = _OwnershipFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ApartmentBuilding get _building {
    final code = widget.buildingCode.toUpperCase();
    for (final b in ApartmentStructure.buildings) {
      if (b.code.toUpperCase() == code) return b;
    }
    return ApartmentStructure.buildings.first;
  }

  int get _buildingNumber {
    final idx =
        ApartmentStructure.buildings.indexWhere((b) => b.code == _building.code);
    return idx == -1 ? 1 : idx + 1;
  }

  Future<void> _copyPhone(String unitCode, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $unitCode owner phone: $phone')),
    );
  }

  Future<void> _editOwnership(FlatOwnershipRecord record) async {
    final updated = await FlatOwnershipSheet.show(
      context,
      record: record,
      buildingLabel: 'Building $_buildingNumber · ${_building.displayName}',
    );
    if (updated == null || !mounted) return;
    await widget.controller.saveFlatOwnership(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated.isSold
              ? (updated.hasOwnerDetails
                  ? 'Saved owner details for ${updated.unitCode}: ${updated.ownerName}'
                  : 'Marked ${updated.unitCode} as Sold (owner details pending)')
              : 'Marked ${updated.unitCode} as Unsold',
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
        final building = _building;
        final title = 'Building $_buildingNumber Owners';

        if (!widget.authController.permissions.canManageFlatOwnership) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: const EmptyState(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Administrator access required',
              message:
                  'Only administrators can manage Sold/Unsold flat status and actual owner details.',
            ),
          );
        }

        final allRecords = widget.controller.ownershipForBuilding(building.code);
        final soldCount = allRecords.where((r) => r.isSold).length;
        final unsoldCount = allRecords.where((r) => r.isUnsold).length;
        final enteredCount =
            allRecords.where((r) => r.isSold && r.hasOwnerDetails).length;
        final pendingOwnerCount = soldCount - enteredCount;

        final query = _searchController.text.trim().toLowerCase();
        final filtered = allRecords.where((record) {
          switch (_filter) {
            case _OwnershipFilter.all:
              break;
            case _OwnershipFilter.sold:
              if (!record.isSold) return false;
            case _OwnershipFilter.unsold:
              if (!record.isUnsold) return false;
            case _OwnershipFilter.pendingOwner:
              if (!record.isSold || record.hasOwnerDetails) return false;
          }
          if (query.isEmpty) return true;
          final hay = <String>[
            record.unitCode,
            record.flatNumber,
            record.ownerName,
            record.ownerPhone,
            record.ownerEmail,
            record.deedReference,
            record.notes,
          ].join(' ').toLowerCase();
          return hay.contains(query);
        }).toList();

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: Text(title)),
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
                          Text(
                            'Building $_buildingNumber · ${building.displayName}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Enter and manage actual owner details for all ${allRecords.length} flats.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _SummaryPill(label: '${allRecords.length} Flats'),
                              _SummaryPill(label: '$soldCount Sold'),
                              _SummaryPill(label: '$unsoldCount Unsold'),
                              _SummaryPill(
                                label: '$enteredCount / $soldCount Owners Entered',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search flat no., owner name, phone, deed...',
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
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text('All (${allRecords.length})'),
                          selected: _filter == _OwnershipFilter.all,
                          onSelected: (_) =>
                              setState(() => _filter = _OwnershipFilter.all),
                        ),
                        ChoiceChip(
                          label: Text('Sold ($soldCount)'),
                          selected: _filter == _OwnershipFilter.sold,
                          onSelected: (_) =>
                              setState(() => _filter = _OwnershipFilter.sold),
                        ),
                        ChoiceChip(
                          label: Text('Unsold ($unsoldCount)'),
                          selected: _filter == _OwnershipFilter.unsold,
                          onSelected: (_) =>
                              setState(() => _filter = _OwnershipFilter.unsold),
                        ),
                        ChoiceChip(
                          label: Text('Pending Owner ($pendingOwnerCount)'),
                          selected: _filter == _OwnershipFilter.pendingOwner,
                          onSelected: (_) => setState(
                            () => _filter = _OwnershipFilter.pendingOwner,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      EmptyState(
                        icon: Icons.apartment_rounded,
                        title: 'No matching flats',
                        message: 'Clear search or filter to view all flats.',
                        actionLabel: 'Show All Flats',
                        onAction: () {
                          _searchController.clear();
                          setState(() => _filter = _OwnershipFilter.all);
                        },
                      )
                    else
                      ...filtered.map(
                        (record) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _OwnershipCard(
                            record: record,
                            onEdit: () => _editOwnership(record),
                            onCopyPhone: record.ownerPhone.isNotEmpty
                                ? () => _copyPhone(
                                      record.unitCode,
                                      record.ownerPhone,
                                    )
                                : null,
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

class _OwnershipCard extends StatelessWidget {
  const _OwnershipCard({
    required this.record,
    required this.onEdit,
    this.onCopyPhone,
  });

  final FlatOwnershipRecord record;
  final VoidCallback onEdit;
  final VoidCallback? onCopyPhone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sold = record.isSold;
    final accent = sold ? AppTheme.verifiedGreen : AppTheme.pinnedAmber;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: sold && !record.hasOwnerDetails
              ? AppTheme.pinnedAmber.withValues(alpha: 0.45)
              : AppTheme.cardBorderColor(context),
        ),
        boxShadow: AppTheme.softShadow(context),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  gradient: AppTheme.avatarGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  record.unitCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sold
                          ? (record.hasOwnerDetails
                              ? record.ownerName
                              : 'Owner details pending')
                          : 'Unsold / Available',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: sold && record.hasOwnerDetails
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Flat ${record.flatNumber} · Updated ${Formatters.relativeDate(record.updatedAt)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  record.status.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          if (sold && record.hasOwnerDetails) ...[
            const SizedBox(height: 10),
            if (record.ownerPhone.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.phone_rounded, size: 15, color: colors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      record.ownerPhone,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  if (onCopyPhone != null)
                    IconButton(
                      tooltip: 'Copy owner phone',
                      visualDensity: VisualDensity.compact,
                      onPressed: onCopyPhone,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 16,
                        color: colors.primary,
                      ),
                    ),
                ],
              ),
            if (record.ownerEmail.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  record.ownerEmail,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            if (record.deedReference.isNotEmpty ||
                record.purchaseDate.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  [
                    if (record.purchaseDate.isNotEmpty)
                      'Date: ${record.purchaseDate}',
                    if (record.deedReference.isNotEmpty)
                      'Ref: ${record.deedReference}',
                  ].join('  ·  '),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
          if (record.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              record.notes,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: onEdit,
              icon: Icon(
                sold && record.hasOwnerDetails
                    ? Icons.edit_rounded
                    : Icons.person_add_alt_1_rounded,
                size: 17,
              ),
              label: Text(
                sold
                    ? (record.hasOwnerDetails
                        ? 'Edit Owner'
                        : 'Enter Owner Details')
                    : 'Manage Status',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.label});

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
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
