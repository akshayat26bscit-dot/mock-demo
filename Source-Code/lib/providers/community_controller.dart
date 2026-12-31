import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_announcement.dart';
import '../models/community_contact.dart';
import '../models/community_directory_entry.dart';
import '../models/community_issue.dart';
import '../models/complaint_notification.dart';
import '../models/directory_filter.dart';
import '../models/flat_ownership.dart';
import '../models/provider_review.dart';
import '../models/rental_house.dart';
import '../models/resident.dart';
import '../services/directory_storage.dart';
import '../services/seed_data.dart';

class CommunityController extends ChangeNotifier {
  CommunityController({
    DirectoryStorage? storage,
    List<Resident>? initialResidents,
    List<CommunityContact>? initialContacts,
    List<FlatOwnershipRecord>? initialFlatOwnership,
    List<RentalHouse>? initialRentalHouses,
    List<ProviderReview>? initialProviderReviews,
    List<CommunityIssue>? initialIssues,
    List<ComplaintNotification>? initialNotifications,
    List<CommunityAnnouncement>? initialAnnouncements,
    bool? initialTutorialCompleted,
    ThemeMode initialThemeMode = ThemeMode.system,
  })  : _storage = storage ?? DirectoryStorage(),
        _residents = List<Resident>.from(initialResidents ?? const <Resident>[]),
        _contacts =
            List<CommunityContact>.from(initialContacts ?? const <CommunityContact>[]),
        _flatOwnership = List<FlatOwnershipRecord>.from(
          initialFlatOwnership ??
              ((initialResidents != null || initialContacts != null)
                  ? SeedData.initialFlatOwnership()
                  : const <FlatOwnershipRecord>[]),
        ),
        _rentalHouses = List<RentalHouse>.from(
          initialRentalHouses ??
              ((initialResidents != null ||
                      initialContacts != null ||
                      initialFlatOwnership != null)
                  ? SeedData.initialRentalHouses()
                  : const <RentalHouse>[]),
        ),
        _providerReviews = List<ProviderReview>.from(
          initialProviderReviews ??
              ((initialResidents != null ||
                      initialContacts != null ||
                      initialFlatOwnership != null ||
                      initialRentalHouses != null)
                  ? SeedData.initialProviderReviews()
                  : const <ProviderReview>[]),
        ),
        _issues = List<CommunityIssue>.from(
          initialIssues ?? const <CommunityIssue>[],
        ),
        _notifications = List<ComplaintNotification>.from(
          initialNotifications ?? const <ComplaintNotification>[],
        ),
        _announcements = List<CommunityAnnouncement>.from(
          initialAnnouncements ?? const <CommunityAnnouncement>[],
        ),
        _themeMode = initialThemeMode,
        _isLoaded = initialResidents != null ||
            initialContacts != null ||
            initialFlatOwnership != null ||
            initialRentalHouses != null ||
            initialProviderReviews != null ||
            initialIssues != null ||
            initialNotifications != null ||
            initialAnnouncements != null,
        _tutorialCompleted = initialTutorialCompleted ??
            (initialResidents != null ||
                initialContacts != null ||
                initialFlatOwnership != null ||
                initialRentalHouses != null ||
                initialProviderReviews != null ||
                initialIssues != null ||
                initialNotifications != null ||
                initialAnnouncements != null);

  final DirectoryStorage _storage;
  List<Resident> _residents;
  List<CommunityContact> _contacts;
  List<FlatOwnershipRecord> _flatOwnership;
  List<RentalHouse> _rentalHouses;
  List<ProviderReview> _providerReviews;
  List<CommunityIssue> _issues;
  List<ComplaintNotification> _notifications;
  List<CommunityAnnouncement> _announcements;
  bool _tutorialCompleted;
  DirectoryFilter _filter = const DirectoryFilter();
  ThemeMode _themeMode;
  bool _isLoaded;
  int _idCounter = 0;

  bool get isLoaded => _isLoaded;
  bool get tutorialCompleted => _tutorialCompleted;
  String get communityLocation => AppConstants.location;
  bool get isLocationLocked => AppConstants.isLocationLocked;
  ThemeMode get themeMode => _themeMode;
  DirectoryFilter get filter => _filter;

  List<Resident> get residents => List<Resident>.unmodifiable(_residents);
  List<CommunityContact> get contacts =>
      List<CommunityContact>.unmodifiable(_contacts);
  List<FlatOwnershipRecord> get flatOwnership =>
      List<FlatOwnershipRecord>.unmodifiable(_flatOwnership);
  List<RentalHouse> get rentalHouses =>
      List<RentalHouse>.unmodifiable(
        List<RentalHouse>.from(_rentalHouses)
          ..sort((a, b) => a.houseNumber.compareTo(b.houseNumber)),
      );

