import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CallPortalCategoryCard extends StatelessWidget {
  const CallPortalCategoryCard({
    super.key,
    required this.category,
    required this.roleSummary,
    required this.providerCount,
    required this.verifiedCount,
    required this.onTap,
    this.isSelected = false,
  });

  final String category;
  final String roleSummary;
  final int providerCount;
  final int verifiedCount;
  final VoidCallback onTap;
  final bool isSelected;

  static IconData iconFor(String category) {
    switch (category) {
      case 'Plumbing':
        return Icons.plumbing_rounded;
      case 'Electrical':
        return Icons.electrical_services_rounded;
      case 'Water Supply':
        return Icons.water_drop_rounded;
      case 'Cleaning':
        return Icons.cleaning_services_rounded;
      case 'Security':
        return Icons.security_rounded;
      case 'Carpentry':
        return Icons.carpenter_rounded;
      default:
        return Icons.handyman_rounded;
    }
  }

  static Color accentFor(String category) {
    switch (category) {
      case 'Plumbing':
        return AppTheme.oceanBlue;
      case 'Electrical':
        return AppTheme.pinnedAmber;
      case 'Water Supply':
        return AppTheme.skyAccent;
      case 'Cleaning':
        return AppTheme.verifiedGreen;
      case 'Security':
        return AppTheme.emergencyRed;
      case 'Carpentry':
        return const Color(0xFF9A5B25);
      default:
        return AppTheme.seed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = accentFor(category);
    final secondaryAccent =
        Color.lerp(accent, colors.primary, 0.35) ?? accent;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? accent
              : AppTheme.cardBorderColor(context),
          width: isSelected ? 1.8 : 1,
        ),
        boxShadow: AppTheme.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [accent, secondaryAccent]),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  accent,
                                  secondaryAccent,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.25),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              iconFor(category),
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$providerCount ${providerCount == 1 ? 'Provider' : 'Providers'}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            roleSummary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 1),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              verifiedCount > 0
                                  ? '$verifiedCount verified'
                                  : '$providerCount placeholder',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: verifiedCount > 0
                                    ? AppTheme.verifiedGreen
                                    : colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: colors.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
