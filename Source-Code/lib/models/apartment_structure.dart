import 'resident.dart';

class ApartmentBuilding {
  const ApartmentBuilding({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.flatNumbers,
  });

  final String code;
  final String title;
  final String subtitle;
  final List<String> flatNumbers;

  String get displayName => '$title - $subtitle';

  String fullUnitCode(String flatNumber) => '$code-$flatNumber';
}

class ApartmentUnit {
  const ApartmentUnit({
    required this.building,
    required this.flatNumber,
    required this.floorNumber,
    this.resident,
  });

  final ApartmentBuilding building;
  final String flatNumber;
  final int floorNumber;
  final Resident? resident;

  String get unitCode => building.fullUnitCode(flatNumber);

  bool get isOccupied => resident != null;

  String get floorLabel => 'Floor $floorNumber';
}

abstract final class ApartmentStructure {
  static const int totalBuildings = 3;
  static const int flatsPerBuilding = 10;
  static const int totalFlats = totalBuildings * flatsPerBuilding;

  static const List<String> standardFlatNumbers = <String>[
    '101',
    '102',
    '103',
    '104',
    '105',
    '106',
    '107',
    '108',
    '109',
    '110',
  ];

  static const List<ApartmentBuilding> buildings = <ApartmentBuilding>[
    ApartmentBuilding(
      code: 'A',
      title: 'Building A',
      subtitle: 'Hill View',
      flatNumbers: standardFlatNumbers,
    ),
    ApartmentBuilding(
      code: 'B',
      title: 'Building B',
      subtitle: 'Coconut Grove',
      flatNumbers: standardFlatNumbers,
    ),
    ApartmentBuilding(
      code: 'C',
      title: 'Building C',
      subtitle: 'Temple View',
      flatNumbers: standardFlatNumbers,
    ),
  ];

  static List<String> get buildingNames =>
      buildings.map((b) => b.displayName).toList(growable: false);

  static int floorForFlat(String flatNumber) {
    final parsed = int.tryParse(flatNumber.replaceAll(RegExp(r'[^0-9]'), '')) ?? 101;
    final index = parsed - 101;
    if (index < 0) return 1;
    return (index ~/ 5) + 1;
  }

  static List<ApartmentUnit> buildAllUnits(List<Resident> residents) {
    final residentByKey = <String, Resident>{};
    for (final resident in residents) {
      final key = '${resident.block.trim().toLowerCase()}|'
          '${resident.doorNumber.trim().toUpperCase()}';
      residentByKey.putIfAbsent(key, () => resident);
    }

    final units = <ApartmentUnit>[];
    for (final building in buildings) {
      final bKey = building.displayName.toLowerCase();
      for (final flat in building.flatNumbers) {
        final unitCode = building.fullUnitCode(flat).toUpperCase();
        final matched = residentByKey['$bKey|$unitCode'] ??
            residentByKey['$bKey|$flat'];
        units.add(
          ApartmentUnit(
            building: building,
            flatNumber: flat,
            floorNumber: floorForFlat(flat),
            resident: matched,
          ),
        );
      }
    }
    return units;
  }

  static List<ApartmentUnit> unitsForBuilding(
    String buildingCode,
    List<Resident> residents,
  ) {
    final target = buildingCode.trim().toUpperCase();
    return buildAllUnits(residents)
        .where((u) => u.building.code.toUpperCase() == target)
        .toList(growable: false);
  }
}
