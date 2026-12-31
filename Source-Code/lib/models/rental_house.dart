import '../core/app_constants.dart';

enum RentalHouseStatus {
  occupied('Occupied'),
  vacant('Vacant');

  const RentalHouseStatus(this.label);

  final String label;

  static RentalHouseStatus fromKey(String? raw) {
    return raw == 'occupied'
        ? RentalHouseStatus.occupied
        : RentalHouseStatus.vacant;
  }
}

class RentalHouse {
  const RentalHouse({
    required this.houseCode,
    required this.houseNumber,
    required this.status,
    required this.updatedAt,
    this.tenantName = '',
    this.phone = '',
    this.email = '',
    this.familyCount = 0,
    this.leaseStartDate = '',
    this.monthlyRent = '',
    this.securityDeposit = '',
    this.emergencyContact = '',
    this.notes = '',
  }) : communityLocation = AppConstants.location;

  static const String buildingName = 'Rental Building';
  static const int totalHouses = 6;

  final String houseCode;
  final int houseNumber;
  final RentalHouseStatus status;
  final DateTime updatedAt;
  final String tenantName;
  final String phone;
  final String email;
  final int familyCount;
  final String leaseStartDate;
  final String monthlyRent;
  final String securityDeposit;
  final String emergencyContact;
  final String notes;
  final String communityLocation;

  bool get isOccupied => status == RentalHouseStatus.occupied;
  bool get isVacant => status == RentalHouseStatus.vacant;
  bool get hasFamilyDetails => tenantName.trim().isNotEmpty;

  String get displayTitle => 'House $houseNumber';

  RentalHouse copyWith({
    RentalHouseStatus? status,
    DateTime? updatedAt,
    String? tenantName,
    String? phone,
    String? email,
    int? familyCount,
    String? leaseStartDate,
    String? monthlyRent,
    String? securityDeposit,
    String? emergencyContact,
    String? notes,
  }) {
    return RentalHouse(
      houseCode: houseCode,
      houseNumber: houseNumber,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      tenantName: tenantName ?? this.tenantName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      familyCount: familyCount ?? this.familyCount,
      leaseStartDate: leaseStartDate ?? this.leaseStartDate,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'houseCode': houseCode,
      'houseNumber': houseNumber,
      'status': status.name,
      'updatedAt': updatedAt.toIso8601String(),
      'tenantName': tenantName,
      'phone': phone,
      'email': email,
      'familyCount': familyCount,
      'leaseStartDate': leaseStartDate,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'emergencyContact': emergencyContact,
      'notes': notes,
      'communityLocation': AppConstants.location,
    };
  }

  static RentalHouse? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final code = (map['houseCode'] ?? '').toString().trim().toUpperCase();
    final rawNumber = map['houseNumber'];
    final houseNumber = rawNumber is int
        ? rawNumber
        : int.tryParse(rawNumber?.toString() ?? '') ?? 0;
    if (code.isEmpty || houseNumber < 1) return null;

    final rawFam = map['familyCount'];
    final familyCount = rawFam is int
        ? rawFam
        : int.tryParse(rawFam?.toString() ?? '') ?? 0;

    return RentalHouse(
      houseCode: code,
      houseNumber: houseNumber,
      status: RentalHouseStatus.fromKey(map['status']?.toString()),
      updatedAt: DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
      tenantName: (map['tenantName'] ?? '').toString().trim(),
      phone: (map['phone'] ?? '').toString().trim(),
      email: (map['email'] ?? '').toString().trim(),
      familyCount: familyCount < 0 ? 0 : familyCount,
      leaseStartDate: (map['leaseStartDate'] ?? '').toString().trim(),
      monthlyRent: (map['monthlyRent'] ?? '').toString().trim(),
      securityDeposit: (map['securityDeposit'] ?? '').toString().trim(),
      emergencyContact: (map['emergencyContact'] ?? '').toString().trim(),
      notes: (map['notes'] ?? '').toString().trim(),
    );
  }
}
