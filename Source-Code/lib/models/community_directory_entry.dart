import '../core/app_constants.dart';
import 'apartment_structure.dart';
import 'flat_ownership.dart';
import 'rental_house.dart';
import 'user_account.dart';

enum DirectoryEntryKind {
  apartmentOwner('Apartment Owner'),
  rentedFamily('Rented Family');

  const DirectoryEntryKind(this.label);

  final String label;
}

class CommunityDirectoryEntry {
  const CommunityDirectoryEntry({
    required this.id,
    required this.kind,
    required this.buildingNumber,
    required this.buildingName,
    required this.buildingCode,
    required this.unitNumber,
    required this.shortNumber,
    required this.updatedAt,
    this.actualName = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.purchaseDate = '',
    this.deedReference = '',
    this.familyCount = 0,
    this.leaseStartDate = '',
    this.monthlyRent = '',
    this.securityDeposit = '',
    this.emergencyContact = '',
    this.notes = '',
    this.sourceOwnership,
    this.sourceRental,
  }) : communityLocation = AppConstants.location;

  final String id;
  final DirectoryEntryKind kind;
  final String buildingNumber;
  final String buildingName;
  final String buildingCode;
  final String unitNumber;
  final String shortNumber;
  final DateTime updatedAt;
  final String actualName;
  final String phone;
  final String email;
  final String address;
  final String purchaseDate;
  final String deedReference;
  final int familyCount;
  final String leaseStartDate;
  final String monthlyRent;
  final String securityDeposit;
  final String emergencyContact;
  final String notes;
  final String communityLocation;
  final FlatOwnershipRecord? sourceOwnership;
  final RentalHouse? sourceRental;

  bool get isOwner => kind == DirectoryEntryKind.apartmentOwner;
  bool get isRentedFamily => kind == DirectoryEntryKind.rentedFamily;
  bool get hasActualDetails => actualName.trim().isNotEmpty;

  String get unitLabel => isOwner ? 'Flat $unitNumber' : 'House $unitNumber';

  String get displayName => hasActualDetails
      ? actualName.trim()
      : (isOwner ? 'Pending owner details' : 'Pending family details');

  /// Search only fields the viewer's role is permitted to see so private
  /// contact/financial/legal details cannot be discovered through search.
  bool matchesQuery(String rawQuery, {required UserRole viewerRole}) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;

    final visibleFields = <String>[
      buildingNumber,
      buildingName,
      unitNumber,
      shortNumber,
      unitLabel,
      kind.label,
      communityLocation,
      if (hasActualDetails) actualName,
    ];

    if (viewerRole == UserRole.coordinator || viewerRole == UserRole.admin) {
      if (phone.isNotEmpty) visibleFields.add(phone);
      if (familyCount > 0) visibleFields.add('$familyCount');
    }

    if (viewerRole == UserRole.admin) {
      if (email.isNotEmpty) visibleFields.add(email);
      if (address.isNotEmpty) visibleFields.add(address);
      if (purchaseDate.isNotEmpty) visibleFields.add(purchaseDate);
      if (deedReference.isNotEmpty) visibleFields.add(deedReference);
      if (leaseStartDate.isNotEmpty) visibleFields.add(leaseStartDate);
      if (monthlyRent.isNotEmpty) visibleFields.add(monthlyRent);
      if (securityDeposit.isNotEmpty) visibleFields.add(securityDeposit);
      if (emergencyContact.isNotEmpty) visibleFields.add(emergencyContact);
      if (notes.isNotEmpty) visibleFields.add(notes);
    }

    final haystack = visibleFields.join(' ').toLowerCase();
    final tokens = query.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    for (final token in tokens) {
      if (!haystack.contains(token)) return false;
    }
    return true;
  }

  static List<CommunityDirectoryEntry> buildOfficialDirectory({
    required List<FlatOwnershipRecord> ownershipRecords,
    required List<RentalHouse> rentalHouses,
  }) {
    final entries = <CommunityDirectoryEntry>[];

    for (var bIdx = 0; bIdx < ApartmentStructure.buildings.length; bIdx++) {
      final building = ApartmentStructure.buildings[bIdx];
      final buildingNum = 'Building ${bIdx + 1}';

      final soldForBuilding = ownershipRecords
          .where(
            (r) =>
                r.buildingCode.toUpperCase() == building.code.toUpperCase() &&
                r.isSold,
          )
          .toList()
        ..sort((a, b) => a.flatNumber.compareTo(b.flatNumber));

      for (final record in soldForBuilding) {
        entries.add(
          CommunityDirectoryEntry(
            id: 'dir-${record.unitCode}',
            kind: DirectoryEntryKind.apartmentOwner,
            buildingNumber: buildingNum,
            buildingName: building.displayName,
            buildingCode: building.code,
            unitNumber: record.unitCode,
            shortNumber: record.flatNumber,
            updatedAt: record.updatedAt,
            actualName: record.ownerName,
            phone: record.ownerPhone,
            email: record.ownerEmail,
            address: record.ownerAddress,
            purchaseDate: record.purchaseDate,
            deedReference: record.deedReference,
            notes: record.notes,
            sourceOwnership: record,
          ),
        );
      }
    }

    final occupiedRentals = rentalHouses.where((h) => h.isOccupied).toList()
      ..sort((a, b) => a.houseNumber.compareTo(b.houseNumber));

    for (final house in occupiedRentals) {
      entries.add(
        CommunityDirectoryEntry(
          id: 'dir-${house.houseCode}',
          kind: DirectoryEntryKind.rentedFamily,
          buildingNumber: RentalHouse.buildingName,
          buildingName: 'Rental Building (R-1 to R-6)',
          buildingCode: 'R',
          unitNumber: house.houseCode,
          shortNumber: '${house.houseNumber}',
          updatedAt: house.updatedAt,
          actualName: house.tenantName,
          phone: house.phone,
          email: house.email,
          familyCount: house.familyCount,
          leaseStartDate: house.leaseStartDate,
          monthlyRent: house.monthlyRent,
          securityDeposit: house.securityDeposit,
          emergencyContact: house.emergencyContact,
          notes: house.notes,
          sourceRental: house,
        ),
      );
    }

    return entries;
  }
}
