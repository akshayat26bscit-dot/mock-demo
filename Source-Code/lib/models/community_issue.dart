import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';

enum IssueCategory {
  plumbing(
    'plumbing',
    'Plumbing',
    'Leaks, taps, pipes & drainage',
    Icons.plumbing_rounded,
    AppTheme.oceanBlue,
  ),
  electrical(
    'electrical',
    'Electrical',
    'Lights, switches, wiring & backup',
    Icons.electrical_services_rounded,
    AppTheme.pinnedAmber,
  ),
  waterSupply(
    'water_supply',
    'Water Supply',
    'Tank levels, valves & pump issues',
    Icons.water_drop_rounded,
    AppTheme.skyAccent,
  ),
  cleaning(
    'cleaning',
    'Cleaning',
    'Housekeeping, waste & common areas',
    Icons.cleaning_services_rounded,
    AppTheme.verifiedGreen,
  ),
  security(
    'security',
    'Security',
    'Gate, CCTV, entry & safety concerns',
    Icons.security_rounded,
    AppTheme.emergencyRed,
  ),
  road(
    'road',
    'Road',
    'Potholes, parking lanes & drainage grates',
    Icons.add_road_rounded,
    Color(0xFF475569),
  ),
  buildingMaintenance(
    'building_maintenance',
    'Building Maintenance',
    'Walls, doors, lifts, terrace & civil work',
    Icons.home_repair_service_rounded,
    Color(0xFF7C3AED),
  ),
  other(
    'other',
    'Other',
    'Any other community concern',
    Icons.forum_rounded,
    AppTheme.seed,
  );

  const IssueCategory(
    this.key,
    this.label,
    this.hint,
    this.icon,
    this.color,
  );

  final String key;
  final String label;
  final String hint;
  final IconData icon;
  final Color color;

  static IssueCategory fromKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final cat in IssueCategory.values) {
      if (cat.key == normalized || cat.label.toLowerCase() == normalized) {
        return cat;
      }
    }
    return IssueCategory.other;
  }
}

enum IssuePriority {
  low('low', 'Low', 'Routine upkeep', Icons.arrow_downward_rounded,
      AppTheme.verifiedGreen, 1),
  medium('medium', 'Medium', 'Within a few days', Icons.remove_rounded,
      AppTheme.oceanBlue, 2),
  high('high', 'High', 'Needs prompt action', Icons.priority_high_rounded,
      AppTheme.pinnedAmber, 3),
  urgent('urgent', 'Urgent', 'Immediate attention', Icons.warning_rounded,
      AppTheme.emergencyRed, 4);

  const IssuePriority(
    this.key,
    this.label,
    this.subtitle,
    this.icon,
    this.color,
    this.weight,
  );

  final String key;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int weight;

  static IssuePriority fromKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final p in IssuePriority.values) {
      if (p.key == normalized || p.label.toLowerCase() == normalized) {
        return p;
      }
    }
    return IssuePriority.medium;
  }
}

enum IssueStatus {
  submitted(
    'submitted',
    'Submitted',
    Icons.mark_email_read_rounded,
    AppTheme.oceanBlue,
    0,
  ),
  underReview(
    'under_review',
    'Under Review',
    Icons.manage_search_rounded,
    Color(0xFF7C3AED),
    1,
  ),
  providerAssigned(
    'provider_assigned',
    'Provider Assigned',
    Icons.engineering_rounded,
    AppTheme.skyAccent,
    2,
  ),
  inProgress(
    'in_progress',
    'In Progress',
    Icons.autorenew_rounded,
    AppTheme.pinnedAmber,
    3,
  ),
  resolved(
    'resolved',
    'Resolved',
    Icons.check_circle_rounded,
    AppTheme.verifiedGreen,
    4,
  );

  const IssueStatus(
    this.key,
    this.label,
    this.icon,
    this.color,
    this.stepIndex,
  );

  final String key;
  final String label;
  final IconData icon;
  final Color color;
  final int stepIndex;

  static IssueStatus fromKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized == 'open' || normalized == 'submitted') {
      return IssueStatus.submitted;
    }
    for (final s in IssueStatus.values) {
      if (s.key == normalized || s.label.toLowerCase() == normalized) {
        return s;
      }
    }
    return IssueStatus.submitted;
  }
}

class ComplaintStatusEvent {
  const ComplaintStatusEvent({
    required this.status,
    required this.timestamp,
    this.updatedBy = '',
    this.note = '',
  });

