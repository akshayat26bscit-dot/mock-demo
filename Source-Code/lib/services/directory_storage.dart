import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/community_announcement.dart';
import '../models/community_contact.dart';
import '../models/community_issue.dart';
import '../models/complaint_notification.dart';
import '../models/flat_ownership.dart';
import '../models/provider_review.dart';
import '../models/rental_house.dart';
import '../models/resident.dart';
import 'seed_data.dart';

class LoadedDirectoryData {
  const LoadedDirectoryData({
    required this.residents,
    required this.contacts,
    required this.flatOwnership,
    required this.rentalHouses,
    required this.providerReviews,
    this.communityIssues = const <CommunityIssue>[],
    this.complaintNotifications = const <ComplaintNotification>[],
    this.communityAnnouncements = const <CommunityAnnouncement>[],
    this.tutorialCompleted = false,
    required this.themeMode,
  });

  final List<Resident> residents;
  final List<CommunityContact> contacts;
  final List<FlatOwnershipRecord> flatOwnership;
  final List<RentalHouse> rentalHouses;
  final List<ProviderReview> providerReviews;
  final List<CommunityIssue> communityIssues;
  final List<ComplaintNotification> complaintNotifications;
  final List<CommunityAnnouncement> communityAnnouncements;
  final bool tutorialCompleted;
  final ThemeMode themeMode;
}

class ImportResult {
  const ImportResult({
    required this.residents,
    required this.contacts,
    required this.skippedCount,
    this.flatOwnership = const <FlatOwnershipRecord>[],
    this.rentalHouses = const <RentalHouse>[],
    this.providerReviews = const <ProviderReview>[],
    this.communityIssues = const <CommunityIssue>[],
    this.complaintNotifications = const <ComplaintNotification>[],
    this.communityAnnouncements = const <CommunityAnnouncement>[],
    this.normalizedLocationCount = 0,
  });

  final List<Resident> residents;
  final List<CommunityContact> contacts;
  final List<FlatOwnershipRecord> flatOwnership;
  final List<RentalHouse> rentalHouses;
  final List<ProviderReview> providerReviews;
  final List<CommunityIssue> communityIssues;
  final List<ComplaintNotification> complaintNotifications;
  final List<CommunityAnnouncement> communityAnnouncements;
  final int skippedCount;
  final int normalizedLocationCount;
}

class DirectoryStorage {
  Future<LoadedDirectoryData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final isSeeded = prefs.getBool(AppConstants.storageSeededKey) ?? false;
    final isServices36Seeded =
        prefs.getBool(AppConstants.storageServices36SeededKey) ?? false;
    final isServiceProfilesSeeded =
        prefs.getBool(AppConstants.storageServiceProfilesSeededKey) ?? false;

    List<Resident> residents;
    List<CommunityContact> contacts;

    if (!isSeeded) {
      residents = SeedData.initialResidents();
      contacts = SeedData.initialContacts();
      await saveResidents(residents);
      await saveContacts(contacts);
      await prefs.setBool(AppConstants.storageSeededKey, true);
      await prefs.setBool(AppConstants.storageServices36SeededKey, true);
      await prefs.setBool(AppConstants.storageServiceProfilesSeededKey, true);
    } else {
      residents = _decodeResidents(
        prefs.getString(AppConstants.storageResidentsKey),
      );
      if (!isServices36Seeded || !isServiceProfilesSeeded) {
        contacts = SeedData.initialContacts();
        await saveContacts(contacts);
        await prefs.setBool(AppConstants.storageServices36SeededKey, true);
        await prefs.setBool(AppConstants.storageServiceProfilesSeededKey, true);
      } else {
        contacts = _decodeContacts(
          prefs.getString(AppConstants.storageContactsKey),
        );
      }
    }

    final rawTheme = prefs.getString(AppConstants.storageThemeModeKey);
    final themeMode = _parseThemeMode(rawTheme);

    final isOwnershipSeeded =
        prefs.getBool(AppConstants.storageOwnershipSeededKey) ?? false;
    List<FlatOwnershipRecord> flatOwnership;
    if (!isOwnershipSeeded) {
      flatOwnership = SeedData.initialFlatOwnership();
      await saveFlatOwnership(flatOwnership);
    } else {
      flatOwnership = _decodeFlatOwnership(
        prefs.getString(AppConstants.storageFlatOwnershipKey),
      );
      if (flatOwnership.isEmpty) {
        flatOwnership = SeedData.initialFlatOwnership();
        await saveFlatOwnership(flatOwnership);
      } else {
        // Non-destructively apply newly configured defaults (Buildings A, B, C)
        // only when all records for that building are still notConfigured.
        final defaults = SeedData.initialFlatOwnership();
        var upgraded = false;
        final configuredCodes = flatOwnership
            .where((r) => r.isConfigured)
            .map((r) => r.buildingCode.toUpperCase())
            .toSet();
        for (final buildingCode in const <String>['A', 'B', 'C']) {
          if (configuredCodes.contains(buildingCode)) continue;
          final defaultByUnit = <String, FlatOwnershipRecord>{
            for (final d in defaults.where((d) => d.buildingCode == buildingCode))
              d.unitCode: d,
          };
          for (var i = 0; i < flatOwnership.length; i++) {
            final current = flatOwnership[i];
            if (current.buildingCode == buildingCode && !current.isConfigured) {
              final replacement = defaultByUnit[current.unitCode];
              if (replacement != null) {
                flatOwnership[i] = replacement;
                upgraded = true;
              }
            }
          }
        }
        if (upgraded) {
          await saveFlatOwnership(flatOwnership);
        }
      }
    }

