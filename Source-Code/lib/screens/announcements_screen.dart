import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_announcement.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/announcement_form_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({
    super.key,
    required this.controller,
    required this.authController,
  });

  final CommunityController controller;
  final AuthController authController;

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final TextEditingController _searchController = TextEditingController();
  AnnouncementCategory? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({CommunityAnnouncement? existing}) async {
    final user = widget.authController.currentUser;
    if (user == null ||
        !widget.authController.permissions.canPublishAnnouncements) {
      return;
    }
    final result = await AnnouncementFormSheet.show(
      context,
      announcementId:
          existing?.id ?? widget.controller.generateAnnouncementId(),
      authorName: user.fullName,
      existing: existing,
    );
    if (result == null || !mounted) return;
    if (existing == null) {
      await widget.controller.publishAnnouncement(result);
    } else {
      await widget.controller.updateAnnouncement(result);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? 'Published: ${result.title}'
              : 'Updated: ${result.title}',
        ),
      ),
    );
  }

  Future<void> _deleteAnnouncement(CommunityAnnouncement item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete announcement?'),
        content: Text('Remove "${item.title}" from Community Announcements?'),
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
    final removed = await widget.controller.deleteAnnouncement(item.id);
    if (removed == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed "${removed.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.controller.publishAnnouncement(removed),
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
        final canPublish =
            widget.authController.permissions.canPublishAnnouncements;
        final all = widget.controller.announcements;
        final pinnedCount = widget.controller.pinnedAnnouncementsCount;
        final query = _searchController.text;

        final filtered = all.where((item) {
          if (_categoryFilter != null && item.category != _categoryFilter) {
            return false;
          }
          return item.matchesQuery(query);
        }).toList();

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text('Announcements (${all.length})'),
          ),
          floatingActionButton: canPublish
              ? FloatingActionButton.extended(
                  heroTag: 'publish_announcement_fab',
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.campaign_rounded),
                  label: const Text('Publish Update'),
                )
              : null,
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
                                color: Color(0x221565C0),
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
                                'Community Announcements',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Official notices for water interruptions, electricity updates, cleaning schedules, maintenance, community meetings, and other important updates.',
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
                                  _BannerPill(
                                    icon: Icons.campaign_rounded,
                                    label: '${all.length} Notices',
                                  ),
                                  if (pinnedCount > 0)
                                    _BannerPill(
                                      icon: Icons.push_pin_rounded,
                                      label: '$pinnedCount Pinned',
                                    ),
                                  _BannerPill(
                                    icon: canPublish
                                        ? Icons.admin_panel_settings_rounded
                                        : Icons.visibility_outlined,
                                    label: canPublish
                                        ? 'Admin Publishing Enabled'
                                        : 'Published by Administrators',
                                  ),
                                ],
                              ),
                              if (canPublish) ...[
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: () => _openForm(),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppTheme.royalBlue,
                                  ),
                                  icon: const Icon(Icons.add_alert_rounded),
                                  label: const Text('Publish Announcement'),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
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
                                  'Search water, electricity, cleaning, meetings...',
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
                          height: 40,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text('All (${all.length})'),
                                  selected: _categoryFilter == null,
                                  onSelected: (_) =>
                                      setState(() => _categoryFilter = null),
                                ),
                              ),
                              ...AnnouncementCategory.values.map(
                                (cat) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      '${cat.label} (${all.where((a) => a.category == cat).length})',
                                    ),
                                    selected: _categoryFilter == cat,
                                    onSelected: (_) =>
                                        setState(() => _categoryFilter = cat),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (filtered.isEmpty)
                          EmptyState(
                            icon: Icons.campaign_outlined,
                            title: all.isEmpty
                                ? 'No announcements published yet'
                                : 'No matching announcements',
                            message: all.isEmpty
                                ? (canPublish
                                    ? 'Publish your first water, electricity, cleaning, maintenance, or meeting update.'
                                    : 'Official community notices published by authorized administrators will appear here.')
                                : 'Try clearing your search or category filter.',
                            actionLabel: all.isEmpty
                                ? (canPublish ? 'Publish Announcement' : null)
                                : 'Clear Filters',
                            onAction: all.isEmpty
                                ? (canPublish ? () => _openForm() : null)
                                : () {
                                    _searchController.clear();
                                    setState(() => _categoryFilter = null);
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
                                      child: _AnnouncementCard(
                                        item: left,
                                        onEdit: canPublish
                                            ? () => _openForm(existing: left)
                                            : null,
                                        onDelete: canPublish
                                            ? () => _deleteAnnouncement(left)
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: rightIdx < filtered.length
                                          ? _AnnouncementCard(
                                              item: filtered[rightIdx],
                                              onEdit: canPublish
                                                  ? () => _openForm(
                                                        existing:
                                                            filtered[rightIdx],
                                                      )
                                                  : null,
                                              onDelete: canPublish
                                                  ? () => _deleteAnnouncement(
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
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _AnnouncementCard(
                                item: item,
                                onEdit: canPublish
                                    ? () => _openForm(existing: item)
                                    : null,
                                onDelete: canPublish
                                    ? () => _deleteAnnouncement(item)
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

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.item,
    this.onEdit,
    this.onDelete,
  });

  final CommunityAnnouncement item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final catColor = item.category.color;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: item.isPinned
              ? catColor.withValues(alpha: 0.45)
              : AppTheme.cardBorderColor(context),
          width: item.isPinned ? 1.4 : 1,
        ),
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
            child: ColoredBox(color: catColor),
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
                      child: Icon(item.category.icon, color: catColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Posted by ${item.authorName} · ${Formatters.relativeDate(item.createdAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onEdit != null || onDelete != null)
                      PopupMenuButton<String>(
                        tooltip: 'Announcement options',
                        onSelected: (value) {
                          if (value == 'edit') {
                            onEdit?.call();
                          } else if (value == 'delete') {
                            onDelete?.call();
                          }
                        },
                        itemBuilder: (_) => [
                          if (onEdit != null)
                            const PopupMenuItem<String>(
                              value: 'edit',
                              child: ListTile(
                                leading: Icon(Icons.edit_outlined),
                                title: Text('Edit'),
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                              ),
                            ),
                          if (onDelete != null)
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: ListTile(
                                leading: Icon(Icons.delete_outline),
                                title: Text('Delete'),
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    _TagBadge(
                      icon: item.category.icon,
                      label: item.category.label,
                      color: catColor,
                    ),
                    if (item.isPinned)
                      const _TagBadge(
                        icon: Icons.push_pin_rounded,
                        label: 'Pinned',
                        color: AppTheme.pinnedAmber,
                      ),
                    if (item.effectiveDate.isNotEmpty)
                      _TagBadge(
                        icon: Icons.event_rounded,
                        label: item.effectiveDate,
                        color: colors.primary,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.message,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerPill extends StatelessWidget {
  const _BannerPill({required this.icon, required this.label});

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

class _TagBadge extends StatelessWidget {
  const _TagBadge({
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
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
