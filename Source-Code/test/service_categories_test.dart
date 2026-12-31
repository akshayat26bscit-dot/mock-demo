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

  test('defines 7 service categories totaling exactly 36 providers', () {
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

    expect(
      2 + 5 + 4 + 10 + 6 + 4 + 5,
      36,
    );

    // No fabricated personal phone numbers on initial slots.
    expect(providers.every((p) => p.phone.isEmpty), isTrue);
    expect(
      providers.every((p) => p.communityLocation == AppConstants.location),
      isTrue,
    );
  });

  test('round-trips pending provider slots with empty phone and upgrades legacy contact lists', () async {
    const slot = CommunityContact(
      id: 'svc-plumbing-01',
      name: 'Plumbing Provider 1',
      category: 'Plumbing',
      roleOrService: 'Plumbing & pipeline service',
      phone: '',
    );
    final parsed = CommunityContact.fromJson(slot.toJson());
    expect(parsed, isNotNull);
    expect(parsed!.hasPhone, isFalse);
    expect(parsed.communityLocation, AppConstants.location);

    // Legacy pre-Prompt-12 storage had old contact list without services36 flag.
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.storageSeededKey: true,
      AppConstants.storageResidentsKey: jsonEncode(
        SeedData.initialResidents().map((r) => r.toJson()).toList(),
      ),
      AppConstants.storageContactsKey: jsonEncode(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'legacy-1',
          'name': 'Old Contact',
          'category': 'Maintenance',
          'roleOrService': 'Legacy',
          'phone': '90000 00001',
        },
      ]),
    });

    final controller = CommunityController();
    await controller.initialize();
    expect(controller.contacts.length, 36);
    expect(controller.contacts.where((c) => c.category == 'Cleaning').length, 10);
    expect(controller.contacts.where((c) => c.category == 'Security').length, 6);
  });
}
