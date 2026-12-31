import '../core/app_constants.dart';
import '../utils/validators.dart';

class CommunityContact {
  const CommunityContact({
    required this.id,
    required this.name,
    required this.category,
    required this.roleOrService,
    required this.phone,
    this.alternatePhone = '',
    this.availability = 'Daily, 9 AM - 6 PM',
    this.locationNote = '',
    this.profileBio = '',
    this.serviceArea = 'Buildings 1-3 & Rental Building',
    this.isEmergency = false,
    this.isFictional = false,
    this.isVerified = false,
  }) : communityLocation = AppConstants.location;

  final String id;
  final String name;
  final String category;
  final String roleOrService;
  final String phone;
  final String alternatePhone;
  final String availability;
  final String locationNote;
  final String profileBio;
  final String serviceArea;
  final bool isEmergency;
  final bool isFictional;
  final bool isVerified;
  final String communityLocation;

  bool get hasPhone => phone.trim().isNotEmpty;

  String get _phoneDigits => phone.replaceAll(RegExp(r'[^0-9]'), '');

  bool get isInactivePlaceholder =>
      Validators.isPlaceholderDigits(_phoneDigits);

  bool get isRealPhoneNumber {
    final digits = _phoneDigits;
    return !Validators.isPlaceholderDigits(digits) &&
        digits.length >= 10 &&
        digits.length <= 13;
  }

  bool get hasVerifiedPhone => isVerified && hasPhone && isRealPhoneNumber;

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    final haystack = <String>[
      name,
      category,
      roleOrService,
      phone,
      alternatePhone,
      availability,
      locationNote,
      profileBio,
      serviceArea,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }

  CommunityContact copyWith({
    String? id,
    String? name,
    String? category,
    String? roleOrService,
    String? phone,
    String? alternatePhone,
    String? availability,
    String? locationNote,
    String? profileBio,
    String? serviceArea,
    bool? isEmergency,
    bool? isFictional,
    bool? isVerified,
  }) {
    return CommunityContact(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      roleOrService: roleOrService ?? this.roleOrService,
      phone: phone ?? this.phone,
      alternatePhone: alternatePhone ?? this.alternatePhone,
      availability: availability ?? this.availability,
      locationNote: locationNote ?? this.locationNote,
      profileBio: profileBio ?? this.profileBio,
      serviceArea: serviceArea ?? this.serviceArea,
      isEmergency: isEmergency ?? this.isEmergency,
      isFictional: isFictional ?? this.isFictional,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'category': category,
      'roleOrService': roleOrService,
      'phone': phone,
      'alternatePhone': alternatePhone,
      'availability': availability,
      'locationNote': locationNote,
      'profileBio': profileBio,
      'serviceArea': serviceArea,
      'isEmergency': isEmergency,
      'isFictional': isFictional,
      'isVerified': isVerified,
      'communityLocation': AppConstants.location,
    };
  }

  static CommunityContact? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final name = (map['name'] ?? '').toString().trim();
    final phone = (map['phone'] ?? '').toString().trim();
    if (name.isEmpty) return null;

    final rawId = (map['id'] ?? '').toString().trim();
    final category =
        (map['category'] ?? 'General Maintenance').toString().trim();
    final roleOrService = (map['roleOrService'] ?? 'Community Service')
        .toString()
        .trim();

    return CommunityContact(
      id: rawId.isNotEmpty
          ? rawId
          : 'cnt-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      category: category.isEmpty ? 'General Maintenance' : category,
      roleOrService:
          roleOrService.isEmpty ? 'Community Service' : roleOrService,
      phone: phone,
      alternatePhone: (map['alternatePhone'] ?? '').toString().trim(),
      availability: (map['availability'] ?? '').toString().trim(),
      locationNote: (map['locationNote'] ?? '').toString().trim(),
      profileBio: (map['profileBio'] ?? '').toString().trim(),
      serviceArea: (map['serviceArea'] ?? 'Buildings 1-3 & Rental Building')
          .toString()
          .trim(),
      isEmergency: map['isEmergency'] == true || category == 'Security',
      isFictional: map['isFictional'] == true,
      isVerified: map['isVerified'] == true,
    );
  }
}
