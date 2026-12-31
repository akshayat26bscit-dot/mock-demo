import '../core/app_constants.dart';

enum FlatSaleStatus {
  sold('Sold'),
  unsold('Unsold'),
  notConfigured('Pending setup');

  const FlatSaleStatus(this.label);

  final String label;

  static FlatSaleStatus fromKey(String? raw) {
    switch (raw) {
      case 'sold':
        return FlatSaleStatus.sold;
      case 'unsold':
        return FlatSaleStatus.unsold;
      default:
        return FlatSaleStatus.notConfigured;
    }
  }
}

class FlatOwnershipRecord {
  const FlatOwnershipRecord({
    required this.unitCode,
    required this.buildingCode,
    required this.flatNumber,
    required this.status,
    required this.updatedAt,
    this.ownerName = '',
    this.ownerPhone = '',
    this.ownerEmail = '',
    this.ownerAddress = '',
    this.purchaseDate = '',
    this.deedReference = '',
    this.notes = '',
  }) : communityLocation = AppConstants.location;

  final String unitCode;
  final String buildingCode;
  final String flatNumber;
  final FlatSaleStatus status;
  final DateTime updatedAt;
  final String ownerName;
  final String ownerPhone;
  final String ownerEmail;
  final String ownerAddress;
  final String purchaseDate;
  final String deedReference;
  final String notes;
  final String communityLocation;

  bool get isSold => status == FlatSaleStatus.sold;
  bool get isUnsold => status == FlatSaleStatus.unsold;
  bool get isConfigured => status != FlatSaleStatus.notConfigured;
  bool get hasOwnerDetails => ownerName.trim().isNotEmpty;

  FlatOwnershipRecord copyWith({
    FlatSaleStatus? status,
    DateTime? updatedAt,
    String? ownerName,
    String? ownerPhone,
    String? ownerEmail,
    String? ownerAddress,
    String? purchaseDate,
    String? deedReference,
    String? notes,
  }) {
    return FlatOwnershipRecord(
      unitCode: unitCode,
      buildingCode: buildingCode,
      flatNumber: flatNumber,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      ownerAddress: ownerAddress ?? this.ownerAddress,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      deedReference: deedReference ?? this.deedReference,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'unitCode': unitCode,
      'buildingCode': buildingCode,
      'flatNumber': flatNumber,
      'status': status.name,
      'updatedAt': updatedAt.toIso8601String(),
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'ownerEmail': ownerEmail,
      'ownerAddress': ownerAddress,
      'purchaseDate': purchaseDate,
      'deedReference': deedReference,
      'notes': notes,
      'communityLocation': AppConstants.location,
    };
  }

  static FlatOwnershipRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final unitCode = (map['unitCode'] ?? '').toString().trim().toUpperCase();
    final buildingCode =
        (map['buildingCode'] ?? '').toString().trim().toUpperCase();
    final flatNumber = (map['flatNumber'] ?? '').toString().trim();
    if (unitCode.isEmpty || buildingCode.isEmpty || flatNumber.isEmpty) {
      return null;
    }

    return FlatOwnershipRecord(
      unitCode: unitCode,
      buildingCode: buildingCode,
      flatNumber: flatNumber,
      status: FlatSaleStatus.fromKey(map['status']?.toString()),
      updatedAt: DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
      ownerName: (map['ownerName'] ?? '').toString().trim(),
      ownerPhone: (map['ownerPhone'] ?? '').toString().trim(),
      ownerEmail: (map['ownerEmail'] ?? '').toString().trim(),
      ownerAddress: (map['ownerAddress'] ?? '').toString().trim(),
      purchaseDate: (map['purchaseDate'] ?? '').toString().trim(),
      deedReference: (map['deedReference'] ?? '').toString().trim(),
      notes: (map['notes'] ?? '').toString().trim(),
    );
  }
}
