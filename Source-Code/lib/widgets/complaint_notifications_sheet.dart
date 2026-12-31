import 'package:material_ui/material_ui.dart';

import '../models/complaint_notification.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'empty_state.dart';

class ComplaintNotificationsSheet extends StatelessWidget {
  const ComplaintNotificationsSheet({
    super.key,
    required this.controller,
  });

  final CommunityController controller;

  /// Returns the selected `issueId` when a coordinator/admin taps a notification
  /// so the caller can navigate straight to reviewing that complaint.
  static Future<String?> show(
    BuildContext context, {
    required CommunityController controller,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ComplaintNotificationsSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final notifications = controller.complaintNotifications;
        final unreadCount = controller.unreadComplaintNotificationsCount;

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 16, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: colors.primary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Coordinator Alerts',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              unreadCount == 0
                                  ? 'All complaint alerts reviewed'
                                  : '$unreadCount unread complaint alert(s)',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (unreadCount > 0)
                        TextButton(
                          onPressed: controller.markAllNotificationsRead,
                          child: const Text('Mark All Read'),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (notifications.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'No complaint alerts yet',
                      message:
                          'New complaints submitted by residents will notify Owners/Coordinators and Administrators here.',
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      itemCount: notifications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final note = notifications[index];
                        return _NotificationTile(
                          notification: note,
                          onTap: () async {
                            final nav = Navigator.of(context);
                            await controller.markNotificationRead(note.id);
                            nav.pop(note.issueId);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final ComplaintNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final unread = !notification.isRead;

    return Container(
      decoration: BoxDecoration(
        color: unread
            ? colors.primaryContainer.withValues(alpha: 0.35)
            : colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unread
              ? colors.primary.withValues(alpha: 0.35)
              : AppTheme.cardBorderColor(context),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: unread ? colors.primary : colors.outlineVariant,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight:
                                    unread ? FontWeight.w800 : FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            Formatters.relativeDate(notification.createdAt),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      if (notification.message.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          notification.message,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'Tap to review & assign provider',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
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
