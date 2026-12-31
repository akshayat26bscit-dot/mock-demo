import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/community_issue.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('supports all 8 required issue categories, 4 priorities, and 3 statuses', () {
    expect(
      IssueCategory.values.map((c) => c.label).toList(),
      <String>[
        'Plumbing',
        'Electrical',
        'Water Supply',
        'Cleaning',
        'Security',
        'Road',
        'Building Maintenance',
        'Other',
      ],
    );
    expect(
      IssuePriority.values.map((p) => p.label).toList(),
      <String>['Low', 'Medium', 'High', 'Urgent'],
    );
    expect(
      IssueStatus.values.map((s) => s.label).toList(),
      <String>['Open', 'In Progress', 'Resolved'],
    );
  });

  test('persists reported issues, optional photos, status updates, and backup export/import', () async {
    final controller = CommunityController();
    await controller.initialize();
    expect(controller.issues, isEmpty);

    final now = DateTime.now();
    final issue = CommunityIssue(
      id: controller.generateIssueId(),
      title: 'Street light flickering near gate',
      category: IssueCategory.electrical,
      description: 'The LED lamp opposite the main entrance flickers every night.',
      priority: IssuePriority.urgent,
      locationNote: 'Main Road / Gate',
      reporterUserId: 'usr-resident',
      reporterName: 'Resident Member',
      reporterUnit: 'Building A - Hill View · A-102',
      photos: const <IssuePhotoAttachment>[
        IssuePhotoAttachment(
          id: 'pho-1',
          fileName: 'gate_lamp.jpg',
          caption: 'Evening photo',
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );

    await controller.reportIssue(issue);
    expect(controller.issues.length, 1);
    expect(controller.openIssuesCount, 1);
    expect(controller.urgentIssuesCount, 1);
    expect(controller.issues.first.communityLocation, AppConstants.location);
    expect(controller.issues.first.photos.first.fileName, 'gate_lamp.jpg');
    expect(controller.issues.first.matchesQuery('gate_lamp.jpg'), isTrue);

    await controller.updateIssueStatus(
      issueId: issue.id,
      status: IssueStatus.resolved,
      adminNote: 'Replaced LED driver module.',
    );
    expect(controller.resolvedIssuesCount, 1);
    expect(controller.openIssuesCount, 0);
    expect(controller.urgentIssuesCount, 0);
    expect(
      controller.issues.first.adminNote,
      'Replaced LED driver module.',
    );

    final backupJson = controller.exportBackupJson();
    expect(backupJson, contains('"communityIssues"'));
    final restored = await controller.importBackupJson(
      backupJson,
      replaceExisting: true,
    );
    expect(restored.communityIssues.length, 1);

    final removed = await controller.deleteIssue(issue.id);
    expect(removed?.id, issue.id);
    expect(controller.issues, isEmpty);
  });

  test('normalizes foreign communityLocation on Issue JSON import', () {
    final parsed = CommunityIssue.fromJson(<String, dynamic>{
      'id': 'iss-ext-1',
      'title': 'Drain cover loose',
      'category': 'road',
      'description': 'Near Building B parking entrance.',
      'priority': 'high',
      'communityLocation': 'Other City',
    });
    expect(parsed, isNotNull);
    expect(parsed!.communityLocation, AppConstants.location);
    expect(parsed.category, IssueCategory.road);
    expect(parsed.priority, IssuePriority.high);
  });
}
