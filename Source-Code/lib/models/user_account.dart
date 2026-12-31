import '../core/app_constants.dart';
import 'resident.dart';

enum UserRole {
  resident('Resident', 'Directory member with view & own-profile access'),
  coordinator(
    'Owner / Coordinator',
    'Can add and update directory entries & contacts',
  ),
  admin(
    'Administrator',
    'Full access including deletions, backups & role management',
  );

  const UserRole(this.label, this.description);

  final String label;
  final String description;

  static UserRole fromKey(String? raw) {
    switch (raw) {
      case 'admin':
        return UserRole.admin;
      case 'coordinator':
        return UserRole.coordinator;
      default:
        return UserRole.resident;
    }
  }
}

class RolePermissions {
  const RolePermissions(this.role);

  final UserRole role;

  bool get canAddResident => role == UserRole.admin;

  bool get canEditAnyResident => role == UserRole.admin;

  bool get canVerifyOrToggleStatus => role == UserRole.admin;

  bool get canDeleteResident => role == UserRole.admin;

  bool get canAddOrEditContact => role == UserRole.admin;

  bool get canDeleteContact => role == UserRole.admin;

  bool get canExportBackup =>
      role == UserRole.coordinator || role == UserRole.admin;

  bool get canImportBackup => role == UserRole.admin;

  bool get canResetSampleData => role == UserRole.admin;

  bool get canManageUsers => role == UserRole.admin;

  bool get canManageFlatOwnership => role == UserRole.admin;

  bool get canManageRentals => role == UserRole.admin;

  bool get canAccessAdminManagement => role == UserRole.admin;

  bool get canReviewComplaintsAndAssignProvider =>
      role == UserRole.coordinator || role == UserRole.admin;

  bool get canReceiveComplaintNotifications =>
      role == UserRole.coordinator || role == UserRole.admin;

  bool get canPublishAnnouncements => role == UserRole.admin;

  bool canEditResident(UserAccount user, Resident resident) {
    if (canEditAnyResident) return true;
    if (user.linkedResidentId.isNotEmpty &&
        user.linkedResidentId == resident.id) {
      return true;
    }
    final userEmail = user.email.trim().toLowerCase();
    final resEmail = resident.email.trim().toLowerCase();
    if (userEmail.isNotEmpty && resEmail.isNotEmpty && userEmail == resEmail) {
      return true;
    }
    final userDigits = user.phone.replaceAll(RegExp(r'[^0-9]'), '');
    final resDigits = resident.phone.replaceAll(RegExp(r'[^0-9]'), '');
    return userDigits.length >= 10 && userDigits == resDigits;
  }
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.block,
    required this.doorNumber,
    required this.role,
    required this.passwordSalt,
    required this.passwordHash,
    required this.createdAt,
    this.isActive = true,
    this.requestedCoordinator = false,
    this.linkedResidentId = '',
  }) : communityLocation = AppConstants.location;

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String block;
  final String doorNumber;
  final UserRole role;
  final String passwordSalt;
  final String passwordHash;
  final DateTime createdAt;
  final bool isActive;
  final bool requestedCoordinator;
  final String linkedResidentId;
  final String communityLocation;

  RolePermissions get permissions => RolePermissions(role);

  String get unitLabel => '$block · $doorNumber';

  UserAccount copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? block,
    String? doorNumber,
    UserRole? role,
    String? passwordSalt,
    String? passwordHash,
    DateTime? createdAt,
    bool? isActive,
    bool? requestedCoordinator,
    String? linkedResidentId,
  }) {
    return UserAccount(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      block: block ?? this.block,
      doorNumber: doorNumber ?? this.doorNumber,
      role: role ?? this.role,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      requestedCoordinator: requestedCoordinator ?? this.requestedCoordinator,
      linkedResidentId: linkedResidentId ?? this.linkedResidentId,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'block': block,
      'doorNumber': doorNumber,
      'role': role.name,
      'passwordSalt': passwordSalt,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'requestedCoordinator': requestedCoordinator,
      'linkedResidentId': linkedResidentId,
      'communityLocation': AppConstants.location,
    };
  }

  static UserAccount? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final id = (map['id'] ?? '').toString().trim();
    final fullName = (map['fullName'] ?? '').toString().trim();
    final email = (map['email'] ?? '').toString().trim().toLowerCase();
    final phone = (map['phone'] ?? '').toString().trim();
    final salt = (map['passwordSalt'] ?? '').toString();
    final hash = (map['passwordHash'] ?? '').toString();
    if (id.isEmpty ||
        fullName.isEmpty ||
        (email.isEmpty && phone.isEmpty) ||
        salt.isEmpty ||
        hash.isEmpty) {
      return null;
    }

    return UserAccount(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      block: (map['block'] ?? AppConstants.blocks.first).toString().trim(),
      doorNumber: (map['doorNumber'] ?? '').toString().trim(),
      role: UserRole.fromKey(map['role']?.toString()),
      passwordSalt: salt,
      passwordHash: hash,
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? DateTime.now(),
      isActive: map['isActive'] != false,
      requestedCoordinator: map['requestedCoordinator'] == true,
      linkedResidentId: (map['linkedResidentId'] ?? '').toString().trim(),
    );
  }
}