  final IssueStatus status;
  final DateTime timestamp;
  final String updatedBy;
  final String note;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'status': status.key,
      'timestamp': timestamp.toIso8601String(),
      'updatedBy': updatedBy,
      'note': note,
    };
  }

  static ComplaintStatusEvent? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final now = DateTime.now();
    return ComplaintStatusEvent(
      status: IssueStatus.fromKey(map['status']?.toString()),
      timestamp: DateTime.tryParse((map['timestamp'] ?? '').toString()) ?? now,
      updatedBy: (map['updatedBy'] ?? '').toString().trim(),
      note: (map['note'] ?? '').toString().trim(),
    );
  }
}

class IssuePhotoAttachment {
  const IssuePhotoAttachment({
    required this.id,
    required this.fileName,
    this.caption = '',
  });

  final String id;
  final String fileName;
  final String caption;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fileName': fileName,
      'caption': caption,
    };
  }

  static IssuePhotoAttachment? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final fileName = (map['fileName'] ?? '').toString().trim();
    if (fileName.isEmpty) return null;
    final rawId = (map['id'] ?? '').toString().trim();
    return IssuePhotoAttachment(
      id: rawId.isNotEmpty
          ? rawId
          : 'pho-${DateTime.now().microsecondsSinceEpoch}',
      fileName: fileName,
      caption: (map['caption'] ?? '').toString().trim(),
    );
  }
}

class CommunityIssue {
  const CommunityIssue({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.priority,
    required this.reporterUserId,
    required this.reporterName,
    required this.createdAt,
    required this.updatedAt,
    this.complaintId = '',
    this.status = IssueStatus.submitted,
    this.locationNote = '',
    this.reporterUnit = '',
    this.photos = const <IssuePhotoAttachment>[],
    this.adminNote = '',
    this.assignedProviderId = '',
    this.assignedProviderName = '',
    this.assignedProviderCategory = '',
    this.assignedAt,
    this.reviewedBy = '',
    this.reviewedAt,
    this.statusHistory = const <ComplaintStatusEvent>[],
  }) : communityLocation = AppConstants.location;

  final String id;
  final String complaintId;
  final String title;
  final IssueCategory category;
  final String description;
  final IssuePriority priority;
  final IssueStatus status;
  final String locationNote;
  final String reporterUserId;
  final String reporterName;
  final String reporterUnit;
  final List<IssuePhotoAttachment> photos;
  final String adminNote;
  final String assignedProviderId;
  final String assignedProviderName;
  final String assignedProviderCategory;
  final DateTime? assignedAt;
  final String reviewedBy;
  final DateTime? reviewedAt;
  final List<ComplaintStatusEvent> statusHistory;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String communityLocation;

  List<ComplaintStatusEvent> get effectiveHistory {
    if (statusHistory.isNotEmpty) return statusHistory;
    return <ComplaintStatusEvent>[
      ComplaintStatusEvent(
        status: IssueStatus.submitted,
        timestamp: createdAt,
        updatedBy: reporterName,
        note: 'Complaint submitted',
      ),
      if (status != IssueStatus.submitted)
        ComplaintStatusEvent(
          status: status,
          timestamp: updatedAt,
          updatedBy: reviewedBy,
          note: adminNote,
        ),
    ];
  }

  bool get hasPhotos => photos.isNotEmpty;
  bool get hasComplaintId => complaintId.trim().isNotEmpty;
  bool get isAssigned =>
      assignedProviderId.trim().isNotEmpty &&
      assignedProviderName.trim().isNotEmpty;
  bool get isReviewed => reviewedBy.trim().isNotEmpty;

  String get displayComplaintId =>
      hasComplaintId ? complaintId.trim() : id;

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    final haystack = <String>[
      complaintId,
      id,
      title,
      category.label,
      description,
      priority.label,
      status.label,
      locationNote,
      reporterName,
      reporterUnit,
      adminNote,
      assignedProviderName,
      assignedProviderCategory,
      reviewedBy,
      ...photos.map((p) => '${p.fileName} ${p.caption}'),
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }

