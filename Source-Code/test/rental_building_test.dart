import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/apartment_structure.dart';
import 'package:rainwater_calculator/models/rental_house.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('separate rental building has 6 houses: 3 occupied and 3 vacant', () {
    // Apartment buildings remain untouched at 3 buildings / 30 flats.
    expect(ApartmentStructure.totalBuildings, 3);
    expect(ApartmentStructure.totalFlats, 30);

    final houses = SeedData.initialRentalHouses();
    expect(houses.length, 6);
    expect(houses.map((h) => h.houseCode).toList(), [
      'R-1',
      'R-2',
      'R-3',
      'R-4',
      'R-5',
      'R-6',
    ]);
    expect(houses.where((h) => h.isOccupied).length, 3);
    expect(houses.where((h) => h.isVacant).length, 3);
    expect(
      houses.every((h) => h.communityLocation == AppConstants.location),
      isTrue,
    );
  });

  test('only administrators can manage rental building family records', () {
    expect(const RolePermissions(UserRole.admin).canManageRentals, isTrue);
    expect(const RolePermissions(UserRole.coordinator).canManageRentals, isFalse);
    expect(const RolePermissions(UserRole.resident).canManageRentals, isFalse);
  });

  test('persists rented family updates and JSON backups', () async {
    final controller = CommunityController();
    await controller.initialize();
    expect(controller.occupiedRentalCount, 3);
    expect(controller.vacantRentalCount, 3);
    expect(controller.enteredRentalFamiliesCount, 0);

    final r1 = controller.rentalHouseByCode('R-1')!;
    await controller.saveRentalHouse(
      r1.copyWith(
        tenantName: 'S. Karthikeyan Family',
        phone: '90000 33111',
        familyCount: 4,
        monthlyRent: 'Rs. 8,500',
      ),
    );
    expect(controller.enteredRentalFamiliesCount, 1);

    final r4 = controller.rentalHouseByCode('R-4')!;
    expect(r4.isVacant, isTrue);
    await controller.saveRentalHouse(
      r4.copyWith(
        status: RentalHouseStatus.occupied,
        tenantName: 'M. Selvam Family',
        familyCount: 3,
      ),
    );

    final reloaded = CommunityController();
    await reloaded.initialize();
    expect(reloaded.occupiedRentalCount, 4);
    expect(reloaded.vacantRentalCount, 2);
    expect(
      reloaded.rentalHouseByCode('R-1')?.tenantName,
      'S. Karthikeyan Family',
    );

    final exported = reloaded.exportBackupJson();
    final imported = await reloaded.importBackupJson(
      exported,
      replaceExisting: true,
    );
    expect(imported.rentalHouses.length, 6);
    expect(
      reloaded.rentalHouseByCode('R-1')?.tenantName,
      'S. Karthikeyan Family',
    );
  });
}
