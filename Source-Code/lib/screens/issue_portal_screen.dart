import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_issue.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/complaint_notifications_sheet.dart';
import '../widgets/complaint_review_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';
import '../widgets/issue_card.dart';
import '../widgets/issue_form_sheet.dart';

class IssuePortalScreen extends StatefulWidget {
  const IssuePortalScreen({
    super.key,
    required this.controller,
    required this.authController,
  });

  final CommunityController controller;
  final AuthController authController;

  @override
  State<IssuePortalScreen> createState() => _IssuePortalScreenState();
}

class _IssuePortalScreenState extends State<IssuePortalScreen> {
  final TextEditingController _searchController = TextEditingController();
  IssueStatus? _statusFilter;
  IssueCategory? _categoryFilter;
  bool _sortByPriority = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openReportSheet({IssueCategory? initialCategory}) async {
    final user = widget.authController.currentUser;
    if (user == null) return;
    final created = await IssueFormSheet.show(
      context,
      issueId: widget.controller.generateIssueId(),
      reporter: user,
      initialCategory: initialCategory,
    );
    if (created == null || !mounted) return;
    final saved = await widget.controller.reportIssue(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Submitted ${saved.displayComplaintId} — Owner/Coordinator notified',
        ),
      ),
    );
  }

  Future<void> _openNotifications() async {
    final user = widget.authController.currentUser;
    if (user == null) return;
    final canSeeCoordinator =
        widget.authController.permissions.canReceiveComplaintNotifications;
    final selectedIssueId = await ComplaintNotificationsSheet.show(
      context,
      controller: widget.controller,
      residentUserId: canSeeCoordinator ? null : user.id,
    );
    if (selectedIssueId == null || !mounted) return;
    final issue = widget.controller.issueById(selectedIssueId);
    if (issue == null) return;
    if (canSeeCoordinator) {
      await _reviewAndAssign(issue);
    } else {
      await AppRoutes.openTrackComplaint(
        context,
        controller: widget.controller,
        authController: widget.authController,
        initialComplaintId: issue.displayComplaintId,
      );
    }
  }

  Future<void> _reviewAndAssign(CommunityIssue issue) async {
    final reviewer = widget.authController.currentUser;
    if (reviewer == null) return;
    final result = await ComplaintReviewSheet.show(
      context,
      issue: issue,
      providers: widget.controller.suggestedProvidersForIssue(issue.category),
    );
    if (result == null || !mounted) return;
    await widget.controller.reviewAndAssignIssue(
      issueId: issue.id,
      status: result.status,
      reviewerName: reviewer.fullName,
      assignedProvider: result.assignedProvider,
      clearAssignment: result.clearAssignment,
      adminNote: result.adminNote,
    );
    if (!mounted) return;
    final assignedNote = result.assignedProvider != null
        ? ' · Assigned to ${result.assignedProvider!.name}'
        : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Updated ${issue.displayComplaintId} (${result.status.label})$assignedNote',
        ),
      ),
    );
  }

  Future<void> _deleteIssue(CommunityIssue issue) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete issue report?'),
        content: Text('Remove "${issue.title}" from the Issue Portal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.emergencyRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteIssue(issue.id);
    if (removed == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed "${removed.displayComplaintId}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.controller.reportIssue(
            removed,
            createNotification: false,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        widget.authController,
      ]),
      builder: (context, _) {
        final perms = widget.authController.permissions;
        final user = widget.authController.currentUser;
        final isAdmin = perms.canAccessAdminManagement;
        final canReview = perms.canReviewComplaintsAndAssignProvider;
        final canSeeAlerts = perms.canReceiveComplaintNotifications;
        final unreadAlerts = canSeeAlerts
            ? widget.controller.unreadComplaintNotificationsCount
            : (user == null
                ? 0
                : widget.controller.unreadResidentNotificationsCount(user.id));
        final allIssues = widget.controller.issues;
        final submittedCount = widget.controller.submittedIssuesCount;
        final underReviewCount = widget.controller.underReviewIssuesCount;
        final assignedCount = widget.controller.providerAssignedIssuesCount;
        final inProgressCount = widget.controller.inProgressIssuesCount;
        final resolvedCount = widget.controller.resolvedIssuesCount;
        final urgentCount = widget.controller.urgentIssuesCount;
        final unassignedCount = widget.controller.unassignedIssuesCount;

        final query = _searchController.text;
        final filtered = allIssues.where((issue) {
          if (_statusFilter != null && issue.status != _statusFilter) {
            return false;
          }
          if (_categoryFilter != null && issue.category != _categoryFilter) {
            return false;
          }
          return issue.matchesQuery(query);
        }).toList();

        if (_sortByPriority) {
          filtered.sort((a, b) {
            final pCmp = b.priority.weight.compareTo(a.priority.weight);
            if (pCmp != 0) return pCmp;
            return b.createdAt.compareTo(a.createdAt);
          });
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final hasFilters = _statusFilter != null ||
            _categoryFilter != null ||
            query.trim().isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: Text('Issue Portal (${allIssues.length})'),
            actions: [
              if (user != null)
                IconButton(
                  tooltip: canSeeAlerts
                      ? 'Coordinator complaint alerts'
                      : 'My status updates',
                  onPressed: _openNotifications,
                  icon: Badge(
                    isLabelVisible: unreadAlerts > 0,
                    backgroundColor: AppTheme.emergencyRed,
                    label: Text('$unreadAlerts'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                ),
              IconButton(
                tooltip: _sortByPriority
                    ? 'Sort by newest'
                    : 'Sort by highest priority',
                onPressed: () =>
                    setState(() => _sortByPriority = !_sortByPriority),
                icon: Icon(
                  _sortByPriority
                      ? Icons.priority_high_rounded
                      : Icons.sort_rounded,
                  color: _sortByPriority ? AppTheme.emergencyRed : null,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'report_issue_fab',
            onPressed: () => _openReportSheet(initialCategory: _categoryFilter),
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: const Text('Report Issue'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final hPad = width >= 780 ? 24.0 : 16.0;
                    final catCols = width >= 1020 ? 4 : 2;
                    final useTwoColumns = width >= 820;

                    return ListView(
                      padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 96),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: AppTheme.heroGradient(context),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x241565C0),
                                blurRadius: 20,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FixedLocationBanner(
                                compact: true,
                                onDarkBackground: true,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Senjerimalai Issue Portal',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Report plumbing, electrical, water supply, cleaning, security, road, building maintenance, or other concerns with priority and optional photos.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _HeroCountPill(
                                    icon: IssueStatus.submitted.icon,
                                    label: '$submittedCount Submitted',
                                  ),
                                  if (underReviewCount > 0)
                                    _HeroCountPill(
                                      icon: IssueStatus.underReview.icon,
                                      label: '$underReviewCount Under Review',
                                    ),
                                  if (assignedCount > 0)
                                    _HeroCountPill(
                                      icon: IssueStatus.providerAssigned.icon,
                                      label: '$assignedCount Assigned',
                                    ),
                                  _HeroCountPill(
                                    icon: IssueStatus.inProgress.icon,
                                    label: '$inProgressCount In Progress',
                                  ),
                                  _HeroCountPill(
                                    icon: IssueStatus.resolved.icon,
                                    label: '$resolvedCount Resolved',
                                  ),
                                  if (urgentCount > 0)
                                    _HeroCountPill(
                                      icon: Icons.warning_rounded,
                                      label: '$urgentCount Urgent',
                                    ),
                                  if (unassignedCount > 0)
                                    _HeroCountPill(
                                      icon: Icons.person_search_rounded,
                                      label: '$unassignedCount Unassigned',
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () => _openReportSheet(),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppTheme.royalBlue,
                                    ),
                                    icon: const Icon(
                                      Icons.report_problem_rounded,
                                    ),
                                    label: const Text('Report New Issue'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        AppRoutes.openTrackComplaint(
                                      context,
                                      controller: widget.controller,
                                      authController: widget.authController,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.14),
                                      side: BorderSide(
                                        color:
                                            Colors.white.withValues(alpha: 0.65),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.track_changes_rounded,
                                    ),
                                    label: const Text('Track Complaint'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              size: 19,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Quick Report by Category',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: catCols,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            mainAxisExtent: 84,
                          ),
                          itemCount: IssueCategory.values.length,
                          itemBuilder: (context, index) {
                            final cat = IssueCategory.values[index];
                            return _QuickCategoryTile(
                              category: cat,
                              count: allIssues
                                  .where((i) => i.category == cat)
                                  .length,
                              onTap: () => _openReportSheet(
                                initialCategory: cat,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Icon(
                              Icons.assignment_rounded,
                              size: 19,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Reported Issues (${filtered.length})',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (hasFilters)
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _statusFilter = null;
                                    _categoryFilter = null;
                                  });
                                },
                                child: const Text('Clear'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: AppTheme.softShadow(context),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText:
                                  'Search complaint ID, title, provider, location...',
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: colors.primary,
                              ),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 42,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text('All (${allIssues.length})'),
                                  selected: _statusFilter == null,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = null),
                                ),
                              ),
                              ...IssueStatus.values.map(
                                (status) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      '${status.label} (${allIssues.where((i) => i.status == status).length})',
                                    ),
                                    selected: _statusFilter == status,
                                    onSelected: (_) =>
                                        setState(() => _statusFilter = status),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: FilterChip(
                                  label: const Text('All Categories'),
                                  selected: _categoryFilter == null,
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (_) =>
                                      setState(() => _categoryFilter = null),
                                ),
                              ),
                              ...IssueCategory.values.map(
                                (cat) => Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: FilterChip(
                                    label: Text(cat.label),
                                    selected: _categoryFilter == cat,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (selected) => setState(
                                      () => _categoryFilter =
                                          selected ? cat : null,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (filtered.isEmpty)
                          EmptyState(
                            icon: Icons.task_alt_rounded,
                            title: allIssues.isEmpty
                                ? 'No issues reported yet'
                                : 'No matching issues',
                            message: allIssues.isEmpty
                                ? 'Tap any category above or press "Report New Issue" to submit a maintenance or community concern.'
                                : 'Try clearing your search text or filter chips.',
                            actionLabel: allIssues.isEmpty
                                ? 'Report First Issue'
                                : 'Clear Filters',
                            onAction: () {
                              if (allIssues.isEmpty) {
                                _openReportSheet();
                              } else {
                                _searchController.clear();
                                setState(() {
                                  _statusFilter = null;
                                  _categoryFilter = null;
                                });
                              }
                            },
                          )
                        else if (useTwoColumns)
                          ...List<Widget>.generate(
                            (filtered.length + 1) ~/ 2,
                            (rowIdx) {
                              final left = filtered[rowIdx * 2];
                              final rightIdx = rowIdx * 2 + 1;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: IssueCard(
                                        issue: left,
                                        onTrack: () =>
                                            AppRoutes.openTrackComplaint(
                                          context,
                                          controller: widget.controller,
                                          authController: widget.authController,
                                          initialComplaintId:
                                              left.displayComplaintId,
                                        ),
                                        onUpdateStatus: canReview
                                            ? () => _reviewAndAssign(left)
                                            : null,
                                        onDelete: isAdmin
                                            ? () => _deleteIssue(left)
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: rightIdx < filtered.length
                                          ? IssueCard(
                                              issue: filtered[rightIdx],
                                              onTrack: () =>
                                                  AppRoutes.openTrackComplaint(
                                                context,
                                                controller: widget.controller,
                                                authController:
                                                    widget.authController,
                                                initialComplaintId:
                                                    filtered[rightIdx]
                                                        .displayComplaintId,
                                              ),
                                              onUpdateStatus: canReview
                                                  ? () => _reviewAndAssign(
                                                        filtered[rightIdx],
                                                      )
                                                  : null,
                                              onDelete: isAdmin
                                                  ? () => _deleteIssue(
                                                        filtered[rightIdx],
                                                      )
                                                  : null,
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        else
                          ...filtered.map(
                            (issue) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: IssueCard(
                                issue: issue,
                                onTrack: () => AppRoutes.openTrackComplaint(
                                  context,
                                  controller: widget.controller,
                                  authController: widget.authController,
                                  initialComplaintId: issue.displayComplaintId,
                                ),
                                onUpdateStatus: canReview
                                    ? () => _reviewAndAssign(issue)
                                    : null,
                                onDelete: isAdmin
                                    ? () => _deleteIssue(issue)
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickCategoryTile extends StatelessWidget {
  const _QuickCategoryTile({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final IssueCategory category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = category.color;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(category.icon, color: color, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        count == 0
                            ? 'Tap to report'
                            : '$count reported',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCountPill extends StatelessWidget {
  const _HeroCountPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.17),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
