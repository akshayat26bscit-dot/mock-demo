import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';

enum AnnouncementCategory {
  waterInterruption(
    'water_interruption',
    'Water Interruption',
    Icons.water_drop_rounded,
    AppTheme.skyAccent,
  ),
  electricityUpdate(
    'electricity_update',
    'Electricity Update',
    Icons.bolt_rounded,
    AppTheme.pinnedAmber,
  ),
  cleaningSchedule(
    'cleaning_schedule',
    'Cleaning Schedule',
    Icons.cleaning_services_rounded,
    AppTheme.verifiedGreen,
  ),
  maintenanceNotice(
    'maintenance_notice',
    'Maintenance Notice',
    Icons.home_repair_service_rounded,
    AppTheme.oceanBlue,
  ),
  communityMeeting(
    'community_meeting',
    'Community Meeting',
    Icons.groups_rounded,
    Color(0xFF7C3AED),
  ),
  otherImportant(
    'other_important',
    'Other Important Info',
    Icons.campaign_rounded,
    AppTheme.seed,
  );

  const AnnouncementCategory(
    this.key,
    this.label,
    this.icon,
    this.color,
  );

  final String key;
  final String label;
  final IconData icon;
  final Color color;

  static AnnouncementCategory fromKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final cat in AnnouncementCategory.values) {
      if (cat.key == normalized || cat.label.toLowerCase() == normalized) {
        return cat;
      }
    }
    return AnnouncementCategory.otherImportant;
  }
}

class CommunityAnnouncement {
  const CommunityAnnouncement({
    required this.id,
    required this.title,
    required this.category,
    required this.message,
    required this.authorName,
    required this.createdAt,
    required this.updatedAt,
    this.effectiveDate = '',
    this.isPinned = false,
  }) : communityLocation = AppConstants.location;

  final String id;
  final String title;
  final AnnouncementCategory category;
  final String message;
  final String effectiveDate;
  final String authorName;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String communityLocation;

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    final haystack = <String>[
      title,
      category.label,
      message,
      effectiveDate,
      authorName,
      communityLocation,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }

  CommunityAnnouncement copyWith({
    String? id,
    String? title,
    AnnouncementCategory? category,
    String? message,
    String? effectiveDate,
    String? authorName,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CommunityAnnouncement(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      message: message ?? this.message,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      authorName: authorName ?? this.authorName,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'category': category.key,
      'message': message,
      'effectiveDate': effectiveDate,
      'authorName': authorName,
      'isPinned': isPinned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'communityLocation': AppConstants.location,
    };
  }

  static CommunityAnnouncement? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final title = (map['title'] ?? '').toString().trim();
    final message = (map['message'] ?? '').toString().trim();
    if (title.isEmpty || message.isEmpty) return null;

    final now = DateTime.now();
    final rawId = (map['id'] ?? '').toString().trim();
    final createdAt = DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? now;
    final updatedAt =
        DateTime.tryParse((map['updatedAt'] ?? '').toString()) ?? createdAt;

    return CommunityAnnouncement(
      id: rawId.isNotEmpty ? rawId : 'ann-${now.microsecondsSinceEpoch}',
      title: title,
      category: AnnouncementCategory.fromKey(map['category']?.toString()),
      message: message,
      effectiveDate: (map['effectiveDate'] ?? '').toString().trim(),
      authorName: (map['authorName'] ?? 'Administrator').toString().trim(),
      isPinned: map['isPinned'] == true,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
