import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/community_contact.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:rainwater_calculator/utils/formatters.dart';
import 'package:rainwater_calculator/utils/validators.dart';

void main() {
  group('Verified provider phone rules', () {
    test('rejects empty, placeholder, repeated-digit, and short phone numbers', () {
      expect(Validators.verifiedProviderPhone(''), isNotNull);
      expect(Validators.verifiedProviderPhone('00000 00001'), isNotNull);
      expect(Validators.verifiedProviderPhone('0000000000'), isNotNull);
      expect(Validators.verifiedProviderPhone('9999999999'), isNotNull);
      expect(Validators.verifiedProviderPhone('12345'), isNotNull);
      expect(Validators.verifiedProviderPhone('98765 43210'), isNull);
      expect(Validators.verifiedProviderPhone('+91 98422 12345'), isNull);
    });

    test('CommunityContact.hasVerifiedPhone stays false for placeholders even if flagged verified', () {
      final tamperedPlaceholder = CommunityContact(
        id: 'svc-plumbing-01',
        name: 'Test Plumber',
        category: 'Plumbing',
        roleOrService: 'Plumber',
        phone: '00000 00001',
        isVerified: true,
      );
      expect(tamperedPlaceholder.isInactivePlaceholder, isTrue);
      expect(tamperedPlaceholder.isRealPhoneNumber, isFalse);
      expect(tamperedPlaceholder.hasVerifiedPhone, isFalse);

      final unverifiedReal = tamperedPlaceholder.copyWith(
        phone: '98765 43210',
        isVerified: false,
      );
      expect(unverifiedReal.isRealPhoneNumber, isTrue);
      expect(unverifiedReal.hasVerifiedPhone, isFalse);

      final verifiedReal = unverifiedReal.copyWith(isVerified: true);
      expect(verifiedReal.hasVerifiedPhone, isTrue);
    });
  });

  group('Resident phone privacy helpers', () {
    test('matchesQuery hides phone, email, and emergency fields when private fields excluded', () {
      final resident = SeedData.initialResidents().first;
      expect(
        resident.matchesQuery(resident.phone, includePrivateFields: true),
        isTrue,
      );
      expect(
        resident.matchesQuery(resident.phone, includePrivateFields: false),
        isFalse,
      );
      expect(
        resident.matchesQuery(resident.fullName, includePrivateFields: false),
        isTrue,
      );
      expect(
        resident.matchesQuery(resident.doorNumber, includePrivateFields: false),
        isTrue,
      );
    });

    test('residentShareCard omits personal phone numbers when includePhones is false', () {
      final resident = SeedData.initialResidents().first;
      final publicCard =
          Formatters.residentShareCard(resident, includePhones: false);
      expect(publicCard, contains(resident.fullName));
      expect(publicCard, isNot(contains(resident.phone)));
      if (resident.email.isNotEmpty) {
        expect(publicCard, isNot(contains(resident.email)));
      }
      if (resident.emergencyContactPhone.isNotEmpty) {
        expect(publicCard, isNot(contains(resident.emergencyContactPhone)));
      }
    });
  });
}
