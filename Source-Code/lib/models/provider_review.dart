import '../core/app_constants.dart';

class ProviderReview {
  const ProviderReview({
    required this.id,
    required this.providerId,
    required this.authorUserId,
    required this.authorName,
    required this.rating,
    required this.createdAt,
    required this.updatedAt,
    this.comment = '',
    this.isSampleData = false,
  }) : communityLocation = AppConstants.location;

  final String id;
  final String providerId;
  final String authorUserId;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSampleData;
  final String communityLocation;

  ProviderReview copyWith({
    int? rating,
    String? comment,
    DateTime? updatedAt,
    bool? isSampleData,
  }) {
    return ProviderReview(
      id: id,
      providerId: providerId,
      authorUserId: authorUserId,
      authorName: authorName,
      rating: (rating ?? this.rating).clamp(1, 5),
      comment: comment ?? this.comment,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSampleData: isSampleData ?? this.isSampleData,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'providerId': providerId,
      'authorUserId': authorUserId,
      'authorName': authorName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isSampleData': isSampleData,
      'communityLocation': AppConstants.location,
    };
  }

  static ProviderReview? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final id = (map['id'] ?? '').toString().trim();
    final providerId = (map['providerId'] ?? '').toString().trim();
    final authorName = (map['authorName'] ?? '').toString().trim();
    final rawRating = map['rating'];
    final parsedRating = rawRating is int
        ? rawRating
        : int.tryParse(rawRating?.toString() ?? '') ?? 0;

    if (id.isEmpty ||
        providerId.isEmpty ||
        authorName.isEmpty ||
        parsedRating < 1 ||
        parsedRating > 5) {
      return null;
    }

    final created =
        DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? DateTime.now();
    final updated =
        DateTime.tryParse((map['updatedAt'] ?? '').toString()) ?? created;

    return ProviderReview(
      id: id,
      providerId: providerId,
      authorUserId: (map['authorUserId'] ?? '').toString().trim(),
      authorName: authorName,
      rating: parsedRating,
      comment: (map['comment'] ?? '').toString().trim(),
      createdAt: created,
      updatedAt: updated,
      isSampleData: map['isSampleData'] == true,
    );
  }
}

class ProviderRatingSummary {
  const ProviderRatingSummary({
    required this.averageRating,
    required this.reviewCount,
    required this.realReviewCount,
    required this.sampleReviewCount,
    required this.isShowingSampleOnly,
    required this.distribution,
  });

  final double averageRating;
  final int reviewCount;
  final int realReviewCount;
  final int sampleReviewCount;
  final bool isShowingSampleOnly;
  final Map<int, int> distribution;

  bool get hasAnyRating => reviewCount > 0;

  static ProviderRatingSummary compute(List<ProviderReview> reviews) {
    final real = reviews.where((r) => !r.isSampleData).toList();
    final sample = reviews.where((r) => r.isSampleData).toList();

    // Once real residents submit feedback, compute the live average exclusively
    // from real resident reviews so sample ratings never skew actual scores.
    final active = real.isNotEmpty ? real : sample;
    final dist = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    var sum = 0;
    for (final review in active) {
      final star = review.rating.clamp(1, 5);
      dist[star] = (dist[star] ?? 0) + 1;
      sum += star;
    }
    final avg = active.isEmpty ? 0.0 : sum / active.length;

    return ProviderRatingSummary(
      averageRating: avg,
      reviewCount: active.length,
      realReviewCount: real.length,
      sampleReviewCount: sample.length,
      isShowingSampleOnly: real.isEmpty && sample.isNotEmpty,
      distribution: dist,
    );
  }
}
