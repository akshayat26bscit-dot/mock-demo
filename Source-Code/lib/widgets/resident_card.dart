import 'package:material_ui/material_ui.dart';

import '../models/resident.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class ResidentCard extends StatelessWidget {
  const ResidentCard({
    super.key,
    required this.resident,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onCopyPhone,
    this.canViewPhone = false,
    this.compact = false,
  });

  final Resident resident;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onCopyPhone;
  final bool canViewPhone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final avatarSize = compact ? 42.0 : 48.0;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(compact ? 12 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: avatarSize,
                          height: avatarSize,
                          decoration: BoxDecoration(
                            gradient: resident.isActive
                                ? AppTheme.avatarGradient
                                : null,
                            color: resident.isActive
                                ? null
                                : colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            Formatters.initials(resident.fullName),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: compact ? 14 : 16,
                              color: resident.isActive
                                  ? Colors.white
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: resident.isActive
                                  ? AppTheme.verifiedGreen
                                  : colors.outline,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  resident.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (resident.isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: AppTheme.verifiedGreen,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.apartment_rounded,
                                size: 13,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${resident.shortBlock} · Door ${resident.doorNumber}',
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
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                canViewPhone
                                    ? Icons.phone_rounded
                                    : Icons.lock_outline_rounded,
                                size: 14,
                                color: canViewPhone
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  canViewPhone
                                      ? resident.phone
                                      : 'Phone private',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: canViewPhone
                                        ? colors.onSurface
                                        : colors.onSurfaceVariant,
                                    fontWeight: canViewPhone
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontStyle: canViewPhone
                                        ? FontStyle.normal
                                        : FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: resident.isFavorite
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      onPressed: onToggleFavorite,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        resident.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: resident.isFavorite
                            ? AppTheme.pinnedAmber
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (!compact) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _TagChip(
                        label: resident.residencyType,
                        color: colors.primaryContainer,
                        textColor: colors.onPrimaryContainer,
                      ),
                      if (resident.role != 'Resident')
                        _TagChip(
                          label: resident.role,
                          color: colors.secondaryContainer,
                          textColor: colors.onSecondaryContainer,
                        ),
                      if (resident.bloodGroup.isNotEmpty)
                        _TagChip(
                          label: resident.bloodGroup,
                          color: AppTheme.emergencyRed.withValues(alpha: 0.1),
                          textColor: AppTheme.emergencyRed,
                        ),
                      if (!resident.isActive)
                        _TagChip(
                          label: 'Inactive',
                          color: colors.surfaceContainerHighest,
                          textColor: colors.onSurfaceVariant,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        resident.occupation.isNotEmpty
                            ? Icons.work_outline_rounded
                            : Icons.schedule_rounded,
                        size: 13,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          resident.occupation.isNotEmpty
                              ? resident.occupation
                              : 'Updated ${Formatters.relativeDate(resident.updatedAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (canViewPhone)
                        FilledButton.tonalIcon(
                          onPressed: onCopyPhone,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 32),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            visualDensity: VisualDensity.compact,
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 14),
                          label: const Text('Copy'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
