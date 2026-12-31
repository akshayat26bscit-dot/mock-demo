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
    this.compact = false,
  });

  final Resident resident;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onCopyPhone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final avatarBg = resident.isActive
        ? colors.primaryContainer
        : colors.surfaceContainerHighest;
    final avatarFg = resident.isActive
        ? colors.onPrimaryContainer
        : colors.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: compact ? 20 : 23,
                    backgroundColor: avatarBg,
                    foregroundColor: avatarFg,
                    child: Text(
                      Formatters.initials(resident.fullName),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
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
                                Icons.verified,
                                size: 17,
                                color: AppTheme.verifiedGreen,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${resident.shortBlock} · Door ${resident.doorNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              size: 14,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                resident.phone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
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
                      resident.isFavorite ? Icons.star : Icons.star_outline,
                      color: resident.isFavorite
                          ? AppTheme.hillAccent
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
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _TagChip(
                      label: resident.residencyType,
                      color: colors.secondaryContainer,
                      textColor: colors.onSecondaryContainer,
                    ),
                    if (resident.role != 'Resident')
                      _TagChip(
                        label: resident.role,
                        color: colors.primaryContainer,
                        textColor: colors.onPrimaryContainer,
                      ),
                    if (resident.bloodGroup.isNotEmpty)
                      _TagChip(
                        label: resident.bloodGroup,
                        color: AppTheme.emergencyRed.withValues(alpha: 0.12),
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
                const SizedBox(height: 8),
                Row(
                  children: [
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
                    TextButton.icon(
                      onPressed: onCopyPhone,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                      icon: const Icon(Icons.copy_outlined, size: 15),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
              ],
            ],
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