  int get occupiedRentalCount => _rentalHouses.where((h) => h.isOccupied).length;
  int get vacantRentalCount => _rentalHouses.where((h) => h.isVacant).length;
  int get enteredRentalFamiliesCount =>
      _rentalHouses.where((h) => h.isOccupied && h.hasFamilyDetails).length;

  List<CommunityDirectoryEntry> get officialDirectoryEntries =>
      CommunityDirectoryEntry.buildOfficialDirectory(
        ownershipRecords: _flatOwnership,
        rentalHouses: _rentalHouses,
      );

  int get officialOwnerEntriesCount =>
      _flatOwnership.where((r) => r.isSold).length;

  int get officialRentalEntriesCount =>
      _rentalHouses.where((h) => h.isOccupied).length;

  int get enteredOfficialEntriesCount =>
      officialDirectoryEntries.where((e) => e.hasActualDetails).length;

  List<ProviderReview> get providerReviews =>
      List<ProviderReview>.unmodifiable(_providerReviews);

  List<CommunityIssue> get issues {
    final sorted = List<CommunityIssue>.from(_issues)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<CommunityIssue>.unmodifiable(sorted);
  }

  int get submittedIssuesCount =>
      _issues.where((i) => i.status == IssueStatus.submitted).length;
  int get openIssuesCount => submittedIssuesCount;
  int get underReviewIssuesCount =>
      _issues.where((i) => i.status == IssueStatus.underReview).length;
  int get providerAssignedIssuesCount =>
      _issues.where((i) => i.status == IssueStatus.providerAssigned).length;
  int get inProgressIssuesCount =>
      _issues.where((i) => i.status == IssueStatus.inProgress).length;
  int get resolvedIssuesCount =>
      _issues.where((i) => i.status == IssueStatus.resolved).length;
  int get activeIssuesCount =>
      _issues.where((i) => i.status != IssueStatus.resolved).length;
  int get urgentIssuesCount => _issues
      .where(
        (i) =>
            i.status != IssueStatus.resolved &&
            i.priority == IssuePriority.urgent,
      )
      .length;
  int get unassignedIssuesCount => _issues
      .where((i) => i.status != IssueStatus.resolved && !i.isAssigned)
      .length;

  List<ComplaintNotification> get complaintNotifications {
    final sorted = _notifications
        .where((n) => !n.isResidentNotification)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<ComplaintNotification>.unmodifiable(sorted);
  }

  int get unreadComplaintNotificationsCount => _notifications
      .where((n) => !n.isResidentNotification && !n.isRead)
      .length;

  List<ComplaintNotification> residentNotificationsFor(String userId) {
    final target = userId.trim();
    if (target.isEmpty) return const <ComplaintNotification>[];
    final sorted = _notifications
        .where((n) => n.recipientUserId == target)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<ComplaintNotification>.unmodifiable(sorted);
  }

  int unreadResidentNotificationsCount(String userId) {
    final target = userId.trim();
    if (target.isEmpty) return 0;
    return _notifications
        .where((n) => n.recipientUserId == target && !n.isRead)
        .length;
  }

  CommunityIssue? issueById(String id) {
    for (final issue in _issues) {
      if (issue.id == id) return issue;
    }
    return null;
  }

  CommunityIssue? issueByComplaintId(String rawComplaintId) {
    final normalized = rawComplaintId.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    for (final issue in _issues) {
      if (issue.displayComplaintId.toUpperCase() == normalized) return issue;
    }
    return null;
  }

  List<CommunityIssue> issuesByReporter(String userId) {
    final target = userId.trim();
    if (target.isEmpty) return const <CommunityIssue>[];
    final list = _issues.where((i) => i.reporterUserId == target).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<CommunityIssue>.unmodifiable(list);
  }

  List<CommunityAnnouncement> get announcements {
    final sorted = List<CommunityAnnouncement>.from(_announcements)
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    return List<CommunityAnnouncement>.unmodifiable(sorted);
  }

  int get pinnedAnnouncementsCount =>
      _announcements.where((a) => a.isPinned).length;

  String generateAnnouncementId() {
    _idCounter++;
    return 'ann-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  String generateIssueId() {
    _idCounter++;
    return 'iss-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  String generateComplaintId({DateTime? now}) {
    final year = (now ?? DateTime.now()).year;
    final prefix = 'CMP-$year-';
    final existingIds = <String>{
      for (final i in _issues)
        if (i.complaintId.isNotEmpty) i.complaintId,
      for (final n in _notifications)
        if (n.complaintId.isNotEmpty) n.complaintId,
    };

    var maxSeq = 0;
    for (final cid in existingIds) {
      if (!cid.startsWith(prefix)) continue;
      final parsed = int.tryParse(cid.substring(prefix.length));
      if (parsed != null && parsed > maxSeq) maxSeq = parsed;
    }

    var nextSeq = maxSeq + 1;
    var candidate = '$prefix${nextSeq.toString().padLeft(4, '0')}';
    while (existingIds.contains(candidate)) {
      nextSeq++;
      candidate = '$prefix${nextSeq.toString().padLeft(4, '0')}';
    }
    return candidate;
  }

