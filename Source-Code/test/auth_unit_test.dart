import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/providers/auth_controller.dart';
import 'package:rainwater_calculator/services/auth_storage.dart';
import 'package:rainwater_calculator/services/password_hasher.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:rainwater_calculator/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('PasswordHasher & Auth Validators', () {
    test('salts and verifies passwords without storing plaintext', () {
      final salt1 = PasswordHasher.generateSalt();
      final salt2 = PasswordHasher.generateSalt();
      final hash1 = PasswordHasher.hashPassword('Secure@123', salt1);
      final hash2 = PasswordHasher.hashPassword('Secure@123', salt2);

      expect(hash1, isNot(equals('Secure@123')));
      expect(hash1, isNot(equals(hash2)));
      expect(PasswordHasher.verify('Secure@123', salt1, hash1), isTrue);
      expect(PasswordHasher.verify('Wrong@123', salt1, hash1), isFalse);
      expect(PasswordHasher.verify('', salt1, hash1), isFalse);
    });

    test('validates strong passwords and login identifiers', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('alllowercase1'), isNotNull);
      expect(Validators.password('ALLUPPERCASE1'), isNotNull);
      expect(Validators.password('NoDigitsHere'), isNotNull);
      expect(Validators.password('Valid@123'), isNull);
      expect(Validators.confirmPassword('Valid@123', 'Valid@123'), isNull);
      expect(Validators.confirmPassword('Other@123', 'Valid@123'), isNotNull);

      expect(Validators.loginIdentifier('user@connecta-senjerimalai.example'), isNull);
      expect(Validators.loginIdentifier('90000 10001'), isNull);
      expect(Validators.loginIdentifier('123'), isNotNull);
    });
  });

  group('RolePermissions RBAC matrix', () {
    test('grants expected capabilities to Resident, Coordinator, and Admin', () {
      final residents = SeedData.initialResidents();
      final ownResident = residents.firstWhere((r) => r.id == 'res-109');
      final otherResident = residents.firstWhere((r) => r.id == 'res-101');

      final residentUser = AuthStorage.seedDefaultAccounts()
          .firstWhere((u) => u.role == UserRole.resident);
      const residentPerms = RolePermissions(UserRole.resident);
      expect(residentPerms.canAddResident, isFalse);
      expect(residentPerms.canDeleteResident, isFalse);
      expect(residentPerms.canAddOrEditContact, isFalse);
      expect(residentPerms.canExportBackup, isFalse);
      expect(residentPerms.canManageUsers, isFalse);
      expect(residentPerms.canEditResident(residentUser, ownResident), isTrue);
      expect(residentPerms.canEditResident(residentUser, otherResident), isFalse);

      const coordPerms = RolePermissions(UserRole.coordinator);
      expect(coordPerms.canAddResident, isFalse);
      expect(coordPerms.canEditAnyResident, isFalse);
      expect(coordPerms.canVerifyOrToggleStatus, isFalse);
      expect(coordPerms.canAddOrEditContact, isFalse);
      expect(coordPerms.canExportBackup, isTrue);
      expect(coordPerms.canDeleteResident, isFalse);
      expect(coordPerms.canDeleteContact, isFalse);
      expect(coordPerms.canImportBackup, isFalse);
      expect(coordPerms.canResetSampleData, isFalse);
      expect(coordPerms.canManageUsers, isFalse);
      expect(coordPerms.canAccessAdminManagement, isFalse);

      const adminPerms = RolePermissions(UserRole.admin);
      expect(adminPerms.canAddResident, isTrue);
      expect(adminPerms.canEditAnyResident, isTrue);
      expect(adminPerms.canVerifyOrToggleStatus, isTrue);
      expect(adminPerms.canAddOrEditContact, isTrue);
      expect(adminPerms.canDeleteResident, isTrue);
      expect(adminPerms.canDeleteContact, isTrue);
      expect(adminPerms.canExportBackup, isTrue);
      expect(adminPerms.canImportBackup, isTrue);
      expect(adminPerms.canResetSampleData, isTrue);
      expect(adminPerms.canManageUsers, isTrue);
      expect(adminPerms.canManageFlatOwnership, isTrue);
      expect(adminPerms.canManageRentals, isTrue);
      expect(adminPerms.canAccessAdminManagement, isTrue);
    });
  });

  group('AuthController lifecycle', () {
    test('registers resident with fixed location and blocks duplicates', () async {
      final auth = AuthController();
      await auth.initialize();
      expect(auth.isSignedIn, isFalse);

      final reg = await auth.register(
        fullName: 'Ananya Krishnan',
        email: 'ananya@connecta-senjerimalai.example',
        phone: '90000 15555',
        block: AppConstants.blocks[0],
        doorNumber: 'a-115',
        password: 'Password@1',
        requestCoordinatorRole: true,
      );
      expect(reg.success, isTrue);
      expect(reg.user, isNotNull);
      expect(reg.user!.role, UserRole.resident);
      expect(reg.user!.requestedCoordinator, isTrue);
      expect(reg.user!.communityLocation, AppConstants.location);
      expect(reg.user!.doorNumber, 'A-115');

      final duplicate = await auth.register(
        fullName: 'Duplicate User',
        email: 'ANANYA@connecta-senjerimalai.example',
        phone: '90000 16666',
        block: AppConstants.blocks[1],
        doorNumber: 'B-200',
        password: 'Password@1',
      );
      expect(duplicate.success, isFalse);
    });

    test('locks login after max failed attempts and persists session', () async {
      final auth = AuthController();
      await auth.initialize();

      for (var i = 0; i < AppConstants.maxFailedLoginAttempts; i++) {
        final fail = await auth.login(
          identifier: 'admin@connecta-senjerimalai.example',
          password: 'WrongPassword@1',
        );
        expect(fail.success, isFalse);
      }
      expect(auth.isLockedOut, isTrue);

      final blocked = await auth.login(
        identifier: 'admin@connecta-senjerimalai.example',
        password: 'Admin@123',
      );
      expect(blocked.success, isFalse);

      // Fresh controller with clean mock prefs verifies successful session persistence.
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final fresh = AuthController();
      await fresh.initialize();
      final ok = await fresh.login(
        identifier: '90000 10001',
        password: 'Admin@123',
      );
      expect(ok.success, isTrue);
      expect(fresh.currentRole, UserRole.admin);

      final reloaded = AuthController();
      await reloaded.initialize();
      expect(reloaded.isSignedIn, isTrue);
      expect(reloaded.currentUser?.role, UserRole.admin);

      final lastAdminErr = await reloaded.updateUserRole(
        reloaded.currentUser!.id,
        UserRole.resident,
      );
      expect(lastAdminErr, isNotNull);

      await reloaded.logout();
      expect(reloaded.isSignedIn, isFalse);
    });
  });
}
