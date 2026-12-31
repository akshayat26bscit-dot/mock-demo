import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/community_contact.dart';
import 'package:rainwater_calculator/models/service_catalog.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('defines 7 service categories totaling 36 fictional provider profiles', () {
    expect(ServiceCatalog.totalCategories, 7);
    expect(ServiceCatalog.totalProviders, 36);
    expect(ServiceCatalog.categories.length, 7);
    expect(AppConstants.contactCategories.length, 7);

    final providers = SeedData.initialContacts();
    expect(providers.length, 36);

    int countFor(String category) =>
        providers.where((p) => p.category == category).length;

    expect(countFor('Plumbing'), 2);
    expect(countFor('Electrical'), 5);
    expect(countFor('Water Supply'), 4);
    expect(countFor('Cleaning'), 10);
    expect(countFor('Security'), 6);
    expect(countFor('Carpentry'), 4);
    expect(countFor('General Maintenance'), 5);

    // Every profile has a unique name, fictional flag, inactive placeholder
    // contact number, availability schedule, and profile bio — with zero "demo" labels.
    final uniqueNames = providers.map((p) => p.name).toSet();
    final uniquePhones = providers.map((p) => p.phone).toSet();
    expect(uniqueNames.length, 36);
    expect(uniquePhones.length, 36);

    for (final p in providers) {
      expect(p.isFictional, isTrue);
      expect(p.isVerified, isFalse);
      expect(p.isInactivePlaceholder, isTrue);
      expect(p.hasVerifiedPhone, isFalse);
      expect(p.phone.startsWith('00000 '), isTrue);
      expect(p.availability, isNotEmpty);
      expect(p.profileBio, isNotEmpty);
      expect(p.communityLocation, AppConstants.location);
      expect(p.name.toLowerCase().contains('demo'), isFalse);
      expect(p.profileBio.toLowerCase().contains('demo'), isFalse);
      expect(p.roleOrService.toLowerCase().contains('demo'), isFalse);
      expect(p.locationNote.toLowerCase().contains('demo'), isFalse);
    }
  });

  test('round-trips fictional profile JSON and upgrades legacy contact lists', () async {
    final first = SeedData.initialContacts().first;
    final parsed = CommunityContact.fromJson(first.toJson());
    expect(parsed, isNotNull);
    expect(parsed!.isFictional, isTrue);
    expect(parsed.isInactivePlaceholder, isTrue);
    expect(parsed.profileBio, first.profileBio);
    expect(parsed.communityLocation, AppConstants.location);

    // Legacy pre-Prompt-13 storage without service profiles flag upgrades cleanly.
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.storageSeededKey: true,
      AppConstants.storageServices36SeededKey: true,
      AppConstants.storageResidentsKey: jsonEncode(
        SeedData.initialResidents().map((r) => r.toJson()).toList(),
      ),
      AppConstants.storageContactsKey: jsonEncode(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'legacy-1',
          'name': 'Old Slot',
          'category': 'Plumbing',
          'roleOrService': 'Legacy',
          'phone': '',
        },
      ]),
    });

    final controller = CommunityController();
    await controller.initialize();
    expect(controller.contacts.length, 36);
    expect(controller.contacts.first.isFictional, isTrue);
    expect(controller.contacts.first.isInactivePlaceholder, isTrue);
    expect(controller.contacts.where((c) => c.category == 'Cleaning').length, 10);
    expect(controller.contacts.where((c) => c.category == 'Security').length, 6);
  });
}
