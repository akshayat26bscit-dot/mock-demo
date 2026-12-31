import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/community_directory_entry.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('official directory contains 19 apartment owners and 3 rented families without fabricated details', () async {
    final controller = CommunityController();
    await controller.initialize();

    final entries = controller.officialDirectoryEntries;
    expect(entries.length, 22);
    expect(controller.officialOwnerEntriesCount, 19);
    expect(controller.officialRentalEntriesCount, 3);
    expect(controller.enteredOfficialEntriesCount, 0);

    final owners = entries.where((e) => e.isOwner).toList();
    final rentals = entries.where((e) => e.isRentedFamily).toList();
    expect(owners.length, 19);
    expect(rentals.length, 3);

    expect(owners.where((e) => e.buildingCode == 'A').length, 7);
    expect(owners.where((e) => e.buildingCode == 'B').length, 8);
    expect(owners.where((e) => e.buildingCode == 'C').length, 4);
    expect(rentals.map((e) => e.unitNumber).toList(), ['R-1', 'R-2', 'R-3']);

    // Verify no fabricated personal names, phones, or emails exist by default.
    for (final entry in entries) {
      expect(entry.hasActualDetails, isFalse);
      expect(entry.actualName, isEmpty);
      expect(entry.phone, isEmpty);
      expect(entry.email, isEmpty);
      expect(entry.communityLocation, AppConstants.location);
    }
  });

  test('updates live when admin enters actual owner/rental details and protects private search fields by role', () async {
    final controller = CommunityController();
    await controller.initialize();

    final a101 = controller.ownershipForUnit('A-101')!;
    await controller.saveFlatOwnership(
      a101.copyWith(
        ownerName: 'Actual Owner A101',
        ownerPhone: '90000 55111',
        ownerEmail: 'actual.a101@example.org',
        deedReference: 'DEED-SECRET-77',
      ),
    );

    final r1 = controller.rentalHouseByCode('R-1')!;
    await controller.saveRentalHouse(
      r1.copyWith(
        tenantName: 'Actual Tenant Family R1',
        phone: '90000 55222',
        familyCount: 4,
        monthlyRent: 'Rs. 9,000',
      ),
    );

    expect(controller.enteredOfficialEntriesCount, 2);
    final entries = controller.officialDirectoryEntries;
    final ownerEntry = entries.firstWhere((e) => e.unitNumber == 'A-101');
    final rentalEntry = entries.firstWhere((e) => e.unitNumber == 'R-1');

    expect(ownerEntry.kind, DirectoryEntryKind.apartmentOwner);
    expect(ownerEntry.buildingNumber, 'Building 1');
    expect(ownerEntry.unitLabel, 'Flat A-101');
    expect(rentalEntry.kind, DirectoryEntryKind.rentedFamily);
    expect(rentalEntry.unitLabel, 'House R-1');

    // Resident cannot search by hidden phone, email, or deed reference.
    expect(
      ownerEntry.matchesQuery('A-101', viewerRole: UserRole.resident),
      isTrue,
    );
    expect(
      ownerEntry.matchesQuery('90000 55111', viewerRole: UserRole.resident),
      isFalse,
    );
    expect(
      ownerEntry.matchesQuery('DEED-SECRET-77', viewerRole: UserRole.resident),
      isFalse,
    );

    // Coordinator can search by phone, still not deed reference or email.
    expect(
      ownerEntry.matchesQuery('90000 55111', viewerRole: UserRole.coordinator),
      isTrue,
    );
    expect(
      ownerEntry.matchesQuery('DEED-SECRET-77', viewerRole: UserRole.coordinator),
      isFalse,
    );

    // Admin can search all permitted fields.
    expect(
      ownerEntry.matchesQuery('DEED-SECRET-77', viewerRole: UserRole.admin),
      isTrue,
    );
  });
}
