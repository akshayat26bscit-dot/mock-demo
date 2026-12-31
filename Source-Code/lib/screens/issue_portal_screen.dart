import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_issue.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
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
    await widget.controller.reportIssue(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Issue submitted (${created.category.label} · ${created.priority.label})',
        ),
      ),
    );
  }

  Future<void> _updateStatus(CommunityIssue issue) async {
    final result = await showDialog<_IssueStatusUpdate>(
      context: context,
      builder: (_) => _IssueStatusDialog(issue: issue),
    );
    if (result == null || !mounted) return;
    await widget.controller.updateIssueStatus(
      issueId: issue.id,
      status: result.status,
      adminNote: result.adminNote,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated "${issue.title}" to ${result.status.label}'),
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
        content: Text('Removed "${removed.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.controller.reportIssue(removed),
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
        final isAdmin =
            widget.authController.permissions.canAccessAdminManagement;
        final allIssues = widget.controller.issues;
        final openCount = widget.controller.openIssuesCount;
        final inProgressCount = widget.controller.inProgressIssuesCount;
        final resolvedCount = widget.controller.resolvedIssuesCount;
        final urgentCount = widget.controller.urgentIssuesCount;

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
                                    icon: Icons.radio_button_checked_rounded,
                                    label: '$openCount Open',
                                  ),
                                  _HeroCountPill(
                                    icon: Icons.autorenew_rounded,
                                    label: '$inProgressCount In Progress',
                                  ),
                                  _HeroCountPill(
                                    icon: Icons.check_circle_rounded,
                                    label: '$resolvedCount Resolved',
                                  ),
                                  if (urgentCount > 0)
                                    _HeroCountPill(
                                      icon: Icons.warning_rounded,
                                      label: '$urgentCount Urgent',
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () => _openReportSheet(),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.royalBlue,
                                ),
                                icon: const Icon(Icons.report_problem_rounded),
                                label: const Text('Report New Issue'),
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
                                  'Search title, category, location, priority...',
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
                                        onUpdateStatus: isAdmin
                                            ? () => _updateStatus(left)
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
                                              onUpdateStatus: isAdmin
                                                  ? () => _updateStatus(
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
                                onUpdateStatus: isAdmin
                                    ? () => _updateStatus(issue)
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

class _IssueStatusUpdate {
  const _IssueStatusUpdate({required this.status, required this.adminNote});

  final IssueStatus status;
  final String adminNote;
}

class _IssueStatusDialog extends StatefulWidget {
  const _IssueStatusDialog({required this.issue});

  final CommunityIssue issue;

  @override
  State<_IssueStatusDialog> createState() => _IssueStatusDialogState();
}

class _IssueStatusDialogState extends State<_IssueStatusDialog> {
  late IssueStatus _status;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _status = widget.issue.status;
    _noteController = TextEditingController(text: widget.issue.adminNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update Issue Status'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.issue.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<IssueStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: IssueStatus.values
                  .map(
                    (s) => DropdownMenuItem<IssueStatus>(
                      value: s,
                      child: Text(s.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Administrator Note (optional)',
                hintText: 'Assigned vendor, ETA, or resolution update...',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            _IssueStatusUpdate(
              status: _status,
              adminNote: _noteController.text.trim(),
            ),
          ),
          child: const Text('Save Status'),
        ),
      ],
    );
  }
}