    final isRentalsSeeded =
        prefs.getBool(AppConstants.storageRentalsSeededKey) ?? false;
    List<RentalHouse> rentalHouses;
    if (!isRentalsSeeded) {
      rentalHouses = SeedData.initialRentalHouses();
      await saveRentalHouses(rentalHouses);
    } else {
      rentalHouses = _decodeRentalHouses(
        prefs.getString(AppConstants.storageRentalHousesKey),
      );
      if (rentalHouses.isEmpty) {
        rentalHouses = SeedData.initialRentalHouses();
        await saveRentalHouses(rentalHouses);
      }
    }

    final isReviewsSeeded =
        prefs.getBool(AppConstants.storageReviewsSeededKey) ?? false;
    List<ProviderReview> providerReviews;
    if (!isReviewsSeeded) {
      providerReviews = SeedData.initialProviderReviews();
      await saveProviderReviews(providerReviews);
    } else {
      providerReviews = _decodeProviderReviews(
        prefs.getString(AppConstants.storageProviderReviewsKey),
      );
    }

    final communityIssues = _decodeCommunityIssues(
      prefs.getString(AppConstants.storageIssuesKey),
    );
    final complaintNotifications = _decodeComplaintNotifications(
      prefs.getString(AppConstants.storageNotificationsKey),
    );
    final communityAnnouncements = _decodeCommunityAnnouncements(
      prefs.getString(AppConstants.storageAnnouncementsKey),
    );
    final tutorialCompleted =
        prefs.getBool(AppConstants.storageTutorialCompletedKey) ?? false;

