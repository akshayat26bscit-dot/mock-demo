import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/apartment_structure.dart';
import 'package:rainwater_calculator/services/seed_data.dart';

void main() {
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
}
