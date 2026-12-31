import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 44,
    this.onDarkBackground = false,
  });

  final double size;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: onDarkBackground ? null : AppTheme.avatarGradient,
        color: onDarkBackground ? Colors.white.withValues(alpha: 0.2) : null,
        borderRadius: BorderRadius.circular(radius),
        border: onDarkBackground
            ? Border.all(color: Colors.white.withValues(alpha: 0.35))
            : null,
        boxShadow: onDarkBackground
            ? null
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x331565C0),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Icon(
        Icons.location_city_rounded,
        size: size * 0.54,
        color: Colors.white,
      ),
    );
  }
}
