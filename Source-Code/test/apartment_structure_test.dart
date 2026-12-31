import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/apartment_structure.dart';
import 'package:rainwater_calculator/models/flat_ownership.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('defines exactly 3 apartment buildings with 10 flats each (30 total)', () {
    expect(ApartmentStructure.totalBuildings, 3);
    expect(ApartmentStructure.flatsPerBuilding, 10);
    expect(ApartmentStructure.totalFlats, 30);
    expect(ApartmentStructure.buildings.length, 3);
    expect(AppConstants.blocks.length, 3);

    final allCodes = <String>{};
    for (final building in ApartmentStructure.buildings) {
      expect(building.flatNumbers.length, 10);
      for (final flat in building.flatNumbers) {
        allCodes.add(building.fullUnitCode(flat));
      }
    }
    expect(allCodes.length, 30);
    expect(allCodes.contains('A-101'), isTrue);
    expect(allCodes.contains('A-110'), isTrue);
    expect(allCodes.contains('B-101'), isTrue);
    expect(allCodes.contains('B-110'), isTrue);
    expect(allCodes.contains('C-101'), isTrue);
    expect(allCodes.contains('C-110'), isTrue);
  });

  test('maps seeded residents to occupied vs vacant flats accurately', () {
    final residents = SeedData.initialResidents();
    final units = ApartmentStructure.buildAllUnits(residents);
    expect(units.length, 30);

    final occupied = units.where((u) => u.isOccupied).toList();
    final vacant = units.where((u) => !u.isOccupied).toList();
    expect(occupied.length, 12);
    expect(vacant.length, 18);

    final buildingA = ApartmentStructure.unitsForBuilding('A', residents);
    final buildingB = ApartmentStructure.unitsForBuilding('B', residents);
    final buildingC = ApartmentStructure.unitsForBuilding('C', residents);
    expect(buildingA.length, 10);
    expect(buildingB.length, 10);
    expect(buildingC.length, 10);
    expect(buildingA.where((u) => u.isOccupied).length, 4);
    expect(buildingB.where((u) => u.isOccupied).length, 4);
    expect(buildingC.where((u) => u.isOccupied).length, 4);
  });

  test('assigns floors cleanly across 10 flats per building', () {
    expect(ApartmentStructure.floorForFlat('101'), 1);
    expect(ApartmentStructure.floorForFlat('105'), 1);
    expect(ApartmentStructure.floorForFlat('106'), 2);
    expect(ApartmentStructure.floorForFlat('110'), 2);
  });

  test('configures Building 1 with 7 sold and 3 unsold flats and persists owner updates', () async {
    final controller = CommunityController();
    await controller.initialize();

    expect(controller.isBuildingOwnershipConfigured('A'), isTrue);
    expect(controller.isBuildingOwnershipConfigured('B'), isTrue);
    expect(controller.isBuildingOwnershipConfigured('C'), isTrue);
    expect(controller.soldCountForBuilding('A'), 7);
    expect(controller.unsoldCountForBuilding('A'), 3);
    expect(controller.soldCountForBuilding('B'), 8);
    expect(controller.unsoldCountForBuilding('B'), 2);
    expect(controller.soldCountForBuilding('C'), 4);
    expect(controller.unsoldCountForBuilding('C'), 6);
    expect(controller.enteredOwnersCountForBuilding('A'), 0);
    expect(controller.enteredOwnersCountForBuilding('B'), 0);
    expect(controller.enteredOwnersCountForBuilding('C'), 0);

    final a101 = controller.ownershipForUnit('A-101');
    expect(a101, isNotNull);
    expect(a101!.isSold, isTrue);
    expect(a101.communityLocation, AppConstants.location);

    await controller.saveFlatOwnership(
      a101.copyWith(
        ownerName: 'R. Muthukumar',
        ownerPhone: '90000 11223',
        deedReference: 'DEED-A101-2026',
      ),
    );
    expect(controller.enteredOwnersCountForBuilding('A'), 1);

    final a108 = controller.ownershipForUnit('A-108')!;
    expect(a108.isUnsold, isTrue);
    await controller.saveFlatOwnership(
      a108.copyWith(
        status: FlatSaleStatus.sold,
        ownerName: 'S. Revathi',
      ),
    );

    final reloaded = CommunityController();
    await reloaded.initialize();
    expect(reloaded.soldCountForBuilding('A'), 8);
    expect(reloaded.unsoldCountForBuilding('A'), 2);
    expect(reloaded.ownershipForUnit('A-101')?.ownerName, 'R. Muthukumar');
    expect(reloaded.ownershipForUnit('A-108')?.ownerName, 'S. Revathi');

    // Only Admin can manage flat ownership records.
    expect(const RolePermissions(UserRole.admin).canManageFlatOwnership, isTrue);
    expect(
      const RolePermissions(UserRole.coordinator).canManageFlatOwnership,
      isFalse,
    );
    expect(
      const RolePermissions(UserRole.resident).canManageFlatOwnership,
      isFalse,
    );

    // JSON backup preserves ownership and keeps location locked.
    final exported = reloaded.exportBackupJson();
    final imported = await reloaded.importBackupJson(
      exported,
      replaceExisting: true,
    );
    expect(imported.flatOwnership.length, 30);
    expect(reloaded.ownershipForUnit('A-101')?.ownerName, 'R. Muthukumar');
  });

  test('upgrades legacy unconfigured Buildings 2 and 3 without overwriting Building 1', () async {
    final now = DateTime.now();
    final legacy = SeedData.initialFlatOwnership().map((record) {
      if (record.unitCode == 'A-101') {
        return record.copyWith(ownerName: 'Existing Owner A101');
      }
      if (record.buildingCode == 'B' || record.buildingCode == 'C') {
        return FlatOwnershipRecord(
          unitCode: record.unitCode,
          buildingCode: record.buildingCode,
          flatNumber: record.flatNumber,
          status: FlatSaleStatus.notConfigured,
          updatedAt: now,
        );
      }
      return record;
    }).toList();

    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.storageOwnershipSeededKey: true,
      AppConstants.storageFlatOwnershipKey:
          jsonEncode(legacy.map((r) => r.toJson()).toList()),
    });

    final controller = CommunityController();
    await controller.initialize();
    expect(controller.ownershipForUnit('A-101')?.ownerName, 'Existing Owner A101');
    expect(controller.soldCountForBuilding('B'), 8);
    expect(controller.unsoldCountForBuilding('B'), 2);
    expect(controller.soldCountForBuilding('C'), 4);
    expect(controller.unsoldCountForBuilding('C'), 6);
    expect(controller.ownershipForUnit('B-101')?.isSold, isTrue);
    expect(controller.ownershipForUnit('B-109')?.isUnsold, isTrue);
    expect(controller.ownershipForUnit('C-101')?.isSold, isTrue);
    expect(controller.ownershipForUnit('C-105')?.isUnsold, isTrue);

    await controller.saveFlatOwnership(
      controller.ownershipForUnit('B-101')!.copyWith(
        ownerName: 'K. Natarajan',
        ownerPhone: '90000 12345',
      ),
    );
    await controller.saveFlatOwnership(
      controller.ownershipForUnit('C-101')!.copyWith(
        ownerName: 'P. Lakshmi',
        ownerPhone: '90000 12346',
      ),
    );
    expect(controller.enteredOwnersCountForBuilding('B'), 1);
    expect(controller.enteredOwnersCountForBuilding('C'), 1);
  });
}
