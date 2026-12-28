import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Compact Cleana leaf brand mark.
class CleanaLogo extends StatelessWidget {
  const CleanaLogo({
    super.key,
    this.size = 40,
    this.backgroundColor,
    this.iconColor = AppColors.white,
    this.borderRadius = 12,
  });

  final double size;
  final Color? backgroundColor;
  final Color iconColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        gradient: backgroundColor == null ? AppColors.heroGradient : null,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.eco_rounded,
        color: iconColor,
        size: size * 0.56,
      ),
    );
  }
}
