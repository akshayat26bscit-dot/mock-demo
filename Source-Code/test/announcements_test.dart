import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/community_announcement.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('supports all 6 announcement categories and restricts publishing to admins', () {
    expect(
      AnnouncementCategory.values.map((c) => c.label).toList(),
      <String>[
        'Water Interruption',
        'Electricity Update',
        'Cleaning Schedule',
        'Maintenance Notice',
        'Community Meeting',
        'Other Important Info',
      ],
    );
    expect(const RolePermissions(UserRole.resident).canPublishAnnouncements, isFalse);
    expect(
      const RolePermissions(UserRole.coordinator).canPublishAnnouncements,
      isFalse,
    );
    expect(const RolePermissions(UserRole.admin).canPublishAnnouncements, isTrue);
  });

  test('persists, pins, searches, exports/imports, and deletes announcements', () async {
    final controller = CommunityController();
    await controller.initialize();
    final now = DateTime.now();

    final regular = CommunityAnnouncement(
      id: controller.generateAnnouncementId(),
      title: 'Weekly staircase cleaning',
      category: AnnouncementCategory.cleaningSchedule,
      message: 'Buildings A, B, and C cleaned every Tuesday morning.',
      authorName: 'Admin',
      createdAt: now,
      updatedAt: now,
    );
    final pinned = CommunityAnnouncement(
      id: controller.generateAnnouncementId(),
      title: 'Overhead tank water interruption',
      category: AnnouncementCategory.waterInterruption,
      message: 'Water supply paused from 9 AM to 1 PM for cleaning.',
      effectiveDate: 'Sunday, 9 AM - 1 PM',
      authorName: 'Admin',
      isPinned: true,
      createdAt: now.subtract(const Duration(minutes: 5)),
      updatedAt: now.subtract(const Duration(minutes: 5)),
    );

    await controller.publishAnnouncement(regular);
    await controller.publishAnnouncement(pinned);
    expect(controller.announcements.length, 2);
    expect(controller.pinnedAnnouncementsCount, 1);
    expect(controller.announcements.first.id, pinned.id);
    expect(controller.announcements.first.communityLocation, AppConstants.location);
    expect(pinned.matchesQuery('Sunday'), isTrue);

    final backupJson = controller.exportBackupJson();
    expect(backupJson, contains('"communityAnnouncements"'));
    final restored = await controller.importBackupJson(
      backupJson,
      replaceExisting: true,
    );
    expect(restored.communityAnnouncements.length, 2);

    await controller.updateAnnouncement(
      regular.copyWith(title: 'Updated cleaning schedule'),
    );
    expect(
      controller.announcements.last.title,
      'Updated cleaning schedule',
    );

    final removed = await controller.deleteAnnouncement(pinned.id);
    expect(removed?.id, pinned.id);
    expect(controller.announcements.length, 1);
  });
}
