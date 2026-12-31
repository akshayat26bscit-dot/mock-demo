import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../models/resident.dart';
import 'seed_data.dart';

class LoadedDirectoryData {
  const LoadedDirectoryData({
    required this.residents,
    required this.contacts,
    required this.themeMode,
  });

  final List<Resident> residents;
  final List<CommunityContact> contacts;
  final ThemeMode themeMode;
}

class ImportResult {
  const ImportResult({
    required this.residents,
    required this.contacts,
    required this.skippedCount,
    this.normalizedLocationCount = 0,
  });

  final List<Resident> residents;
  final List<CommunityContact> contacts;
  final int skippedCount;
  final int normalizedLocationCount;
}

class DirectoryStorage {
  Future<LoadedDirectoryData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final isSeeded = prefs.getBool(AppConstants.storageSeededKey) ?? false;

    List<Resident> residents;
    List<CommunityContact> contacts;

    if (!isSeeded) {
      residents = SeedData.initialResidents();
      contacts = SeedData.initialContacts();
      await saveResidents(residents);
      await saveContacts(contacts);
      await prefs.setBool(AppConstants.storageSeededKey, true);
    } else {
      residents = _decodeResidents(
        prefs.getString(AppConstants.storageResidentsKey),
      );
      contacts = _decodeContacts(
        prefs.getString(AppConstants.storageContactsKey),
      );
    }

    final rawTheme = prefs.getString(AppConstants.storageThemeModeKey);
    final themeMode = _parseThemeMode(rawTheme);

    return LoadedDirectoryData(
      residents: residents,
      contacts: contacts,
      themeMode: themeMode,
    );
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
  }

  Future<void> saveThemeMode(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.storageThemeModeKey, themeMode.name);
  }

  String exportBundleJson({
    required List<Resident> residents,
    required List<CommunityContact> contacts,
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
      if (map['residents'] is! List && map['contacts'] is! List) {
        throw const FormatException(
          'JSON must contain a "residents" or "contacts" list.',
        );
      }
    } else {
      throw const FormatException(
        'Expected a JSON object backup or a JSON array of residents.',
      );
    }

    final residents = <Resident>[];
    final contacts = <CommunityContact>[];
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

    if (residents.isEmpty && contacts.isEmpty) {
      throw const FormatException(
        'No valid resident or contact records were found in the JSON.',
      );
    }

    return ImportResult(
      residents: residents,
      contacts: contacts,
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
