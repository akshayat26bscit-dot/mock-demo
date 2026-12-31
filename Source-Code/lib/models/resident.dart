import '../core/app_constants.dart';

class Resident {
  const Resident({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.block,
    required this.doorNumber,
    required this.residencyType,
    required this.role,
    required this.updatedAt,
    this.email = '',
    this.altPhone = '',
    this.occupation = '',
    this.bloodGroup = '',
    this.familyCount = 1,
    this.vehicleNumber = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.notes = '',
    this.isVerified = false,
    this.isActive = true,
    this.isFavorite = false,
  }) : communityLocation = AppConstants.location;

  final String id;
  final String fullName;
  final String phone;
  final String block;
  final String doorNumber;
  final String residencyType;
  final String role;
  final DateTime updatedAt;
  final String communityLocation;
  final String email;
  final String altPhone;
  final String occupation;
  final String bloodGroup;
  final int familyCount;
  final String vehicleNumber;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String notes;
  final bool isVerified;
  final bool isActive;
  final bool isFavorite;

  String get unitLabel => '$block · $doorNumber';

  String get shortBlock {
    final dashIndex = block.indexOf(' - ');
    return dashIndex == -1 ? block : block.substring(0, dashIndex);
  }

  bool get isCommitteeMember => role != 'Resident' && role != 'Security';

  bool matchesQuery(String rawQuery, {bool includePrivateFields = true}) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;

    final tokens = query.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final digitsOnlyQuery = query.replaceAll(RegExp(r'[^0-9]'), '');

    final haystack = <String>[
      fullName,
      communityLocation,
      if (includePrivateFields) phone,
      if (includePrivateFields) altPhone,
      if (includePrivateFields) email,
      block,
      doorNumber,
      residencyType,
      role,
      occupation,
      bloodGroup,
      vehicleNumber,
      if (includePrivateFields) emergencyContactName,
      if (includePrivateFields) emergencyContactPhone,
      if (includePrivateFields) notes,
    ].join(' ').toLowerCase();

    final haystackDigits = includePrivateFields
        ? '$phone $altPhone $emergencyContactPhone'
            .replaceAll(RegExp(r'[^0-9]'), '')
        : '';

    for (final token in tokens) {
      final matchesText = haystack.contains(token);
      final tokenDigits = token.replaceAll(RegExp(r'[^0-9]'), '');
      final matchesDigits = includePrivateFields &&
          tokenDigits.length >= 3 &&
          digitsOnlyQuery.isNotEmpty &&
          haystackDigits.contains(tokenDigits);
      if (!matchesText && !matchesDigits) {
        return false;
      }
    }
    return true;
  }

  Resident copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? block,
    String? doorNumber,
    String? residencyType,
    String? role,
    DateTime? updatedAt,
    String? email,
    String? altPhone,
    String? occupation,
    String? bloodGroup,
    int? familyCount,
    String? vehicleNumber,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? notes,
    bool? isVerified,
    bool? isActive,
    bool? isFavorite,
  }) {
    return Resident(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      block: block ?? this.block,
      doorNumber: doorNumber ?? this.doorNumber,
      residencyType: residencyType ?? this.residencyType,
      role: role ?? this.role,
      updatedAt: updatedAt ?? this.updatedAt,
      email: email ?? this.email,
      altPhone: altPhone ?? this.altPhone,
      occupation: occupation ?? this.occupation,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      familyCount: familyCount ?? this.familyCount,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      notes: notes ?? this.notes,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'phone': phone,
      'block': block,
      'doorNumber': doorNumber,
      'residencyType': residencyType,
      'role': role,
      'communityLocation': AppConstants.location,
      'updatedAt': updatedAt.toIso8601String(),
      'email': email,
      'altPhone': altPhone,
      'occupation': occupation,
      'bloodGroup': bloodGroup,
      'familyCount': familyCount,
      'vehicleNumber': vehicleNumber,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'notes': notes,
      'isVerified': isVerified,
      'isActive': isActive,
      'isFavorite': isFavorite,
    };
  }

  static Resident? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final fullName = (map['fullName'] ?? '').toString().trim();
    final phone = (map['phone'] ?? '').toString().trim();
    final block = (map['block'] ?? '').toString().trim();
    final doorNumber = (map['doorNumber'] ?? '').toString().trim();
    if (fullName.isEmpty || phone.isEmpty || block.isEmpty || doorNumber.isEmpty) {
      return null;
    }

    final parsedDate = DateTime.tryParse((map['updatedAt'] ?? '').toString());
    final rawFamilyCount = map['familyCount'];
    final familyCount = rawFamilyCount is int
        ? rawFamilyCount
        : int.tryParse(rawFamilyCount?.toString() ?? '') ?? 1;

    final rawId = (map['id'] ?? '').toString().trim();
    final id = rawId.isNotEmpty
        ? rawId
        : 'res-${DateTime.now().microsecondsSinceEpoch}';

    return Resident(
      id: id,
      fullName: fullName,
      phone: phone,
      block: block,
      doorNumber: doorNumber,
      residencyType: _nonEmptyOrDefault(map['residencyType'], 'Owner'),
      role: _nonEmptyOrDefault(map['role'], 'Resident'),
      updatedAt: parsedDate ?? DateTime.now(),
      email: (map['email'] ?? '').toString().trim(),
      altPhone: (map['altPhone'] ?? '').toString().trim(),
      occupation: (map['occupation'] ?? '').toString().trim(),
      bloodGroup: (map['bloodGroup'] ?? '').toString().trim(),
      familyCount: familyCount < 1 ? 1 : familyCount,
      vehicleNumber: (map['vehicleNumber'] ?? '').toString().trim(),
      emergencyContactName: (map['emergencyContactName'] ?? '').toString().trim(),
      emergencyContactPhone:
          (map['emergencyContactPhone'] ?? '').toString().trim(),
      notes: (map['notes'] ?? '').toString().trim(),
      isVerified: map['isVerified'] == true,
      isActive: map['isActive'] != false,
      isFavorite: map['isFavorite'] == true,
    );
  }

  static String _nonEmptyOrDefault(Object? value, String fallback) {
    final text = (value ?? '').toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
