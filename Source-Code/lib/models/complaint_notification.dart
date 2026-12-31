import '../core/app_constants.dart';

class ComplaintNotification {
  const ComplaintNotification({
    required this.id,
    required this.complaintId,
    required this.issueId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  }) : communityLocation = AppConstants.location;

  final String id;
  final String complaintId;
  final String issueId;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String communityLocation;

  ComplaintNotification copyWith({
    String? id,
    String? complaintId,
    String? issueId,
    String? title,
    String? message,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return ComplaintNotification(
      id: id ?? this.id,
      complaintId: complaintId ?? this.complaintId,
      issueId: issueId ?? this.issueId,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'complaintId': complaintId,
      'issueId': issueId,
      'title': title,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'communityLocation': AppConstants.location,
    };
  }

  static ComplaintNotification? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final complaintId = (map['complaintId'] ?? '').toString().trim();
    final issueId = (map['issueId'] ?? '').toString().trim();
    final title = (map['title'] ?? '').toString().trim();
    if (title.isEmpty || issueId.isEmpty) return null;
    final now = DateTime.now();
    final rawId = (map['id'] ?? '').toString().trim();
    return ComplaintNotification(
      id: rawId.isNotEmpty ? rawId : 'ntf-${now.microsecondsSinceEpoch}',
      complaintId: complaintId,
      issueId: issueId,
      title: title,
      message: (map['message'] ?? '').toString().trim(),
      createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? now,
      isRead: map['isRead'] == true,
    );
  }
}