  CommunityIssue copyWith({
    String? id,
    String? complaintId,
    String? title,
    IssueCategory? category,
    String? description,
    IssuePriority? priority,
    IssueStatus? status,
    String? locationNote,
    String? reporterUserId,
    String? reporterName,
    String? reporterUnit,
    List<IssuePhotoAttachment>? photos,
    String? adminNote,
    String? assignedProviderId,
    String? assignedProviderName,
    String? assignedProviderCategory,
    DateTime? assignedAt,
    bool clearAssignment = false,
    String? reviewedBy,
    DateTime? reviewedAt,
    List<ComplaintStatusEvent>? statusHistory,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CommunityIssue(
      id: id ?? this.id,
      complaintId: complaintId ?? this.complaintId,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      locationNote: locationNote ?? this.locationNote,
      reporterUserId: reporterUserId ?? this.reporterUserId,
      reporterName: reporterName ?? this.reporterName,
      reporterUnit: reporterUnit ?? this.reporterUnit,
      photos: photos ?? this.photos,
      adminNote: adminNote ?? this.adminNote,
      assignedProviderId: clearAssignment
          ? ''
          : (assignedProviderId ?? this.assignedProviderId),
      assignedProviderName: clearAssignment
          ? ''
          : (assignedProviderName ?? this.assignedProviderName),
      assignedProviderCategory: clearAssignment
          ? ''
          : (assignedProviderCategory ?? this.assignedProviderCategory),
      assignedAt: clearAssignment ? null : (assignedAt ?? this.assignedAt),
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      statusHistory: statusHistory ?? this.statusHistory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'complaintId': complaintId,
      'title': title,
      'category': category.key,
      'description': description,
      'priority': priority.key,
      'status': status.key,
      'locationNote': locationNote,
      'reporterUserId': reporterUserId,
      'reporterName': reporterName,
      'reporterUnit': reporterUnit,
      'photos': photos.map((p) => p.toJson()).toList(growable: false),
      'adminNote': adminNote,
      'assignedProviderId': assignedProviderId,
      'assignedProviderName': assignedProviderName,
      'assignedProviderCategory': assignedProviderCategory,
      'assignedAt': assignedAt?.toIso8601String(),
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt?.toIso8601String(),
      'statusHistory':
          statusHistory.map((e) => e.toJson()).toList(growable: false),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'communityLocation': AppConstants.location,
    };
  }

  static CommunityIssue? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final title = (map['title'] ?? '').toString().trim();
    final description = (map['description'] ?? '').toString().trim();
    if (title.isEmpty || description.isEmpty) return null;

    final rawId = (map['id'] ?? '').toString().trim();
    final now = DateTime.now();
    final createdAt = DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? now;
    final updatedAt =
        DateTime.tryParse((map['updatedAt'] ?? '').toString()) ?? createdAt;

    final parsedPhotos = <IssuePhotoAttachment>[];
    if (map['photos'] is List) {
      for (final item in map['photos'] as List<dynamic>) {
        final photo = IssuePhotoAttachment.fromJson(item);
        if (photo != null) parsedPhotos.add(photo);
      }
    }

    final rawComplaintId = (map['complaintId'] ?? '').toString().trim();
    final resolvedId =
        rawId.isNotEmpty ? rawId : 'iss-${now.microsecondsSinceEpoch}';
    final assignedAtRaw = map['assignedAt']?.toString();
    final reviewedAtRaw = map['reviewedAt']?.toString();

    final parsedHistory = <ComplaintStatusEvent>[];
    if (map['statusHistory'] is List) {
      for (final item in map['statusHistory'] as List<dynamic>) {
        final event = ComplaintStatusEvent.fromJson(item);
        if (event != null) parsedHistory.add(event);
      }
    }

    return CommunityIssue(
      id: resolvedId,
      complaintId: rawComplaintId,
      title: title,
      category: IssueCategory.fromKey(map['category']?.toString()),
      description: description,
      priority: IssuePriority.fromKey(map['priority']?.toString()),
      status: IssueStatus.fromKey(map['status']?.toString()),
      locationNote: (map['locationNote'] ?? '').toString().trim(),
      reporterUserId: (map['reporterUserId'] ?? '').toString().trim(),
      reporterName: (map['reporterName'] ?? 'Community Resident')
          .toString()
          .trim(),
      reporterUnit: (map['reporterUnit'] ?? '').toString().trim(),
      photos: parsedPhotos,
      adminNote: (map['adminNote'] ?? '').toString().trim(),
      assignedProviderId: (map['assignedProviderId'] ?? '').toString().trim(),
      assignedProviderName:
          (map['assignedProviderName'] ?? '').toString().trim(),
      assignedProviderCategory:
          (map['assignedProviderCategory'] ?? '').toString().trim(),
      assignedAt:
          assignedAtRaw == null ? null : DateTime.tryParse(assignedAtRaw),
      reviewedBy: (map['reviewedBy'] ?? '').toString().trim(),
      reviewedAt:
          reviewedAtRaw == null ? null : DateTime.tryParse(reviewedAtRaw),
      statusHistory: parsedHistory,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
