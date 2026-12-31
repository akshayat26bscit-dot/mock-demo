import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/rental_house.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';
import '../widgets/rental_house_sheet.dart';

enum _RentalFilter { all, occupied, vacant, pendingDetails }

class RentalBuildingScreen extends StatefulWidget {
  const RentalBuildingScreen({
    super.key,
    required this.controller,
    required this.authController,
  });

  final CommunityController controller;
  final AuthController authController;

  @override
  State<RentalBuildingScreen> createState() => _RentalBuildingScreenState();
}

class _RentalBuildingScreenState extends State<RentalBuildingScreen> {
  _RentalFilter _filter = _RentalFilter.all;

  Future<void> _copyPhone(String code, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $code phone: $phone')),
    );
  }

  Future<void> _editHouse(RentalHouse house) async {
    final updated = await RentalHouseSheet.show(context, house: house);
    if (updated == null || !mounted) return;
    await widget.controller.saveRentalHouse(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated.isOccupied
              ? (updated.hasFamilyDetails
                  ? 'Saved rented family for ${updated.houseCode}: ${updated.tenantName}'
                  : 'Marked ${updated.houseCode} as Occupied (family details pending)')
              : 'Marked ${updated.houseCode} as Vacant',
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
        final houses = widget.controller.rentalHouses;
        final occupiedCount = widget.controller.occupiedRentalCount;
        final vacantCount = widget.controller.vacantRentalCount;
        final enteredCount = widget.controller.enteredRentalFamiliesCount;
        final pendingCount = occupiedCount - enteredCount;
        final isAdmin = widget.authController.permissions.canManageRentals;

        final filtered = houses.where((h) {
          switch (_filter) {
            case _RentalFilter.all:
              return true;
            case _RentalFilter.occupied:
              return h.isOccupied;
            case _RentalFilter.vacant:
              return h.isVacant;
            case _RentalFilter.pendingDetails:
              return h.isOccupied && !h.hasFamilyDetails;
          }
        }).toList();

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Rental Building (6 Houses)')),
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
                        ? 3
                        : width >= 620
                            ? 2
                            : 1;
                    final hPad = width >= 780 ? 24.0 : 16.0;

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
                                'Separate Rental Building · 6 Houses',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Independent from the 3 apartment buildings (30 flats). Houses R-1 to R-6.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  _Pill(label: '${houses.length} Houses'),
                                  _Pill(label: '$occupiedCount Occupied'),
                                  _Pill(label: '$vacantCount Vacant'),
                                  _Pill(
                                    label:
                                        '$enteredCount / $occupiedCount Families Entered',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color:
                                colors.primaryContainer.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isAdmin
                                    ? Icons.admin_panel_settings_rounded
                                    : Icons.lock_outline_rounded,
                                size: 17,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isAdmin
                                      ? 'Administrator mode: enter and manage rented family details or toggle Occupied/Vacant.'
                                      : 'View-only mode: rented family records are managed by Administrators.',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text('All (${houses.length})'),
                              selected: _filter == _RentalFilter.all,
                              onSelected: (_) =>
                                  setState(() => _filter = _RentalFilter.all),
                            ),
                            ChoiceChip(
                              label: Text('Occupied ($occupiedCount)'),
                              selected: _filter == _RentalFilter.occupied,
                              onSelected: (_) => setState(
                                () => _filter = _RentalFilter.occupied,
                              ),
                            ),
                            ChoiceChip(
                              label: Text('Vacant ($vacantCount)'),
                              selected: _filter == _RentalFilter.vacant,
                              onSelected: (_) => setState(
                                () => _filter = _RentalFilter.vacant,
                              ),
                            ),
                            ChoiceChip(
                              label: Text('Pending Details ($pendingCount)'),
                              selected: _filter == _RentalFilter.pendingDetails,
                              onSelected: (_) => setState(
                                () => _filter = _RentalFilter.pendingDetails,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (filtered.isEmpty)
                          EmptyState(
                            icon: Icons.home_work_rounded,
                            title: 'No matching rental houses',
                            message: 'Reset filters to view all 6 houses.',
                            actionLabel: 'Show All 6 Houses',
                            onAction: () =>
                                setState(() => _filter = _RentalFilter.all),
                          )
                        else if (crossAxisCount == 1)
                          ...filtered.map(
                            (house) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _RentalHouseCard(
                                house: house,
                                canManage: isAdmin,
                                showPhone: isAdmin,
                                onEdit: () => _editHouse(house),
                                onCopyPhone: isAdmin && house.phone.isNotEmpty
                                    ? () =>
                                        _copyPhone(house.houseCode, house.phone)
                                    : null,
                              ),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 236,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final house = filtered[index];
                              return _RentalHouseCard(
                                house: house,
                                canManage: isAdmin,
                                showPhone: isAdmin,
                                onEdit: () => _editHouse(house),
                                onCopyPhone: isAdmin && house.phone.isNotEmpty
                                    ? () =>
                                        _copyPhone(house.houseCode, house.phone)
                                    : null,
                              );
                            },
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

class _RentalHouseCard extends StatelessWidget {
  const _RentalHouseCard({
    required this.house,
    required this.canManage,
    required this.showPhone,
    required this.onEdit,
    this.onCopyPhone,
  });

  final RentalHouse house;
  final bool canManage;
  final bool showPhone;
  final VoidCallback onEdit;
  final VoidCallback? onCopyPhone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final occupied = house.isOccupied;
    final accent = occupied ? AppTheme.verifiedGreen : AppTheme.oceanBlue;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: occupied && !house.hasFamilyDetails
              ? AppTheme.pinnedAmber.withValues(alpha: 0.5)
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
                  house.houseCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      house.displayTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Updated ${Formatters.relativeDate(house.updatedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                  house.status.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            occupied
                ? (house.hasFamilyDetails
                    ? house.tenantName
                    : 'Family details pending')
                : 'Vacant rental house',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: occupied && house.hasFamilyDetails
                  ? colors.onSurface
                  : colors.onSurfaceVariant,
            ),
          ),
          if (occupied && house.hasFamilyDetails) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (house.familyCount > 0)
                  '${house.familyCount} member${house.familyCount == 1 ? '' : 's'}',
                if (house.monthlyRent.isNotEmpty) house.monthlyRent,
              ].join('  ·  '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (showPhone && house.phone.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.phone_rounded, size: 14, color: colors.primary),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      house.phone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  if (onCopyPhone != null)
                    IconButton(
                      tooltip: 'Copy phone',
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
            ] else if (!showPhone) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Personal phone private',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ] else ...[
            const SizedBox(height: 4),
            Text(
              occupied
                  ? 'Tap below to enter rented family details.'
                  : 'Available for new tenant family.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          if (canManage)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: onEdit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  occupied && house.hasFamilyDetails
                      ? Icons.edit_rounded
                      : Icons.family_restroom_rounded,
                  size: 16,
                ),
                label: Text(
                  occupied
                      ? (house.hasFamilyDetails
                          ? 'Edit Family'
                          : 'Enter Family')
                      : 'Manage Status',
                ),
              ),
            )
          else
            Text(
              occupied ? 'Occupied · Managed by Admin' : 'Vacant · Managed by Admin',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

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
