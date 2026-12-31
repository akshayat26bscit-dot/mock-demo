import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/user_account.dart';
import '../services/auth_storage.dart';
import '../services/password_hasher.dart';

class AuthResult {
  const AuthResult({
    required this.success,
    this.error,
    this.user,
  });

  final bool success;
  final String? error;
  final UserAccount? user;
}

class AuthController extends ChangeNotifier {
  AuthController({
    AuthStorage? storage,
    List<UserAccount>? initialUsers,
    UserAccount? initialSessionUser,
  })  : _storage = storage ?? AuthStorage(),
        _users = List<UserAccount>.from(initialUsers ?? const <UserAccount>[]),
        _currentUser = initialSessionUser,
        _isLoaded = initialUsers != null || initialSessionUser != null;

  final AuthStorage _storage;
  List<UserAccount> _users;
  UserAccount? _currentUser;
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  bool _isLoaded;
  int _idCounter = 0;

  bool get isLoaded => _isLoaded;
  bool get isSignedIn => _currentUser != null;
  UserAccount? get currentUser => _currentUser;
  UserRole get currentRole => _currentUser?.role ?? UserRole.resident;
  RolePermissions get permissions => RolePermissions(currentRole);
  List<UserAccount> get users => List<UserAccount>.unmodifiable(_users);
  int get failedAttempts => _failedAttempts;
  int get pendingCoordinatorCount =>
      _users.where((u) => u.requestedCoordinator && u.role == UserRole.resident).length;

  int get remainingLockoutSeconds {
    if (_lockoutUntil == null) return 0;
    final diff = _lockoutUntil!.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  bool get isLockedOut => remainingLockoutSeconds > 0;

  Future<void> initialize() async {
    final loaded = await _storage.load();
    _users = loaded.users;
    _failedAttempts = loaded.failedAttempts;
    _lockoutUntil = loaded.lockoutUntil;
    if (_lockoutUntil != null && !_lockoutUntil!.isAfter(DateTime.now())) {
      _lockoutUntil = null;
      _failedAttempts = 0;
    }

    if (loaded.sessionUserId != null && loaded.sessionUserId!.isNotEmpty) {
      final matched = _findById(loaded.sessionUserId!);
      _currentUser = (matched != null && matched.isActive) ? matched : null;
    } else {
      _currentUser = null;
    }

    _isLoaded = true;
    notifyListeners();
  }

  String _generateUserId() {
    _idCounter++;
    return 'usr-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  UserAccount? _findById(String id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  String _normalizePhoneDigits(String raw) {
    return raw.replaceAll(RegExp(r'[^0-9]'), '');
  }

  UserAccount? _findByIdentifier(String identifier) {
    final trimmed = identifier.trim();
    if (trimmed.contains('@')) {
      final target = trimmed.toLowerCase();
      for (final user in _users) {
        if (user.email.toLowerCase() == target) return user;
      }
      return null;
    }
    final targetDigits = _normalizePhoneDigits(trimmed);
    if (targetDigits.length < 10) return null;
    for (final user in _users) {
      final userDigits = _normalizePhoneDigits(user.phone);
      if (userDigits == targetDigits) return user;
    }
    return null;
  }

  Future<AuthResult> login({
    required String identifier,
    required String password,
    bool rememberSession = true,
  }) async {
    if (isLockedOut) {
      final wait = remainingLockoutSeconds;
      return AuthResult(
        success: false,
        error: 'Too many attempts. Please wait ${wait}s before trying again.',
      );
    }

    final user = _findByIdentifier(identifier);
    final valid = user != null &&
        PasswordHasher.verify(password, user.passwordSalt, user.passwordHash);

    if (!valid) {
      _failedAttempts++;
      if (_failedAttempts >= AppConstants.maxFailedLoginAttempts) {
        _lockoutUntil = DateTime.now().add(
          const Duration(minutes: AppConstants.lockoutMinutes),
        );
      }
      await _storage.saveLockoutState(
        failedAttempts: _failedAttempts,
        lockoutUntil: _lockoutUntil,
      );
      notifyListeners();

      if (isLockedOut) {
        return const AuthResult(
          success: false,
          error:
              'Too many failed attempts. Login temporarily locked for 1 minute.',
        );
      }
      final left = AppConstants.maxFailedLoginAttempts - _failedAttempts;
      return AuthResult(
        success: false,
        error: 'Invalid email/mobile number or password ($left attempts left).',
      );
    }

    if (!user.isActive) {
      return const AuthResult(
        success: false,
        error: 'This account is inactive. Please contact a community administrator.',
      );
    }

    _failedAttempts = 0;
    _lockoutUntil = null;
    _currentUser = user;
    await _storage.saveLockoutState(failedAttempts: 0, lockoutUntil: null);
    await _storage.saveSessionUserId(rememberSession ? user.id : null);
    notifyListeners();
    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String block,
    required String doorNumber,
    required String password,
    bool requestCoordinatorRole = false,
    String linkedResidentId = '',
    bool rememberSession = true,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();
    final phoneDigits = _normalizePhoneDigits(cleanPhone);

    for (final existing in _users) {
      if (existing.email.toLowerCase() == cleanEmail) {
        return const AuthResult(
          success: false,
          error: 'An account with this email address already exists.',
        );
      }
      final existingDigits = _normalizePhoneDigits(existing.phone);
      if (phoneDigits.length >= 10 && existingDigits == phoneDigits) {
        return const AuthResult(
          success: false,
          error: 'An account with this mobile number already exists.',
        );
      }
    }

    // Public registration always starts with Resident permissions.
    // Coordinator requests require explicit Administrator approval;
    // Administrator accounts can never be self-assigned during signup.
    final salt = PasswordHasher.generateSalt();
    final newUser = UserAccount(
      id: _generateUserId(),
      fullName: fullName.trim(),
      email: cleanEmail,
      phone: cleanPhone,
      block: block.trim(),
      doorNumber: doorNumber.trim().toUpperCase(),
      role: UserRole.resident,
      passwordSalt: salt,
      passwordHash: PasswordHasher.hashPassword(password, salt),
      createdAt: DateTime.now(),
      isActive: true,
      requestedCoordinator: requestCoordinatorRole,
      linkedResidentId: linkedResidentId,
    );

    _users.add(newUser);
    _currentUser = newUser;
    _failedAttempts = 0;
    _lockoutUntil = null;
    await _storage.saveUsers(_users);
    await _storage.saveLockoutState(failedAttempts: 0, lockoutUntil: null);
    await _storage.saveSessionUserId(rememberSession ? newUser.id : null);
    notifyListeners();
    return AuthResult(success: true, user: newUser);
  }

  Future<void> logout() async {
    _currentUser = null;
    await _storage.saveSessionUserId(null);
    notifyListeners();
  }

  Future<void> updateLinkedResidentId(String userId, String residentId) async {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index == -1) return;
    final updated = _users[index].copyWith(linkedResidentId: residentId);
    _users[index] = updated;
    if (_currentUser?.id == userId) {
      _currentUser = updated;
    }
    await _storage.saveUsers(_users);
    notifyListeners();
  }