    return LoadedDirectoryData(
      residents: residents,
      contacts: contacts,
      flatOwnership: flatOwnership,
      rentalHouses: rentalHouses,
      providerReviews: providerReviews,
      communityIssues: communityIssues,
      complaintNotifications: complaintNotifications,
      communityAnnouncements: communityAnnouncements,
      tutorialCompleted: tutorialCompleted,
      themeMode: themeMode,
    );
  }

  Future<void> saveTutorialCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.storageTutorialCompletedKey, completed);
  }

  Future<void> saveCommunityAnnouncements(
    List<CommunityAnnouncement> announcements,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      announcements.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageAnnouncementsKey, encoded);
  }

  Future<void> saveComplaintNotifications(
    List<ComplaintNotification> notifications,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      notifications.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageNotificationsKey, encoded);
  }

  Future<void> saveCommunityIssues(List<CommunityIssue> issues) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      issues.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageIssuesKey, encoded);
  }

  Future<void> saveProviderReviews(List<ProviderReview> reviews) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      reviews.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageProviderReviewsKey, encoded);
    await prefs.setBool(AppConstants.storageReviewsSeededKey, true);
  }

  Future<void> saveRentalHouses(List<RentalHouse> houses) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      houses.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageRentalHousesKey, encoded);
    await prefs.setBool(AppConstants.storageRentalsSeededKey, true);
  }

  Future<void> saveFlatOwnership(List<FlatOwnershipRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      records.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageFlatOwnershipKey, encoded);
    await prefs.setBool(AppConstants.storageOwnershipSeededKey, true);
  }

  Future<void> saveResidents(List<Resident> residents) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      residents.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageResidentsKey, encoded);
    await prefs.setBool(AppConstants.storageSeededKey, true);
  }

  Future<void> saveContacts(List<CommunityContact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      contacts.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(AppConstants.storageContactsKey, encoded);
    await prefs.setBool(AppConstants.storageSeededKey, true);
    await prefs.setBool(AppConstants.storageServices36SeededKey, true);
    await prefs.setBool(AppConstants.storageServiceProfilesSeededKey, true);
  }

  Future<void> saveThemeMode(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.storageThemeModeKey, themeMode.name);
  }

  String exportBundleJson({
    required List<Resident> residents,
    required List<CommunityContact> contacts,
    List<FlatOwnershipRecord> flatOwnership = const <FlatOwnershipRecord>[],
    List<RentalHouse> rentalHouses = const <RentalHouse>[],
    List<ProviderReview> providerReviews = const <ProviderReview>[],
    List<CommunityIssue> communityIssues = const <CommunityIssue>[],
    List<ComplaintNotification> complaintNotifications =
        const <ComplaintNotification>[],
    List<CommunityAnnouncement> communityAnnouncements =
        const <CommunityAnnouncement>[],
  }) {
    final payload = <String, dynamic>{
      'app': AppConstants.appName,
      'community': AppConstants.location,
      'district': AppConstants.fixedDistrict,
      'village': AppConstants.fixedVillage,
      'locationLocked': AppConstants.isLocationLocked,
      'version': AppConstants.appVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'residents': residents.map((r) => r.toJson()).toList(growable: false),
      'contacts': contacts.map((c) => c.toJson()).toList(growable: false),
      'flatOwnership':
          flatOwnership.map((o) => o.toJson()).toList(growable: false),
      'rentalHouses':
          rentalHouses.map((h) => h.toJson()).toList(growable: false),
      'providerReviews':
          providerReviews.map((r) => r.toJson()).toList(growable: false),
      'communityIssues':
          communityIssues.map((i) => i.toJson()).toList(growable: false),
      'complaintNotifications': complaintNotifications
          .map((n) => n.toJson())
          .toList(growable: false),
      'communityAnnouncements': communityAnnouncements
          .map((a) => a.toJson())
          .toList(growable: false),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  ImportResult parseImportJson(String rawJson) {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Please paste a valid JSON backup.');
    }

    final decoded = jsonDecode(trimmed);
    List<dynamic> rawResidents = const <dynamic>[];
    List<dynamic> rawContacts = const <dynamic>[];
    List<dynamic> rawOwnership = const <dynamic>[];
    List<dynamic> rawRentals = const <dynamic>[];
    List<dynamic> rawReviews = const <dynamic>[];
    List<dynamic> rawIssues = const <dynamic>[];
    List<dynamic> rawNotifications = const <dynamic>[];
    List<dynamic> rawAnnouncements = const <dynamic>[];

    if (decoded is List) {
      rawResidents = decoded;
    } else if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      if (map['residents'] is List) {
        rawResidents = map['residents'] as List<dynamic>;
      }
      if (map['contacts'] is List) {
        rawContacts = map['contacts'] as List<dynamic>;
      }
      if (map['flatOwnership'] is List) {
        rawOwnership = map['flatOwnership'] as List<dynamic>;
      }
      if (map['rentalHouses'] is List) {
        rawRentals = map['rentalHouses'] as List<dynamic>;
      }
      if (map['providerReviews'] is List) {
        rawReviews = map['providerReviews'] as List<dynamic>;
      }
      if (map['communityIssues'] is List) {
        rawIssues = map['communityIssues'] as List<dynamic>;
      }
      if (map['complaintNotifications'] is List) {
        rawNotifications = map['complaintNotifications'] as List<dynamic>;
      }
      if (map['communityAnnouncements'] is List) {
        rawAnnouncements = map['communityAnnouncements'] as List<dynamic>;
      }
      if (map['residents'] is! List &&
          map['contacts'] is! List &&
          map['flatOwnership'] is! List &&
          map['rentalHouses'] is! List &&
          map['providerReviews'] is! List &&
          map['communityIssues'] is! List &&
          map['complaintNotifications'] is! List &&
          map['communityAnnouncements'] is! List) {
        throw const FormatException(
          'JSON must contain a valid Connecta-Community backup list.',
        );
      }
    } else {
      throw const FormatException(
        'Expected a JSON object backup or a JSON array of residents.',
      );
    }

    final residents = <Resident>[];
    final contacts = <CommunityContact>[];
    final ownership = <FlatOwnershipRecord>[];
    final rentals = <RentalHouse>[];
    final reviews = <ProviderReview>[];
    final issues = <CommunityIssue>[];
    final notifications = <ComplaintNotification>[];
    final announcements = <CommunityAnnouncement>[];
    var skipped = 0;
    var normalizedLocationCount = 0;

    for (final entry in rawResidents) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = Resident.fromJson(entry);
      if (parsed != null) {
        residents.add(parsed);
      } else {
        skipped++;
      }
    }

    for (final entry in rawContacts) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = CommunityContact.fromJson(entry);
      if (parsed != null) {
        contacts.add(parsed);
      } else {
        skipped++;
      }
    }

    for (final entry in rawOwnership) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = FlatOwnershipRecord.fromJson(entry);
      if (parsed != null) {
        ownership.add(parsed);
      } else {
        skipped++;
      }
    }

    for (final entry in rawRentals) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = RentalHouse.fromJson(entry);
      if (parsed != null) {
        rentals.add(parsed);
      } else {
        skipped++;
      }
    }

    for (final entry in rawReviews) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = ProviderReview.fromJson(entry);
      if (parsed != null) {
        reviews.add(parsed);
      } else {
        skipped++;
      }
    }

    for (final entry in rawIssues) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = CommunityIssue.fromJson(entry);
      if (parsed != null) {
        issues.add(parsed);
      } else {
        skipped++;
      }
    }

    for (final entry in rawNotifications) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = ComplaintNotification.fromJson(entry);
      if (parsed != null) {
        notifications.add(parsed);
      } else {
        skipped++;
      }
    }

    for (final entry in rawAnnouncements) {
      if (entry is Map) {
        final incomingLoc = (entry['communityLocation'] ?? '').toString().trim();
        if (incomingLoc.isNotEmpty && incomingLoc != AppConstants.location) {
          normalizedLocationCount++;
        }
      }
      final parsed = CommunityAnnouncement.fromJson(entry);
      if (parsed != null) {
        announcements.add(parsed);
      } else {
        skipped++;
      }
    }

    if (residents.isEmpty &&
        contacts.isEmpty &&
        ownership.isEmpty &&
        rentals.isEmpty &&
        reviews.isEmpty &&
        issues.isEmpty &&
        notifications.isEmpty &&
        announcements.isEmpty) {
      throw const FormatException(
        'No valid directory records were found in the JSON.',
      );
    }

    return ImportResult(
      residents: residents,
      contacts: contacts,
      flatOwnership: ownership,
      rentalHouses: rentals,
      providerReviews: reviews,
      communityIssues: issues,
      complaintNotifications: notifications,
      communityAnnouncements: announcements,
      skippedCount: skipped,
      normalizedLocationCount: normalizedLocationCount,
    );
  }

  List<Resident> _decodeResidents(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <Resident>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Resident>[];
      final items = <Resident>[];
      for (final entry in decoded) {
        final resident = Resident.fromJson(entry);
        if (resident != null) items.add(resident);
      }
      return items;
    } catch (_) {
      return <Resident>[];
    }
  }

  List<CommunityContact> _decodeContacts(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <CommunityContact>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <CommunityContact>[];
      final items = <CommunityContact>[];
      for (final entry in decoded) {
        final contact = CommunityContact.fromJson(entry);
        if (contact != null) items.add(contact);
      }
      return items;
    } catch (_) {
      return <CommunityContact>[];
    }
  }

  List<FlatOwnershipRecord> _decodeFlatOwnership(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <FlatOwnershipRecord>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <FlatOwnershipRecord>[];
      final items = <FlatOwnershipRecord>[];
      for (final entry in decoded) {
        final record = FlatOwnershipRecord.fromJson(entry);
        if (record != null) items.add(record);
      }
      return items;
    } catch (_) {
      return <FlatOwnershipRecord>[];
    }
  }

  List<RentalHouse> _decodeRentalHouses(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <RentalHouse>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <RentalHouse>[];
      final items = <RentalHouse>[];
      for (final entry in decoded) {
        final house = RentalHouse.fromJson(entry);
        if (house != null) items.add(house);
      }
      return items;
    } catch (_) {
      return <RentalHouse>[];
    }
  }

  List<ProviderReview> _decodeProviderReviews(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <ProviderReview>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <ProviderReview>[];
      final items = <ProviderReview>[];
      for (final entry in decoded) {
        final review = ProviderReview.fromJson(entry);
        if (review != null) items.add(review);
      }
      return items;
    } catch (_) {
      return <ProviderReview>[];
    }
  }

  List<CommunityIssue> _decodeCommunityIssues(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <CommunityIssue>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <CommunityIssue>[];
      final items = <CommunityIssue>[];
      for (final entry in decoded) {
        final issue = CommunityIssue.fromJson(entry);
        if (issue != null) items.add(issue);
      }
      return items;
    } catch (_) {
      return <CommunityIssue>[];
    }
  }

  List<ComplaintNotification> _decodeComplaintNotifications(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <ComplaintNotification>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <ComplaintNotification>[];
      final items = <ComplaintNotification>[];
      for (final entry in decoded) {
        final note = ComplaintNotification.fromJson(entry);
        if (note != null) items.add(note);
      }
      return items;
    } catch (_) {
      return <ComplaintNotification>[];
    }
  }

  List<CommunityAnnouncement> _decodeCommunityAnnouncements(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <CommunityAnnouncement>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <CommunityAnnouncement>[];
      final items = <CommunityAnnouncement>[];
      for (final entry in decoded) {
        final ann = CommunityAnnouncement.fromJson(entry);
        if (ann != null) items.add(ann);
      }
      return items;
    } catch (_) {
      return <CommunityAnnouncement>[];
    }
  }

  ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
