import 'package:material_ui/material_ui.dart';

import '../models/community_issue.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class IssueCard extends StatelessWidget {
  const IssueCard({
    super.key,
    required this.issue,
    this.onTrack,
    this.onUpdateStatus,
    this.onDelete,
  });

  final CommunityIssue issue;
  final VoidCallback? onTrack;
  final VoidCallback? onUpdateStatus;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final catColor = issue.category.color;
    final prioColor = issue.priority.color;
    final statusColor = issue.status.color;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: prioColor),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(issue.category.icon, color: catColor, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            issue.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${issue.reporterName}${issue.reporterUnit.isNotEmpty ? ' · ${issue.reporterUnit}' : ''} · ${Formatters.relativeDate(issue.createdAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onDelete != null)
                      IconButton(
                        tooltip: 'Delete issue',
                        visualDensity: VisualDensity.compact,
                        onPressed: onDelete,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: AppTheme.emergencyRed,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    _IssuePill(
                      icon: Icons.confirmation_number_rounded,
                      label: issue.displayComplaintId,
                      color: colors.primary,
                    ),
                    _IssuePill(
                      icon: issue.category.icon,
                      label: issue.category.label,
                      color: catColor,
                    ),
                    _IssuePill(
                      icon: issue.priority.icon,
                      label: '${issue.priority.label} Priority',
                      color: prioColor,
                    ),
                    _IssuePill(
                      icon: issue.status.icon,
                      label: issue.status.label,
                      color: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  issue.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    height: 1.38,
                  ),
                ),
                if (issue.locationNote.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 14,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          issue.locationNote,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (issue.hasPhotos) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: issue.photos
                        .map(
                          (photo) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer
                                  .withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.photo_rounded,
                                  size: 14,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    photo.caption.isEmpty
                                        ? photo.fileName
                                        : '${photo.fileName} (${photo.caption})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (issue.isAssigned || issue.isReviewed) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: issue.isAssigned
                          ? AppTheme.verifiedGreen.withValues(alpha: 0.09)
                          : colors.primaryContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: issue.isAssigned
                            ? AppTheme.verifiedGreen.withValues(alpha: 0.28)
                            : colors.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (issue.isAssigned)
                          Row(
                            children: [
                              const Icon(
                                Icons.engineering_rounded,
                                size: 15,
                                color: AppTheme.verifiedGreen,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Assigned to ${issue.assignedProviderName}'
                                  '${issue.assignedProviderCategory.isNotEmpty ? ' · ${issue.assignedProviderCategory}' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurface,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (issue.isReviewed)
                          Padding(
                            padding: EdgeInsets.only(
                              top: issue.isAssigned ? 3 : 0,
                            ),
                            child: Text(
                              'Reviewed by ${issue.reviewedBy}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (issue.adminNote.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 15,
                          color: statusColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Review note: ${issue.adminNote}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (onTrack != null || onUpdateStatus != null) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      if (onTrack != null)
                        OutlinedButton.icon(
                          onPressed: onTrack,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(
                            Icons.track_changes_rounded,
                            size: 16,
                          ),
                          label: const Text('Track'),
                        ),
                      if (onUpdateStatus != null)
                        FilledButton.tonalIcon(
                          onPressed: onUpdateStatus,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(
                            Icons.assignment_turned_in_rounded,
                            size: 17,
                          ),
                          label: const Text('Review & Assign'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IssuePill extends StatelessWidget {
  const _IssuePill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