  List<CommunityContact> suggestedProvidersForIssue(IssueCategory category) {
    final preferredCategories = <String>{
      switch (category) {
        IssueCategory.plumbing => 'Plumbing',
        IssueCategory.electrical => 'Electrical',
        IssueCategory.waterSupply => 'Water Supply',
        IssueCategory.cleaning => 'Cleaning',
        IssueCategory.security => 'Security',
        IssueCategory.buildingMaintenance => 'General Maintenance',
        IssueCategory.road => 'General Maintenance',
        IssueCategory.other => 'General Maintenance',
      },
      if (category == IssueCategory.buildingMaintenance) 'Carpentry',
    };

    final list = List<CommunityContact>.from(_contacts);
    list.sort((a, b) {
      final aPref = preferredCategories.contains(a.category);
      final bPref = preferredCategories.contains(b.category);
      if (aPref != bPref) return aPref ? -1 : 1;
      final catCmp = a.category.compareTo(b.category);
      if (catCmp != 0) return catCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  List<ProviderReview> reviewsForProvider(String providerId) {
    final items = _providerReviews
        .where((r) => r.providerId == providerId)
        .toList();
    items.sort((a, b) {
      if (a.isSampleData != b.isSampleData) {
        return a.isSampleData ? 1 : -1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return items;
  }

  ProviderRatingSummary ratingSummaryForProvider(String providerId) {
    return ProviderRatingSummary.compute(reviewsForProvider(providerId));
  }

  ProviderReview? userReviewForProvider(String providerId, String userId) {
    for (final review in _providerReviews) {
      if (review.providerId == providerId &&
          !review.isSampleData &&
          review.authorUserId == userId) {
        return review;
      }
    }
    return null;
  }

  RentalHouse? rentalHouseByCode(String code) {
    final target = code.trim().toUpperCase();
    for (final house in _rentalHouses) {
      if (house.houseCode.toUpperCase() == target) return house;
    }
    return null;
  }

  FlatOwnershipRecord? ownershipForUnit(String unitCode) {
    final target = unitCode.trim().toUpperCase();
    for (final record in _flatOwnership) {
      if (record.unitCode.toUpperCase() == target) return record;
    }
    return null;
  }

  List<FlatOwnershipRecord> ownershipForBuilding(String buildingCode) {
    final target = buildingCode.trim().toUpperCase();
    return _flatOwnership
        .where((r) => r.buildingCode.toUpperCase() == target)
        .toList()
      ..sort((a, b) => a.flatNumber.compareTo(b.flatNumber));
  }

  int soldCountForBuilding(String buildingCode) {
    return ownershipForBuilding(buildingCode).where((r) => r.isSold).length;
  }

  int unsoldCountForBuilding(String buildingCode) {
    return ownershipForBuilding(buildingCode).where((r) => r.isUnsold).length;
  }

  int enteredOwnersCountForBuilding(String buildingCode) {
    return ownershipForBuilding(buildingCode)
        .where((r) => r.isSold && r.hasOwnerDetails)
        .length;
  }

  bool isBuildingOwnershipConfigured(String buildingCode) {
    return ownershipForBuilding(buildingCode).any((r) => r.isConfigured);
  }

  int get totalResidents => _residents.length;
  int get totalHouseholds =>
      _residents.map((r) => '${r.block}|${r.doorNumber.toUpperCase()}').toSet().length;
  int get totalPeopleCount =>
      _residents.fold<int>(0, (sum, r) => sum + r.familyCount);
  int get verifiedCount => _residents.where((r) => r.isVerified).length;
  int get activeCount => _residents.where((r) => r.isActive).length;
  int get ownerCount => _residents.where((r) => r.residencyType == 'Owner').length;
  int get tenantCount => _residents.where((r) => r.residencyType == 'Tenant').length;
  int get committeeCount => _residents.where((r) => r.isCommitteeMember).length;
  int get favoriteCount => _residents.where((r) => r.isFavorite).length;
  int get emergencyContactCount => _contacts.where((c) => c.isEmergency).length;

  List<String> get availableBlocks {
    final blocks = <String>{...AppConstants.blocks};
    for (final resident in _residents) {
      blocks.add(resident.block);
    }
    return blocks.toList()..sort();
  }

  Map<String, int> get blockCounts {
    final counts = <String, int>{};
    for (final block in availableBlocks) {
      counts[block] = 0;
    }
    for (final resident in _residents) {
      counts[resident.block] = (counts[resident.block] ?? 0) + 1;
    }
    return counts;
  }

  List<Resident> get recentlyUpdatedResidents {
    final sorted = List<Resident>.from(_residents)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted.take(5).toList(growable: false);
  }

  List<Resident> get favoriteResidents {
    final sorted = _residents.where((r) => r.isFavorite).toList()
      ..sort((a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
    return sorted;
  }

  List<Resident> get filteredResidents {
    final matches = _residents.where((resident) {
      if (_filter.block != null && resident.block != _filter.block) {
        return false;
      }
      if (_filter.residencyType != null &&
          resident.residencyType != _filter.residencyType) {
        return false;
      }
      if (_filter.role != null && resident.role != _filter.role) {
        return false;
      }
      if (_filter.bloodGroup != null &&
          resident.bloodGroup != _filter.bloodGroup) {
        return false;
      }
      if (_filter.verifiedOnly && !resident.isVerified) {
        return false;
      }
      if (_filter.favoritesOnly && !resident.isFavorite) {
        return false;
      }
      if (_filter.committeeOnly && !resident.isCommitteeMember) {
        return false;
      }
      if (_filter.activeOnly && !resident.isActive) {
        return false;
      }
      return resident.matchesQuery(_filter.query);
    }).toList();

    switch (_filter.sortBy) {
      case DirectorySortOption.nameAsc:
        matches.sort(
          (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
        );
      case DirectorySortOption.nameDesc:
        matches.sort(
          (a, b) => b.fullName.toLowerCase().compareTo(a.fullName.toLowerCase()),
        );
      case DirectorySortOption.unitAsc:
        matches.sort((a, b) {
          final blockCmp = a.block.toLowerCase().compareTo(b.block.toLowerCase());
          if (blockCmp != 0) return blockCmp;
          return a.doorNumber.toLowerCase().compareTo(b.doorNumber.toLowerCase());
        });
      case DirectorySortOption.recentFirst:
        matches.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }

    return matches;
  }

  Resident? residentById(String id) {
    for (final resident in _residents) {
      if (resident.id == id) return resident;
    }
    return null;
  }

  CommunityContact? contactById(String id) {
    for (final contact in _contacts) {
      if (contact.id == id) return contact;
    }
    return null;
  }

  List<CommunityContact> filteredContacts({
    String query = '',
    String? category,
  }) {
    final result = _contacts.where((contact) {
      if (category != null && category != 'All' && contact.category != category) {
        return false;
      }
      return contact.matchesQuery(query);
    }).toList();

    result.sort((a, b) {
      if (a.isEmergency != b.isEmergency) {
        return a.isEmergency ? -1 : 1;
      }
      final catCmp = a.category.compareTo(b.category);
      if (catCmp != 0) return catCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return result;
  }

  Future<void> initialize() async {
    final loaded = await _storage.load();
    _residents = loaded.residents;
    _contacts = loaded.contacts;
    _flatOwnership = loaded.flatOwnership;
    _rentalHouses = loaded.rentalHouses;
    _providerReviews = loaded.providerReviews;
    _issues = loaded.communityIssues;
    _notifications = loaded.complaintNotifications;
    _announcements = loaded.communityAnnouncements;
    _tutorialCompleted = loaded.tutorialCompleted;
    _themeMode = loaded.themeMode;
    _isLoaded = true;
    notifyListeners();
  }

  String generateResidentId() {
    _idCounter++;
    return 'res-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  String generateContactId() {
    _idCounter++;
    return 'cnt-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  void updateSearchQuery(String query) {
    if (_filter.query == query) return;
    _filter = _filter.copyWith(query: query);
    notifyListeners();
  }

  void updateFilter(DirectoryFilter nextFilter) {
    _filter = nextFilter;
    notifyListeners();
  }

  void filterByBlock(String? block) {
    _filter = block == null
        ? _filter.copyWith(clearBlock: true)
        : _filter.copyWith(block: block);
    notifyListeners();
  }

  void toggleVerifiedFilter() {
    _filter = _filter.copyWith(verifiedOnly: !_filter.verifiedOnly);
    notifyListeners();
  }

  void toggleFavoritesFilter() {
    _filter = _filter.copyWith(favoritesOnly: !_filter.favoritesOnly);
    notifyListeners();
  }

  void toggleCommitteeFilter() {
    _filter = _filter.copyWith(committeeOnly: !_filter.committeeOnly);
    notifyListeners();
  }

  void toggleGroupByBlock() {
    _filter = _filter.copyWith(groupByBlock: !_filter.groupByBlock);
    notifyListeners();
  }

  void clearFilters() {
    _filter = _filter.clearFacets();
    notifyListeners();
  }

  Future<void> addResident(Resident resident) async {
    _residents.add(resident.copyWith(updatedAt: DateTime.now()));
    notifyListeners();
    await _storage.saveResidents(_residents);
  }

  Future<void> updateResident(Resident updated) async {
    final index = _residents.indexWhere((r) => r.id == updated.id);
    if (index == -1) return;
    _residents[index] = updated.copyWith(updatedAt: DateTime.now());
    notifyListeners();
    await _storage.saveResidents(_residents);
  }

  Future<Resident?> deleteResident(String id) async {
    final index = _residents.indexWhere((r) => r.id == id);
    if (index == -1) return null;
    final removed = _residents.removeAt(index);
    notifyListeners();
    await _storage.saveResidents(_residents);
    return removed;
  }

  Future<void> restoreResident(Resident resident) async {
    final exists = _residents.any((r) => r.id == resident.id);
    if (exists) return;
    _residents.add(resident);
    notifyListeners();
    await _storage.saveResidents(_residents);
  }

  Future<void> toggleFavorite(String id) async {
    final index = _residents.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final current = _residents[index];
    _residents[index] = current.copyWith(isFavorite: !current.isFavorite);
    notifyListeners();
    await _storage.saveResidents(_residents);
  }

  Future<void> toggleVerified(String id) async {
    final index = _residents.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final current = _residents[index];
    _residents[index] = current.copyWith(
      isVerified: !current.isVerified,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _storage.saveResidents(_residents);
  }

  Future<void> toggleActive(String id) async {
    final index = _residents.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final current = _residents[index];
    _residents[index] = current.copyWith(
      isActive: !current.isActive,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _storage.saveResidents(_residents);
  }

  Future<void> addContact(CommunityContact contact) async {
    _contacts.add(contact);
    notifyListeners();
    await _storage.saveContacts(_contacts);
  }

  Future<void> updateContact(CommunityContact updated) async {
    final index = _contacts.indexWhere((c) => c.id == updated.id);
    if (index == -1) return;
    _contacts[index] = updated;
    notifyListeners();
    await _storage.saveContacts(_contacts);
  }

  Future<CommunityContact?> deleteContact(String id) async {
    final index = _contacts.indexWhere((c) => c.id == id);
    if (index == -1) return null;
    final removed = _contacts.removeAt(index);
    notifyListeners();
    await _storage.saveContacts(_contacts);
    return removed;
  }

  Future<void> saveFlatOwnership(FlatOwnershipRecord record) async {
    final normalized = record.copyWith(updatedAt: DateTime.now());
    final index = _flatOwnership.indexWhere(
      (item) => item.unitCode.toUpperCase() == normalized.unitCode.toUpperCase(),
    );
    if (index == -1) {
      _flatOwnership.add(normalized);
    } else {
      _flatOwnership[index] = normalized;
    }
    notifyListeners();
    await _storage.saveFlatOwnership(_flatOwnership);
  }

  Future<void> clearOwnerDetails(
    String unitCode, {
    FlatSaleStatus nextStatus = FlatSaleStatus.sold,
  }) async {
    final existing = ownershipForUnit(unitCode);
    if (existing == null) return;
    final cleared = FlatOwnershipRecord(
      unitCode: existing.unitCode,
      buildingCode: existing.buildingCode,
      flatNumber: existing.flatNumber,
      status: nextStatus,
      updatedAt: DateTime.now(),
    );
    await saveFlatOwnership(cleared);
  }

  Future<void> saveRentalHouse(RentalHouse house) async {
    final normalized = house.copyWith(updatedAt: DateTime.now());
    final index = _rentalHouses.indexWhere(
      (item) => item.houseCode.toUpperCase() == normalized.houseCode.toUpperCase(),
    );
    if (index == -1) {
      _rentalHouses.add(normalized);
    } else {
      _rentalHouses[index] = normalized;
    }
    notifyListeners();
    await _storage.saveRentalHouses(_rentalHouses);
  }

  Future<void> clearRentalFamily(
    String houseCode, {
    RentalHouseStatus nextStatus = RentalHouseStatus.vacant,
  }) async {
    final existing = rentalHouseByCode(houseCode);
    if (existing == null) return;
    await saveRentalHouse(
      RentalHouse(
        houseCode: existing.houseCode,
        houseNumber: existing.houseNumber,
        status: nextStatus,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> submitProviderReview({
    required String providerId,
    required String authorUserId,
    required String authorName,
    required int rating,
    String comment = '',
  }) async {
    final now = DateTime.now();
    final safeRating = rating.clamp(1, 5);
    final existingIdx = _providerReviews.indexWhere(
      (r) =>
          r.providerId == providerId &&
          !r.isSampleData &&
          r.authorUserId == authorUserId,
    );

    if (existingIdx == -1) {
      _idCounter++;
      _providerReviews.add(
        ProviderReview(
          id: 'rev-${now.microsecondsSinceEpoch}-$_idCounter',
          providerId: providerId,
          authorUserId: authorUserId,
          authorName: authorName.trim(),
          rating: safeRating,
          comment: comment.trim(),
          createdAt: now,
          updatedAt: now,
          isSampleData: false,
        ),
      );
    } else {
      _providerReviews[existingIdx] = _providerReviews[existingIdx].copyWith(
        rating: safeRating,
        comment: comment.trim(),
        updatedAt: now,
        isSampleData: false,
      );
    }
    notifyListeners();
    await _storage.saveProviderReviews(_providerReviews);
  }

  Future<ProviderReview?> deleteProviderReview(String reviewId) async {
    final index = _providerReviews.indexWhere((r) => r.id == reviewId);
    if (index == -1) return null;
    final removed = _providerReviews.removeAt(index);
    notifyListeners();
    await _storage.saveProviderReviews(_providerReviews);
    return removed;
  }

  Future<CommunityIssue> reportIssue(
    CommunityIssue issue, {
    bool createNotification = true,
  }) async {
    final now = DateTime.now();
    final existingIds = _issues.map((i) => i.complaintId).toSet();
    final uniqueComplaintId = issue.hasComplaintId &&
            !existingIds.contains(issue.complaintId.trim())
        ? issue.complaintId.trim()
        : generateComplaintId(now: issue.createdAt);

    final initialHistory = issue.statusHistory.isNotEmpty
        ? issue.statusHistory
        : <ComplaintStatusEvent>[
            ComplaintStatusEvent(
              status: issue.status,
              timestamp: issue.createdAt,
              updatedBy: issue.reporterName,
              note: 'Complaint submitted with ID $uniqueComplaintId',
            ),
          ];

    final saved = issue.copyWith(
      complaintId: uniqueComplaintId,
      statusHistory: initialHistory,
    );
    _issues.add(saved);

    if (createNotification) {
      _idCounter++;
      _notifications.add(
        ComplaintNotification(
          id: 'ntf-${now.microsecondsSinceEpoch}-$_idCounter',
          complaintId: uniqueComplaintId,
          issueId: saved.id,
          title: 'New Complaint: $uniqueComplaintId',
          message:
              '${saved.title} · ${saved.category.label} (${saved.priority.label}) reported by ${saved.reporterName}',
          createdAt: now,
          isRead: false,
        ),
      );
    }

    notifyListeners();
    await _storage.saveCommunityIssues(_issues);
    if (createNotification) {
      await _storage.saveComplaintNotifications(_notifications);
    }
    return saved;
  }

  Future<void> reviewAndAssignIssue({
    required String issueId,
    required IssueStatus status,
    required String reviewerName,
    CommunityContact? assignedProvider,
    bool clearAssignment = false,
    String? adminNote,
  }) async {
    final index = _issues.indexWhere((i) => i.id == issueId);
    if (index == -1) return;
    final now = DateTime.now();
    final current = _issues[index];

    final isAssigningNewProvider = assignedProvider != null &&
        assignedProvider.id != current.assignedProviderId;

    final effectiveStatus = assignedProvider != null &&
            (status == IssueStatus.submitted ||
                status == IssueStatus.underReview) &&
            (current.status == IssueStatus.submitted ||
                current.status == IssueStatus.underReview)
        ? IssueStatus.providerAssigned
        : status;

    final statusChanged = effectiveStatus != current.status;
    final trimmedNote = adminNote != null ? adminNote.trim() : current.adminNote;

    final updatedHistory = List<ComplaintStatusEvent>.from(
      current.effectiveHistory,
    );
    if (statusChanged || isAssigningNewProvider) {
      final eventNoteParts = <String>[
        if (assignedProvider != null && isAssigningNewProvider)
          'Assigned to ${assignedProvider.name} (${assignedProvider.category})',
        if (adminNote != null && adminNote.trim().isNotEmpty) adminNote.trim(),
      ];
      updatedHistory.add(
        ComplaintStatusEvent(
          status: effectiveStatus,
          timestamp: now,
          updatedBy: reviewerName.trim(),
          note: eventNoteParts.join(' · '),
        ),
      );
    }

    final saved = current.copyWith(
      status: effectiveStatus,
      adminNote: trimmedNote,
      assignedProviderId: assignedProvider?.id,
      assignedProviderName: assignedProvider?.name,
      assignedProviderCategory: assignedProvider?.category,
      assignedAt: assignedProvider != null ? now : current.assignedAt,
      clearAssignment: clearAssignment,
      reviewedBy: reviewerName.trim(),
      reviewedAt: now,
      statusHistory: updatedHistory,
      updatedAt: now,
    );
    _issues[index] = saved;

    // Mark coordinator broadcast alerts for this complaint as read.
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].issueId == issueId &&
          !_notifications[i].isResidentNotification &&
          !_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }

    // Notify the resident who submitted the complaint whenever status changes
    // or a provider is newly assigned.
    if ((statusChanged || isAssigningNewProvider) &&
        current.reporterUserId.trim().isNotEmpty) {
      _idCounter++;
      final providerText = assignedProvider != null
          ? ' · Provider: ${assignedProvider.name}'
          : '';
      _notifications.add(
        ComplaintNotification(
          id: 'ntf-${now.microsecondsSinceEpoch}-$_idCounter',
          complaintId: saved.displayComplaintId,
          issueId: saved.id,
          recipientUserId: current.reporterUserId,
          title: 'Status Update: ${saved.displayComplaintId}',
          message:
              '${saved.title} is now ${effectiveStatus.label}$providerText',
          createdAt: now,
          isRead: false,
        ),
      );
    }

    notifyListeners();
    await _storage.saveCommunityIssues(_issues);
    await _storage.saveComplaintNotifications(_notifications);
  }

  Future<void> markNotificationRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
    await _storage.saveComplaintNotifications(_notifications);
  }

  Future<void> markAllNotificationsRead() async {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isResidentNotification &&
          !_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (!changed) return;
    notifyListeners();
    await _storage.saveComplaintNotifications(_notifications);
  }

  Future<void> markAllResidentNotificationsRead(String userId) async {
    final target = userId.trim();
    if (target.isEmpty) return;
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].recipientUserId == target &&
          !_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (!changed) return;
    notifyListeners();
    await _storage.saveComplaintNotifications(_notifications);
  }

  Future<void> updateIssueStatus({
    required String issueId,
    required IssueStatus status,
    String? adminNote,
    String updatedBy = 'Administrator',
  }) async {
    final index = _issues.indexWhere((i) => i.id == issueId);
    if (index == -1) return;
    final now = DateTime.now();
    final current = _issues[index];
    final statusChanged = status != current.status;
    final nextHistory = List<ComplaintStatusEvent>.from(
      current.effectiveHistory,
    );
    if (statusChanged) {
      nextHistory.add(
        ComplaintStatusEvent(
          status: status,
          timestamp: now,
          updatedBy: updatedBy.trim(),
          note: (adminNote ?? '').trim(),
        ),
      );
    }
    final saved = current.copyWith(
      status: status,
      adminNote: adminNote != null ? adminNote.trim() : current.adminNote,
      statusHistory: nextHistory,
      updatedAt: now,
    );
    _issues[index] = saved;

    if (statusChanged && current.reporterUserId.trim().isNotEmpty) {
      _idCounter++;
      _notifications.add(
        ComplaintNotification(
          id: 'ntf-${now.microsecondsSinceEpoch}-$_idCounter',
          complaintId: saved.displayComplaintId,
          issueId: saved.id,
          recipientUserId: current.reporterUserId,
          title: 'Status Update: ${saved.displayComplaintId}',
          message: '${saved.title} is now ${status.label}',
          createdAt: now,
          isRead: false,
        ),
      );
    }

    notifyListeners();
    await _storage.saveCommunityIssues(_issues);
    await _storage.saveComplaintNotifications(_notifications);
  }

  Future<CommunityIssue?> deleteIssue(String issueId) async {
    final index = _issues.indexWhere((i) => i.id == issueId);
    if (index == -1) return null;
    final removed = _issues.removeAt(index);
    notifyListeners();
    await _storage.saveCommunityIssues(_issues);
    return removed;
  }

  Future<void> publishAnnouncement(CommunityAnnouncement announcement) async {
    _announcements.add(announcement);
    notifyListeners();
    await _storage.saveCommunityAnnouncements(_announcements);
  }

  Future<void> updateAnnouncement(CommunityAnnouncement updated) async {
    final index = _announcements.indexWhere((a) => a.id == updated.id);
    if (index == -1) return;
    _announcements[index] = updated.copyWith(updatedAt: DateTime.now());
    notifyListeners();
    await _storage.saveCommunityAnnouncements(_announcements);
  }

  Future<CommunityAnnouncement?> deleteAnnouncement(String id) async {
    final index = _announcements.indexWhere((a) => a.id == id);
    if (index == -1) return null;
    final removed = _announcements.removeAt(index);
    notifyListeners();
    await _storage.saveCommunityAnnouncements(_announcements);
    return removed;
  }

  Future<void> completeTutorial() async {
    if (_tutorialCompleted) return;
    _tutorialCompleted = true;
    notifyListeners();
    await _storage.saveTutorialCompleted(true);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  String exportBackupJson() {
    return _storage.exportBundleJson(
      residents: _residents,
      contacts: _contacts,
      flatOwnership: _flatOwnership,
      rentalHouses: _rentalHouses,
      providerReviews: _providerReviews,
      communityIssues: _issues,
      complaintNotifications: _notifications,
      communityAnnouncements: _announcements,
    );
  }

  Future<ImportResult> importBackupJson(
    String rawJson, {
    bool replaceExisting = false,
  }) async {
    final parsed = _storage.parseImportJson(rawJson);

    if (replaceExisting) {
      if (parsed.residents.isNotEmpty) {
        _residents = List<Resident>.from(parsed.residents);
      }
      if (parsed.contacts.isNotEmpty) {
        _contacts = List<CommunityContact>.from(parsed.contacts);
      }
      if (parsed.flatOwnership.isNotEmpty) {
        _flatOwnership = List<FlatOwnershipRecord>.from(parsed.flatOwnership);
      }
      if (parsed.rentalHouses.isNotEmpty) {
        _rentalHouses = List<RentalHouse>.from(parsed.rentalHouses);
      }
      if (parsed.providerReviews.isNotEmpty) {
        _providerReviews = List<ProviderReview>.from(parsed.providerReviews);
      }
      if (parsed.communityIssues.isNotEmpty) {
        _issues = List<CommunityIssue>.from(parsed.communityIssues);
      }
      if (parsed.complaintNotifications.isNotEmpty) {
        _notifications =
            List<ComplaintNotification>.from(parsed.complaintNotifications);
      }
      if (parsed.communityAnnouncements.isNotEmpty) {
        _announcements =
            List<CommunityAnnouncement>.from(parsed.communityAnnouncements);
      }
    } else {
      for (final incoming in parsed.residents) {
        final existingIdx = _residents.indexWhere((r) => r.id == incoming.id);
        if (existingIdx == -1) {
          _residents.add(incoming);
        } else {
          _residents[existingIdx] = incoming;
        }
      }
      for (final incoming in parsed.contacts) {
        final existingIdx = _contacts.indexWhere((c) => c.id == incoming.id);
        if (existingIdx == -1) {
          _contacts.add(incoming);
        } else {
          _contacts[existingIdx] = incoming;
        }
      }
      for (final incoming in parsed.flatOwnership) {
        final existingIdx = _flatOwnership.indexWhere(
          (o) => o.unitCode.toUpperCase() == incoming.unitCode.toUpperCase(),
        );
        if (existingIdx == -1) {
          _flatOwnership.add(incoming);
        } else {
          _flatOwnership[existingIdx] = incoming;
        }
      }
      for (final incoming in parsed.rentalHouses) {
        final existingIdx = _rentalHouses.indexWhere(
          (h) => h.houseCode.toUpperCase() == incoming.houseCode.toUpperCase(),
        );
        if (existingIdx == -1) {
          _rentalHouses.add(incoming);
        } else {
          _rentalHouses[existingIdx] = incoming;
        }
      }
      for (final incoming in parsed.providerReviews) {
        final existingIdx =
            _providerReviews.indexWhere((r) => r.id == incoming.id);
        if (existingIdx == -1) {
          _providerReviews.add(incoming);
        } else {
          _providerReviews[existingIdx] = incoming;
        }
      }
      for (final incoming in parsed.communityIssues) {
        final existingIdx = _issues.indexWhere((i) => i.id == incoming.id);
        if (existingIdx == -1) {
          _issues.add(incoming);
        } else {
          _issues[existingIdx] = incoming;
        }
      }
      for (final incoming in parsed.complaintNotifications) {
        final existingIdx =
            _notifications.indexWhere((n) => n.id == incoming.id);
        if (existingIdx == -1) {
          _notifications.add(incoming);
        } else {
          _notifications[existingIdx] = incoming;
        }
      }
      for (final incoming in parsed.communityAnnouncements) {
        final existingIdx =
            _announcements.indexWhere((a) => a.id == incoming.id);
        if (existingIdx == -1) {
          _announcements.add(incoming);
        } else {
          _announcements[existingIdx] = incoming;
        }
      }
    }

    notifyListeners();
    await _storage.saveResidents(_residents);
    await _storage.saveContacts(_contacts);
    await _storage.saveFlatOwnership(_flatOwnership);
    await _storage.saveRentalHouses(_rentalHouses);
    await _storage.saveProviderReviews(_providerReviews);
    await _storage.saveCommunityIssues(_issues);
    await _storage.saveComplaintNotifications(_notifications);
    await _storage.saveCommunityAnnouncements(_announcements);
    return parsed;
  }

  Future<void> resetSampleData() async {
    _residents = SeedData.initialResidents();
    _contacts = SeedData.initialContacts();
    _flatOwnership = SeedData.initialFlatOwnership();
    _rentalHouses = SeedData.initialRentalHouses();
    _providerReviews = SeedData.initialProviderReviews();
    _issues = <CommunityIssue>[];
    _notifications = <ComplaintNotification>[];
    _announcements = <CommunityAnnouncement>[];
    _filter = const DirectoryFilter();
    notifyListeners();
    await _storage.saveResidents(_residents);
    await _storage.saveContacts(_contacts);
    await _storage.saveFlatOwnership(_flatOwnership);
    await _storage.saveRentalHouses(_rentalHouses);
    await _storage.saveProviderReviews(_providerReviews);
    await _storage.saveCommunityIssues(_issues);
    await _storage.saveComplaintNotifications(_notifications);
    await _storage.saveCommunityAnnouncements(_announcements);
  }
}
