import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/community_contact.dart';
import 'package:rainwater_calculator/models/directory_filter.dart';
import 'package:rainwater_calculator/models/resident.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:rainwater_calculator/services/directory_storage.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:rainwater_calculator/utils/formatters.dart';
import 'package:rainwater_calculator/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Validators', () {
    test('validates full name, phone, email, and family count', () {
      expect(Validators.fullName(''), isNotNull);
      expect(Validators.fullName('A'), isNotNull);
      expect(Validators.fullName('Aravind S'), isNull);

      expect(Validators.phone('112'), isNull);
      expect(Validators.phone('90000 10001'), isNull);
      expect(Validators.phone('12'), isNotNull);

      expect(Validators.mobileOrLandline('90000 10001'), isNull);
      expect(Validators.mobileOrLandline('12345'), isNotNull);

      expect(Validators.email(''), isNull);
      expect(Validators.email('bad-email'), isNotNull);
      expect(Validators.email('member@senjerimalai.example'), isNull);

      expect(Validators.familyCount('0'), isNotNull);
      expect(Validators.familyCount('31'), isNotNull);
      expect(Validators.familyCount('4'), isNull);
    });
  });

  group('Formatters & SeedData', () {
    test('computes initials and share card summary', () {
      expect(Formatters.initials('Aravind Subramanian'), 'AS');
      expect(Formatters.initials('Kavitha'), 'K');
      expect(Formatters.initials('   '), '?');

      final resident = SeedData.initialResidents().first;
      final card = Formatters.residentShareCard(resident);
      expect(card, contains(AppConstants.appName));
      expect(card, contains(resident.fullName));
      expect(card, contains(resident.phone));
    });

    test('seed data contains Senjerimalai blocks and contacts', () {
      final residents = SeedData.initialResidents();
      final contacts = SeedData.initialContacts();
      expect(residents.length, greaterThanOrEqualTo(10));
      expect(contacts.length, greaterThanOrEqualTo(8));
      expect(
        residents.every((r) => AppConstants.blocks.contains(r.block)),
        isTrue,
      );
    });
  });

  group('Resident & Contact JSON', () {
    test('round-trips resident JSON and rejects incomplete rows', () {
      final original = SeedData.initialResidents().first;
      final parsed = Resident.fromJson(original.toJson());
      expect(parsed, isNotNull);
      expect(parsed!.id, original.id);
      expect(parsed.fullName, original.fullName);
      expect(parsed.unitLabel, original.unitLabel);

      expect(Resident.fromJson(<String, dynamic>{'fullName': 'Only Name'}), isNull);
      expect(CommunityContact.fromJson(<String, dynamic>{'name': 'Missing Phone'}), isNull);
    });

    test('matches multi-token and digit-based searches', () {
      final resident = SeedData.initialResidents().first;
      expect(resident.matchesQuery('aravind a-101'), isTrue);
      expect(resident.matchesQuery('9000010001'), isTrue);
      expect(resident.matchesQuery('o+ president'), isTrue);
      expect(resident.matchesQuery('nonexistent-xyz'), isFalse);
    });
  });

  group('CommunityController & Persistence', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('initializes with sample data and persists CRUD changes', () async {
      final controller = CommunityController();
      await controller.initialize();
      final initialCount = controller.totalResidents;
      expect(initialCount, greaterThanOrEqualTo(10));

      final created = Resident(
        id: controller.generateResidentId(),
        fullName: 'Vikramaditya Raj',
        phone: '90000 19999',
        block: AppConstants.blocks[1],
        doorNumber: 'B-299',
        residencyType: 'Owner',
        role: 'Resident',
        familyCount: 3,
        bloodGroup: 'O+',
        updatedAt: DateTime.now(),
      );

      await controller.addResident(created);
      expect(controller.totalResidents, initialCount + 1);

      await controller.updateResident(created.copyWith(role: 'Volunteer'));
      expect(controller.residentById(created.id)?.role, 'Volunteer');

      await controller.toggleFavorite(created.id);
      expect(controller.residentById(created.id)?.isFavorite, isTrue);

      await controller.toggleVerified(created.id);
      expect(controller.residentById(created.id)?.isVerified, isTrue);

      await controller.setThemeMode(ThemeMode.dark);

      final reloaded = CommunityController();
      await reloaded.initialize();
      expect(reloaded.totalResidents, initialCount + 1);
      expect(reloaded.residentById(created.id)?.role, 'Volunteer');
      expect(reloaded.themeMode, ThemeMode.dark);

      final removed = await reloaded.deleteResident(created.id);
      expect(removed, isNotNull);
      expect(reloaded.totalResidents, initialCount);

      await reloaded.restoreResident(removed!);
      expect(reloaded.totalResidents, initialCount + 1);
    });

    test('filters and sorts directory records accurately', () async {
      final controller = CommunityController(
        initialResidents: SeedData.initialResidents(),
        initialContacts: SeedData.initialContacts(),
      );

      controller.updateFilter(
        const DirectoryFilter(
          block: 'Building A - Hill View',
          verifiedOnly: true,
          sortBy: DirectorySortOption.nameAsc,
        ),
      );

      final matches = controller.filteredResidents;
      expect(matches, isNotEmpty);
      expect(
        matches.every(
          (r) => r.block == 'Building A - Hill View' && r.isVerified,
        ),
        isTrue,
      );

      controller.clearFilters();
      controller.updateSearchQuery('TN 37 AB 1001');
      expect(controller.filteredResidents.length, 1);
      expect(controller.filteredResidents.first.fullName, 'Aravind Subramanian');
    });

    test('exports and imports directory JSON backup cleanly', () async {
      final controller = CommunityController(
        storage: DirectoryStorage(),
        initialResidents: SeedData.initialResidents(),
        initialContacts: SeedData.initialContacts(),
      );

      final exported = controller.exportBackupJson();
      final result = await controller.importBackupJson(
        exported,
        replaceExisting: true,
      );
      expect(result.skippedCount, 0);
      expect(result.residents.length, controller.totalResidents);
      expect(result.contacts.length, controller.contacts.length);
    });

    test('permanently locks community location to Coimbatore-Senjerimalai', () async {
      expect(AppConstants.location, 'Coimbatore-Senjerimalai');
      expect(AppConstants.isLocationLocked, isTrue);

      final residentFromOtherCity = Resident.fromJson(<String, dynamic>{
        'id': 'res-ext-1',
        'fullName': 'Test Resident',
        'phone': '90000 18888',
        'block': AppConstants.blocks.first,
        'doorNumber': 'A-999',
        'communityLocation': 'Pollachi',
      });
      expect(residentFromOtherCity, isNotNull);
      expect(residentFromOtherCity!.communityLocation, 'Coimbatore-Senjerimalai');
      expect(
        residentFromOtherCity.toJson()['communityLocation'],
        'Coimbatore-Senjerimalai',
      );

      final contactFromOtherCity = CommunityContact.fromJson(<String, dynamic>{
        'id': 'cnt-ext-1',
        'name': 'External Service',
        'phone': '90000 28888',
        'communityLocation': 'Chennai',
      });
      expect(contactFromOtherCity, isNotNull);
      expect(contactFromOtherCity!.communityLocation, 'Coimbatore-Senjerimalai');

      final controller = CommunityController(
        storage: DirectoryStorage(),
        initialResidents: SeedData.initialResidents(),
        initialContacts: SeedData.initialContacts(),
      );
      expect(controller.communityLocation, 'Coimbatore-Senjerimalai');
      expect(controller.isLocationLocked, isTrue);

      final importResult = await controller.importBackupJson('''
        {
          "residents": [
            {
              "id": "res-imp-loc",
              "fullName": "Locked Location Member",
              "phone": "90000 17777",
              "block": "Building A - Hill View",
              "doorNumber": "A-777",
              "communityLocation": "Madurai"
            }
          ]
        }
      ''');
      expect(importResult.normalizedLocationCount, 1);
      expect(
        controller.residentById('res-imp-loc')?.communityLocation,
        'Coimbatore-Senjerimalai',
      );
    });
  });
}
