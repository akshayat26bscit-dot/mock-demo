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
      <String>[
        'Submitted',
        'Under Review',
        'Provider Assigned',
        'In Progress',
        'Resolved',
      ],
    );
    // Legacy 'open' key maps cleanly to Submitted.
    expect(IssueStatus.fromKey('open'), IssueStatus.submitted);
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

    final saved = await controller.reportIssue(issue);
    expect(saved.complaintId, startsWith('CMP-${now.year}-'));
    expect(saved.complaintId, 'CMP-${now.year}-0001');
    expect(controller.issues.length, 1);
    expect(controller.openIssuesCount, 1);
    expect(controller.urgentIssuesCount, 1);
    expect(controller.unassignedIssuesCount, 1);
    expect(controller.unreadComplaintNotificationsCount, 1);
    expect(controller.issues.first.communityLocation, AppConstants.location);
    expect(controller.issues.first.photos.first.fileName, 'gate_lamp.jpg');
    expect(controller.issues.first.matchesQuery('gate_lamp.jpg'), isTrue);
    expect(controller.issues.first.matchesQuery(saved.complaintId), isTrue);

    // Second issue receives a distinct sequential unique complaint ID.
    final secondSaved = await controller.reportIssue(
      issue.copyWith(
        id: controller.generateIssueId(),
        complaintId: '',
        title: 'Water pump valve dripping',
        category: IssueCategory.plumbing,
      ),
    );
    expect(secondSaved.complaintId, 'CMP-${now.year}-0002');
    expect(secondSaved.complaintId, isNot(saved.complaintId));
    expect(controller.unreadComplaintNotificationsCount, 2);

    // Suggested providers place matching category first.
    final suggestedPlumbers =
        controller.suggestedProvidersForIssue(IssueCategory.plumbing);
    expect(suggestedPlumbers.first.category, 'Plumbing');

    // Authorized Coordinator/Admin review assigns provider and clears alert,
    // advancing Submitted -> Provider Assigned and notifying the resident.
    final plumber = suggestedPlumbers.first;
    await controller.reviewAndAssignIssue(
      issueId: secondSaved.id,
      status: IssueStatus.submitted,
      reviewerName: 'Building Coordinator',
      assignedProvider: plumber,
      adminNote: 'Scheduled inspection tomorrow morning.',
    );
    final updatedSecond = controller.issueById(secondSaved.id)!;
    expect(updatedSecond.status, IssueStatus.providerAssigned);
    expect(updatedSecond.assignedProviderId, plumber.id);
    expect(updatedSecond.assignedProviderName, plumber.name);
    expect(updatedSecond.reviewedBy, 'Building Coordinator');
    expect(updatedSecond.effectiveHistory.length, 2);
    expect(controller.unreadComplaintNotificationsCount, 1);
    expect(controller.unreadResidentNotificationsCount('usr-resident'), 1);

    // Lookup by complaint ID is case-insensitive and trimmed.
    expect(
      controller.issueByComplaintId('  ${secondSaved.complaintId.toLowerCase()}  ')?.id,
      secondSaved.id,
    );

    await controller.updateIssueStatus(
      issueId: issue.id,
      status: IssueStatus.inProgress,
      adminNote: 'Technician on site.',
    );
    expect(controller.inProgressIssuesCount, 1);
    expect(controller.unreadResidentNotificationsCount('usr-resident'), 2);

    await controller.markAllResidentNotificationsRead('usr-resident');
    expect(controller.unreadResidentNotificationsCount('usr-resident'), 0);
    // Marking resident updates read does not clear unread coordinator alerts.
    expect(controller.unreadComplaintNotificationsCount, 1);

    await controller.updateIssueStatus(
      issueId: issue.id,
      status: IssueStatus.resolved,
      adminNote: 'Replaced LED driver module.',
    );
    expect(controller.resolvedIssuesCount, 1);
    expect(controller.submittedIssuesCount, 0);
    expect(controller.urgentIssuesCount, 0);
    expect(
      controller.issueById(issue.id)!.adminNote,
      'Replaced LED driver module.',
    );

    final backupJson = controller.exportBackupJson();
    expect(backupJson, contains('"communityIssues"'));
    expect(backupJson, contains('"complaintNotifications"'));
    final restored = await controller.importBackupJson(
      backupJson,
      replaceExisting: true,
    );
    expect(restored.communityIssues.length, 2);
    expect(restored.complaintNotifications.length, 5);

    final removed = await controller.deleteIssue(issue.id);
    expect(removed?.id, issue.id);
    expect(controller.issues.length, 1);

    // Undo preserves original complaint ID without adding a duplicate alert.
    await controller.reportIssue(removed!, createNotification: false);
    expect(controller.issues.length, 2);
    expect(controller.complaintNotifications.length, 2);
    expect(controller.residentNotificationsFor('usr-resident').length, 3);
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
