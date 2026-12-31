import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('seeds clearly flagged sample ratings with zero "demo" labels', () {
    final reviews = SeedData.initialProviderReviews();
    expect(reviews.length, 7);
    for (final r in reviews) {
      expect(r.isSampleData, isTrue);
      expect(r.rating, inInclusiveRange(1, 5));
      expect(r.communityLocation, AppConstants.location);
      expect(r.authorName.toLowerCase().contains('demo'), isFalse);
      expect(r.comment.toLowerCase().contains('demo'), isFalse);
    }
  });

  test('switches live average exclusively to real resident reviews once submitted', () async {
    final controller = CommunityController();
    await controller.initialize();

    final sampleSummary = controller.ratingSummaryForProvider('svc-plumbing-01');
    expect(sampleSummary.isShowingSampleOnly, isTrue);
    expect(sampleSummary.sampleReviewCount, 1);
    expect(sampleSummary.realReviewCount, 0);
    expect(sampleSummary.averageRating, 4.0);

    // First real resident review supersedes sample rating in live average.
    await controller.submitProviderReview(
      providerId: 'svc-plumbing-01',
      authorUserId: 'usr-res-1',
      authorName: 'Pradeep Venkatesh',
      rating: 5,
      comment: 'Arrived quickly and resolved the leak neatly.',
    );

    final liveSummary = controller.ratingSummaryForProvider('svc-plumbing-01');
    expect(liveSummary.isShowingSampleOnly, isFalse);
    expect(liveSummary.realReviewCount, 1);
    expect(liveSummary.averageRating, 5.0);

    // Updating the same user's review replaces rather than duplicating.
    await controller.submitProviderReview(
      providerId: 'svc-plumbing-01',
      authorUserId: 'usr-res-1',
      authorName: 'Pradeep Venkatesh',
      rating: 3,
      comment: 'Updated rating after follow-up.',
    );
    expect(
      controller.ratingSummaryForProvider('svc-plumbing-01').realReviewCount,
      1,
    );
    expect(
      controller.ratingSummaryForProvider('svc-plumbing-01').averageRating,
      3.0,
    );

    // Persists across reload and JSON backups.
    final reloaded = CommunityController();
    await reloaded.initialize();
    expect(
      reloaded.ratingSummaryForProvider('svc-plumbing-01').averageRating,
      3.0,
    );

    final exported = reloaded.exportBackupJson();
    final imported = await reloaded.importBackupJson(
      exported,
      replaceExisting: true,
    );
    expect(imported.providerReviews.length, greaterThanOrEqualTo(8));
  });
}