  int _activeAdminCount() {
    return _users.where((u) => u.role == UserRole.admin && u.isActive).length;
  }

  Future<String?> updateUserRole(String userId, UserRole newRole) async {
    if (!permissions.canManageUsers) {
      return 'Only administrators can change user roles.';
    }
    final index = _users.indexWhere((u) => u.id == userId);
    if (index == -1) return 'Account not found.';

    final target = _users[index];
    if (target.role == UserRole.admin &&
        newRole != UserRole.admin &&
        target.isActive &&
        _activeAdminCount() <= 1) {
      return 'At least one active administrator account is required.';
    }

    final updated = target.copyWith(
      role: newRole,
      requestedCoordinator:
          newRole == UserRole.resident ? target.requestedCoordinator : false,
    );
    _users[index] = updated;
    if (_currentUser?.id == userId) {
      _currentUser = updated;
    }
    await _storage.saveUsers(_users);
    notifyListeners();
    return null;
  }

  Future<String?> approveCoordinatorRequest(String userId) {
    return updateUserRole(userId, UserRole.coordinator);
  }

  Future<String?> declineCoordinatorRequest(String userId) async {
    if (!permissions.canManageUsers) {
      return 'Only administrators can manage approval requests.';
    }
    final index = _users.indexWhere((u) => u.id == userId);
    if (index == -1) return 'Account not found.';

    final updated = _users[index].copyWith(requestedCoordinator: false);
    _users[index] = updated;
    if (_currentUser?.id == userId) {
      _currentUser = updated;
    }
    await _storage.saveUsers(_users);
    notifyListeners();
    return null;
  }

  Future<String?> toggleUserActive(String userId) async {
    if (!permissions.canManageUsers) {
      return 'Only administrators can activate or deactivate accounts.';
    }
    if (_currentUser?.id == userId) {
      return 'You cannot deactivate the account currently signed in.';
    }
    final index = _users.indexWhere((u) => u.id == userId);
    if (index == -1) return 'Account not found.';

    final target = _users[index];
    if (target.role == UserRole.admin &&
        target.isActive &&
        _activeAdminCount() <= 1) {
      return 'At least one active administrator account is required.';
    }

    _users[index] = target.copyWith(isActive: !target.isActive);
    await _storage.saveUsers(_users);
    notifyListeners();
    return null;
  }
}
