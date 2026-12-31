import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/user_account.dart';
import 'password_hasher.dart';

class LoadedAuthData {
  const LoadedAuthData({
    required this.users,
    required this.sessionUserId,
    required this.failedAttempts,
    required this.lockoutUntil,
  });

  final List<UserAccount> users;
  final String? sessionUserId;
  final int failedAttempts;
  final DateTime? lockoutUntil;
}

class AuthStorage {
  /// Clearly synthetic local preview accounts for testing all 3 RBAC roles offline.
  static List<UserAccount> seedDefaultAccounts() {
    final now = DateTime.now();
    return <UserAccount>[
      _buildSeeded(
        id: 'usr-admin-1',
        fullName: 'Aravind Subramanian',
        email: 'admin@connecta-senjerimalai.example',
        phone: '90000 10001',
        block: AppConstants.blocks[0],
        doorNumber: 'A-101',
        role: UserRole.admin,
        initialPass: 'Admin@123',
        linkedResidentId: 'res-101',
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      _buildSeeded(
        id: 'usr-coord-1',
        fullName: 'Meenakshi Sundaram',
        email: 'owner@connecta-senjerimalai.example',
        phone: '90000 10004',
        block: AppConstants.blocks[1],
        doorNumber: 'B-108',
        role: UserRole.coordinator,
        initialPass: 'Owner@123',
        linkedResidentId: 'res-107',
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      _buildSeeded(
        id: 'usr-res-1',
        fullName: 'Pradeep Venkatesh',
        email: 'resident@connecta-senjerimalai.example',
        phone: '90000 10005',
        block: AppConstants.blocks[2],
        doorNumber: 'C-101',
        role: UserRole.resident,
        initialPass: 'Resident@123',
        linkedResidentId: 'res-109',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    ];
  }

  static UserAccount _buildSeeded({
    required String id,
    required String fullName,
    required String email,
    required String phone,
    required String block,
    required String doorNumber,
    required UserRole role,
    required String initialPass,
    required String linkedResidentId,
    required DateTime createdAt,
  }) {
    final salt = PasswordHasher.generateSalt();
    return UserAccount(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      block: block,
      doorNumber: doorNumber,
      role: role,
      passwordSalt: salt,
      passwordHash: PasswordHasher.hashPassword(initialPass, salt),
      linkedResidentId: linkedResidentId,
      createdAt: createdAt,
    );
  }

  Future<LoadedAuthData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final isSeeded = prefs.getBool(AppConstants.storageAuthSeededKey) ?? false;

    List<UserAccount> users;
    if (!isSeeded) {
      users = seedDefaultAccounts();
      await saveUsers(users);
      await prefs.setBool(AppConstants.storageAuthSeededKey, true);
    } else {
      users = _decodeUsers(prefs.getString(AppConstants.storageUsersKey));
      if (users.isEmpty) {
        users = seedDefaultAccounts();
        await saveUsers(users);
      }
    }

    final sessionUserId = prefs.getString(AppConstants.storageSessionUserIdKey);
    final failedAttempts =
        prefs.getInt(AppConstants.storageFailedAttemptsKey) ?? 0;
    final rawLockout = prefs.getString(AppConstants.storageLockoutUntilKey);
    final lockoutUntil = rawLockout == null ? null : DateTime.tryParse(rawLockout);

    return LoadedAuthData(
      users: users,
      sessionUserId: sessionUserId,
      failedAttempts: failedAttempts,
      lockoutUntil: lockoutUntil,
    );
  }

  Future<void> saveUsers(List<UserAccount> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      users.map((u) => u.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageUsersKey, encoded);
    await prefs.setBool(AppConstants.storageAuthSeededKey, true);
  }

  Future<void> saveSessionUserId(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (userId == null || userId.isEmpty) {
      await prefs.remove(AppConstants.storageSessionUserIdKey);
    } else {
      await prefs.setString(AppConstants.storageSessionUserIdKey, userId);
    }
  }

  Future<void> saveLockoutState({
    required int failedAttempts,
    required DateTime? lockoutUntil,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.storageFailedAttemptsKey, failedAttempts);
    if (lockoutUntil == null) {
      await prefs.remove(AppConstants.storageLockoutUntilKey);
    } else {
      await prefs.setString(
        AppConstants.storageLockoutUntilKey,
        lockoutUntil.toIso8601String(),
      );
    }
  }

  List<UserAccount> _decodeUsers(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <UserAccount>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <UserAccount>[];
      final list = <UserAccount>[];
      for (final item in decoded) {
        final parsed = UserAccount.fromJson(item);
        if (parsed != null) list.add(parsed);
      }
      return list;
    } catch (_) {
      return <UserAccount>[];
    }
  }
}
